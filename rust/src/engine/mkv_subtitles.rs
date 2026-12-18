use std::collections::{HashMap, HashSet};
use std::future::Future;
use std::io;
use std::ops::Range;
use std::pin::Pin;
use std::sync::Arc;
use std::time::Instant;

use miniz_oxide::inflate::decompress_to_vec_zlib;
use tokio::sync::Semaphore;
use tokio::task::JoinSet;

const EBML_ID_HEADER: u64 = 0x1A45_DFA3;
const MATROSKA_ID_SEGMENT: u64 = 0x1853_8067;
const MATROSKA_ID_SEEKHEAD: u64 = 0x114D_9B74;
const MATROSKA_ID_SEEKENTRY: u64 = 0x4DBB;
const MATROSKA_ID_SEEKID: u64 = 0x53AB;
const MATROSKA_ID_SEEKPOSITION: u64 = 0x53AC;
const MATROSKA_ID_INFO: u64 = 0x1549_A966;
const MATROSKA_ID_TIMECODESCALE: u64 = 0x002A_D7B1;
const MATROSKA_ID_TRACKS: u64 = 0x1654_AE6B;
const MATROSKA_ID_TRACKENTRY: u64 = 0xAE;
const MATROSKA_ID_TRACKNUMBER: u64 = 0xD7;
const MATROSKA_ID_TRACKTYPE: u64 = 0x83;
const MATROSKA_ID_CODECID: u64 = 0x86;
const MATROSKA_ID_LANGUAGE: u64 = 0x0022_B59C;
const MATROSKA_ID_CODECPRIVATE: u64 = 0x63A2;
const MATROSKA_ID_CONTENTENCODINGS: u64 = 0x6D80;
const MATROSKA_ID_CONTENTENCODING: u64 = 0x6240;
const MATROSKA_ID_CONTENTENCODINGTYPE: u64 = 0x5033;
const MATROSKA_ID_CONTENTCOMPRESSION: u64 = 0x5034;
const MATROSKA_ID_CONTENTCOMPALGO: u64 = 0x4254;
const MATROSKA_ID_CLUSTER: u64 = 0x1F43_B675;
const MATROSKA_ID_SIMPLEBLOCK: u64 = 0xA3;
const MATROSKA_ID_BLOCKGROUP: u64 = 0xA0;
const MATROSKA_ID_BLOCK: u64 = 0xA1;
const MATROSKA_ID_BLOCKDURATION: u64 = 0x9B;
const MATROSKA_ID_CUES: u64 = 0x1C53_BB6B;
const MATROSKA_ID_POINTENTRY: u64 = 0xBB;
const MATROSKA_ID_CUETIME: u64 = 0xB3;
const MATROSKA_ID_CUETRACKPOSITION: u64 = 0xB7;
const MATROSKA_ID_CUETRACK: u64 = 0xF7;
const MATROSKA_ID_CUECLUSTERPOSITION: u64 = 0xF1;
const MATROSKA_ID_CUERELATIVEPOSITION: u64 = 0xF0;
const MATROSKA_ID_CUEDURATION: u64 = 0xB2;

const TRACK_TYPE_SUBTITLE: u64 = 17;
const DEFAULT_TIMECODE_SCALE_NS: u64 = 1_000_000;
const DEFAULT_CUE_DURATION_MS: u64 = 2_000;

const INITIAL_HEADER_BYTES: u64 = 512 * 1024;
const MAX_HEADER_BYTES: u64 = 16 * 1024 * 1024;
const MAX_CUES_BYTES: u64 = 512 * 1024 * 1024;

const CUE_BLOCK_FETCH_BYTES: u64 = 4096;
const CUE_BLOCK_MERGE_GAP_BYTES: u64 = 1024 * 1024;
const CUE_BLOCK_TARGET_SECONDS: f64 = 120.0;
const CUE_BLOCK_MAX_EXTRA_FRACTION: f64 = 0.35;
const CUE_BLOCK_PROBE_REQUESTS: usize = 12;
const CUE_BLOCK_ASSUMED_RTT_SECONDS: f64 = 0.3;
const CUE_BLOCK_ASSUMED_THROUGHPUT_BYTES: f64 = 5.0 * 1024.0 * 1024.0;
const CUE_BLOCK_FETCH_CONCURRENCY: usize = 6;

pub struct SubtitleFile {
    pub name: String,
    pub bytes: Vec<u8>,
}

pub struct SubtitleExtraction {
    pub is_matroska: bool,
    pub files: Vec<SubtitleFile>,
    pub warning: Option<String>,
}

pub struct SubtitleArchive {
    pub zip_bytes: Vec<u8>,
    pub names: Vec<String>,
    pub warning: Option<String>,
}

pub trait RangeReader: Send + Sync {
    fn total_len(&self) -> u64;
    fn read_range<'a>(
        &'a self,
        range: Range<u64>,
    ) -> Pin<Box<dyn Future<Output = io::Result<Vec<u8>>> + Send + 'a>>;
}

pub type ProgressCallback = Arc<dyn Fn(f64) + Send + Sync>;

#[derive(Clone, Copy, PartialEq, Eq)]
enum VintMode {
    Id,
    Size,
}

struct Vint {
    value: u64,
    length: usize,
    unknown: bool,
}

struct Element {
    id: u64,
    data_start: usize,
    data_end: Option<usize>,
}

fn read_vint(bytes: &[u8], offset: usize, mode: VintMode) -> Option<Vint> {
    let first = *bytes.get(offset)?;
    let mut length = 0usize;
    for index in 0..8 {
        if first & (0x80 >> index) != 0 {
            length = index + 1;
            break;
        }
    }
    if length == 0 || offset.checked_add(length)? > bytes.len() {
        return None;
    }
    let mut value: u64 = match mode {
        VintMode::Id => first as u64,
        VintMode::Size => (first & ((0x80u8 >> (length - 1)) - 1)) as u64,
    };
    for index in 1..length {
        value = (value << 8) | bytes[offset + index] as u64;
    }
    let unknown = mode == VintMode::Size && value == (1u64 << (7 * length)) - 1;
    Some(Vint {
        value,
        length,
        unknown,
    })
}

fn read_element(bytes: &[u8], offset: usize) -> Option<Element> {
    let id = read_vint(bytes, offset, VintMode::Id)?;
    let size = read_vint(bytes, offset + id.length, VintMode::Size)?;
    let data_start = offset + id.length + size.length;
    if size.unknown {
        return Some(Element {
            id: id.value,
            data_start,
            data_end: None,
        });
    }
    let length = usize::try_from(size.value).ok()?;
    let data_end = data_start.checked_add(length)?;
    Some(Element {
        id: id.value,
        data_start,
        data_end: Some(data_end),
    })
}

fn read_uint(bytes: &[u8], offset: usize, length: usize) -> Option<u64> {
    if length > 8 || offset.checked_add(length)? > bytes.len() {
        return None;
    }
    let mut value = 0u64;
    for index in 0..length {
        value = (value << 8) | bytes[offset + index] as u64;
    }
    Some(value)
}

fn decode_string(bytes: &[u8]) -> String {
    String::from_utf8_lossy(bytes)
        .trim_matches(|c: char| c == '\0' || c.is_whitespace())
        .to_string()
}

enum HeaderProbe {
    NotMatroska,
    Incomplete,
    Ready { segment_data_start: usize },
    Invalid(String),
}

enum HeaderOutcome {
    NotMatroska,
    Ready {
        header: Vec<u8>,
        segment_data_start: usize,
    },
    Invalid(String),
}

fn inspect_header(bytes: &[u8]) -> HeaderProbe {
    const EBML_PREFIX: [u8; 4] = [0x1A, 0x45, 0xDF, 0xA3];
    let compared = bytes.len().min(4);
    if bytes[..compared] != EBML_PREFIX[..compared] {
        return HeaderProbe::NotMatroska;
    }
    if bytes.len() < 4 {
        return HeaderProbe::Incomplete;
    }
    let Some(ebml) = read_element(bytes, 0) else {
        return HeaderProbe::Incomplete;
    };
    if ebml.id != EBML_ID_HEADER {
        return HeaderProbe::NotMatroska;
    }
    let Some(ebml_end) = ebml.data_end else {
        return HeaderProbe::Invalid("EBML header has an unknown size".into());
    };
    if ebml_end > bytes.len() {
        return HeaderProbe::Incomplete;
    }
    let Some(segment) = read_element(bytes, ebml_end) else {
        return HeaderProbe::Incomplete;
    };
    if segment.id != MATROSKA_ID_SEGMENT {
        return HeaderProbe::Invalid("Matroska Segment element is missing".into());
    }
    let segment_data_start = segment.data_start;
    let mut offset = segment_data_start;
    let mut have_info = false;
    let mut have_tracks = false;
    let mut have_seek_head = false;
    while offset < bytes.len() {
        let Some(child) = read_element(bytes, offset) else {
            if have_info && have_tracks && have_seek_head {
                return HeaderProbe::Ready { segment_data_start };
            }
            return HeaderProbe::Incomplete;
        };
        if child.id == MATROSKA_ID_CLUSTER {
            if have_tracks {
                return HeaderProbe::Ready { segment_data_start };
            }
            return HeaderProbe::Invalid("Matroska Tracks element is missing".into());
        }
        let Some(end) = child.data_end else {
            return HeaderProbe::Invalid("Matroska metadata element has an unknown size".into());
        };
        let known = matches!(
            child.id,
            MATROSKA_ID_INFO | MATROSKA_ID_TRACKS | MATROSKA_ID_SEEKHEAD
        );
        if known && end > bytes.len() {
            return HeaderProbe::Incomplete;
        }
        if child.id == MATROSKA_ID_INFO {
            have_info = true;
        } else if child.id == MATROSKA_ID_TRACKS {
            have_tracks = true;
        } else if child.id == MATROSKA_ID_SEEKHEAD {
            have_seek_head = true;
        }
        if have_info && have_tracks && have_seek_head {
            return HeaderProbe::Ready { segment_data_start };
        }
        if end > bytes.len() {
            return HeaderProbe::Incomplete;
        }
        offset = end;
    }
    if have_tracks && have_seek_head {
        HeaderProbe::Ready { segment_data_start }
    } else {
        HeaderProbe::Incomplete
    }
}

async fn load_header<R: RangeReader>(reader: &R, total_len: u64) -> Result<HeaderOutcome, String> {
    if total_len == 0 {
        return Ok(HeaderOutcome::NotMatroska);
    }
    let mut requested = INITIAL_HEADER_BYTES.min(total_len);
    loop {
        let bytes = reader
            .read_range(0..requested)
            .await
            .map_err(|error| format!("failed to read container header: {error}"))?;
        if bytes.is_empty() {
            return Ok(HeaderOutcome::Invalid(
                "container header could not be read".into(),
            ));
        }
        match inspect_header(&bytes) {
            HeaderProbe::NotMatroska => return Ok(HeaderOutcome::NotMatroska),
            HeaderProbe::Invalid(message) => return Ok(HeaderOutcome::Invalid(message)),
            HeaderProbe::Ready { segment_data_start } => {
                return Ok(HeaderOutcome::Ready {
                    header: bytes,
                    segment_data_start,
                });
            }
            HeaderProbe::Incomplete => {
                let loaded = bytes.len() as u64;
                if loaded >= total_len || loaded >= MAX_HEADER_BYTES {
                    return Ok(HeaderOutcome::Invalid(
                        "Matroska header is incomplete or unreadable".into(),
                    ));
                }
                let next = loaded
                    .saturating_mul(2)
                    .max(1024)
                    .min(total_len)
                    .min(MAX_HEADER_BYTES);
                if next <= loaded {
                    return Ok(HeaderOutcome::Invalid(
                        "Matroska header is incomplete or unreadable".into(),
                    ));
                }
                requested = next;
            }
        }
    }
}

struct CuesLocation {
    segment_data_start: u64,
    cues_offset: u64,
    timecode_scale: u64,
}

fn find_matroska_seek_head_cues(
    header: &[u8],
    segment_data_start: usize,
) -> Option<CuesLocation> {
    let mut cues_relative: Option<u64> = None;
    let mut timecode_scale = DEFAULT_TIMECODE_SCALE_NS;
    let mut offset = segment_data_start;
    while offset < header.len() {
        let Some(child) = read_element(header, offset) else {
            break;
        };
        if child.id == MATROSKA_ID_SEEKHEAD {
            if let Some(end) = child.data_end {
                if let Some(found) = find_cues_seek_position(header, child.data_start, end) {
                    if cues_relative.is_none() {
                        cues_relative = Some(found);
                    }
                }
            }
        } else if child.id == MATROSKA_ID_INFO {
            if let Some(end) = child.data_end {
                if let Some(found) = find_timecode_scale(header, child.data_start, end) {
                    timecode_scale = found;
                }
            }
        }
        let Some(end) = child.data_end else {
            break;
        };
        if child.id == MATROSKA_ID_CLUSTER {
            break;
        }
        offset = end;
    }
    let cues_offset = (segment_data_start as u64).checked_add(cues_relative?)?;
    Some(CuesLocation {
        segment_data_start: segment_data_start as u64,
        cues_offset,
        timecode_scale,
    })
}

fn find_cues_seek_position(header: &[u8], start: usize, end: usize) -> Option<u64> {
    let limit = end.min(header.len());
    let mut offset = start;
    while offset < limit {
        let Some(seek) = read_element(header, offset) else {
            break;
        };
        let Some(seek_end) = seek.data_end else {
            break;
        };
        if seek_end > header.len() {
            break;
        }
        if seek.id == MATROSKA_ID_SEEKENTRY {
            let mut seek_id: Option<u64> = None;
            let mut seek_position: Option<u64> = None;
            let mut inner = seek.data_start;
            while inner < seek_end {
                let Some(field) = read_element(header, inner) else {
                    break;
                };
                let Some(field_end) = field.data_end else {
                    break;
                };
                if field_end > header.len() {
                    break;
                }
                let length = field_end.saturating_sub(field.data_start);
                if field.id == MATROSKA_ID_SEEKID {
                    seek_id = read_uint(header, field.data_start, length);
                } else if field.id == MATROSKA_ID_SEEKPOSITION {
                    seek_position = read_uint(header, field.data_start, length);
                }
                inner = field_end;
            }
            if seek_id == Some(MATROSKA_ID_CUES) {
                if let Some(position) = seek_position {
                    return Some(position);
                }
            }
        }
        offset = seek_end;
    }
    None
}

fn find_timecode_scale(header: &[u8], start: usize, end: usize) -> Option<u64> {
    let limit = end.min(header.len());
    let mut offset = start;
    while offset < limit {
        let Some(field) = read_element(header, offset) else {
            break;
        };
        let Some(field_end) = field.data_end else {
            break;
        };
        if field_end > header.len() {
            break;
        }
        if field.id == MATROSKA_ID_TIMECODESCALE {
            return read_uint(header, field.data_start, field_end - field.data_start);
        }
        offset = field_end;
    }
    None
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum TrackCompression {
    None,
    Zlib,
    Unsupported,
}

struct RawTrack {
    track_number: u64,
    track_type: u64,
    codec_id: String,
    language: String,
    codec_private: Vec<u8>,
    compression: TrackCompression,
}

fn parse_content_encodings(bytes: &[u8], start: usize, end: usize) -> TrackCompression {
    let limit = end.min(bytes.len());
    let mut compression = TrackCompression::None;
    let mut offset = start;
    while offset < limit {
        let Some(encoding) = read_element(bytes, offset) else {
            break;
        };
        let Some(encoding_end) = encoding.data_end else {
            break;
        };
        if encoding_end > bytes.len() {
            break;
        }
        if encoding.id == MATROSKA_ID_CONTENTENCODING {
            let mut encoding_type = 0u64;
            let mut algo = 0u64;
            let mut inner = encoding.data_start;
            while inner < encoding_end {
                let Some(field) = read_element(bytes, inner) else {
                    break;
                };
                let Some(field_end) = field.data_end else {
                    break;
                };
                if field_end > bytes.len() || field_end > encoding_end {
                    break;
                }
                let length = field_end.saturating_sub(field.data_start);
                if field.id == MATROSKA_ID_CONTENTENCODINGTYPE {
                    encoding_type = read_uint(bytes, field.data_start, length).unwrap_or(1);
                } else if field.id == MATROSKA_ID_CONTENTCOMPRESSION {
                    let mut sub = field.data_start;
                    while sub < field_end {
                        let Some(child) = read_element(bytes, sub) else {
                            break;
                        };
                        let Some(child_end) = child.data_end else {
                            break;
                        };
                        if child_end > bytes.len() || child_end > field_end {
                            break;
                        }
                        if child.id == MATROSKA_ID_CONTENTCOMPALGO {
                            algo = read_uint(
                                bytes,
                                child.data_start,
                                child_end.saturating_sub(child.data_start),
                            )
                            .unwrap_or(u64::MAX);
                        }
                        sub = child_end;
                    }
                }
                inner = field_end;
            }
            if encoding_type != 0 || algo != 0 {
                return TrackCompression::Unsupported;
            }
            compression = TrackCompression::Zlib;
        }
        offset = encoding_end;
    }
    compression
}

fn parse_track_entry(bytes: &[u8], start: usize, end: usize) -> Option<RawTrack> {
    let limit = end.min(bytes.len());
    let mut track_number: Option<u64> = None;
    let mut track_type: Option<u64> = None;
    let mut codec_id = String::new();
    let mut language = String::new();
    let mut codec_private = Vec::new();
    let mut compression = TrackCompression::None;
    let mut offset = start;
    while offset < limit {
        let Some(field) = read_element(bytes, offset) else {
            break;
        };
        let Some(field_end) = field.data_end else {
            break;
        };
        if field_end > bytes.len() || field_end > limit {
            break;
        }
        let length = field_end.saturating_sub(field.data_start);
        match field.id {
            MATROSKA_ID_TRACKNUMBER => track_number = read_uint(bytes, field.data_start, length),
            MATROSKA_ID_TRACKTYPE => track_type = read_uint(bytes, field.data_start, length),
            MATROSKA_ID_CODECID => {
                codec_id = decode_string(&bytes[field.data_start..field_end]);
            }
            MATROSKA_ID_LANGUAGE => {
                language = decode_string(&bytes[field.data_start..field_end]);
            }
            MATROSKA_ID_CODECPRIVATE => {
                codec_private = bytes[field.data_start..field_end].to_vec();
            }
            MATROSKA_ID_CONTENTENCODINGS => {
                compression = parse_content_encodings(bytes, field.data_start, field_end);
            }
            _ => {}
        }
        offset = field_end;
    }
    Some(RawTrack {
        track_number: track_number?,
        track_type: track_type?,
        codec_id,
        language,
        codec_private,
        compression,
    })
}

fn parse_matroska_tracks(header: &[u8], segment_data_start: usize) -> Vec<RawTrack> {
    let mut tracks = Vec::new();
    let mut offset = segment_data_start;
    while offset < header.len() {
        let Some(child) = read_element(header, offset) else {
            break;
        };
        let Some(child_end) = child.data_end else {
            break;
        };
        if child_end > header.len() {
            break;
        }
        if child.id == MATROSKA_ID_TRACKS {
            let mut inner = child.data_start;
            while inner < child_end {
                let Some(entry) = read_element(header, inner) else {
                    break;
                };
                let Some(entry_end) = entry.data_end else {
                    break;
                };
                if entry_end > header.len() || entry_end > child_end {
                    break;
                }
                if entry.id == MATROSKA_ID_TRACKENTRY {
                    if let Some(track) =
                        parse_track_entry(header, entry.data_start, entry_end)
                    {
                        tracks.push(track);
                    }
                }
                inner = entry_end;
            }
        }
        if child.id == MATROSKA_ID_CLUSTER {
            break;
        }
        offset = child_end;
    }
    tracks
}

fn ticks_to_ms(ticks: u64, timecode_scale: u64) -> u64 {
    let value = (ticks as u128 * timecode_scale as u128) / 1_000_000u128;
    u64::try_from(value).unwrap_or(u64::MAX)
}

struct CueEntry {
    start_ticks: u64,
    duration_ms: Option<u64>,
    cluster_position: u64,
    relative_position: u64,
}

fn parse_subtitle_cue_entries(
    cues_bytes: &[u8],
    timecode_scale: u64,
    track_number: u64,
) -> Vec<CueEntry> {
    let Some(cues) = read_element(cues_bytes, 0) else {
        return Vec::new();
    };
    let Some(cues_end) = cues.data_end else {
        return Vec::new();
    };
    if cues.id != MATROSKA_ID_CUES || cues_end > cues_bytes.len() {
        return Vec::new();
    }
    let mut result = Vec::new();
    let mut offset = cues.data_start;
    while offset < cues_end {
        let Some(point) = read_element(cues_bytes, offset) else {
            break;
        };
        let Some(point_end) = point.data_end else {
            break;
        };
        if point_end > cues_bytes.len() {
            break;
        }
        if point.id == MATROSKA_ID_POINTENTRY {
            let mut cue_time: Option<u64> = None;
            let mut positions = Vec::new();
            let mut inner = point.data_start;
            while inner < point_end {
                let Some(field) = read_element(cues_bytes, inner) else {
                    break;
                };
                let Some(field_end) = field.data_end else {
                    break;
                };
                if field_end > cues_bytes.len() || field_end > point_end {
                    break;
                }
                if field.id == MATROSKA_ID_CUETIME {
                    cue_time = read_uint(
                        cues_bytes,
                        field.data_start,
                        field_end - field.data_start,
                    );
                } else if field.id == MATROSKA_ID_CUETRACKPOSITION {
                    let mut inner2 = field.data_start;
                    let mut track: Option<u64> = None;
                    let mut cluster: Option<u64> = None;
                    let mut relative: Option<u64> = None;
                    let mut duration: Option<u64> = None;
                    while inner2 < field_end {
                        let Some(sub) = read_element(cues_bytes, inner2) else {
                            break;
                        };
                        let Some(sub_end) = sub.data_end else {
                            break;
                        };
                        if sub_end > cues_bytes.len() || sub_end > field_end {
                            break;
                        }
                        let length = sub_end.saturating_sub(sub.data_start);
                        match sub.id {
                            MATROSKA_ID_CUETRACK => {
                                track = read_uint(cues_bytes, sub.data_start, length);
                            }
                            MATROSKA_ID_CUECLUSTERPOSITION => {
                                cluster = read_uint(cues_bytes, sub.data_start, length);
                            }
                            MATROSKA_ID_CUERELATIVEPOSITION => {
                                relative = read_uint(cues_bytes, sub.data_start, length);
                            }
                            MATROSKA_ID_CUEDURATION => {
                                duration = read_uint(cues_bytes, sub.data_start, length);
                            }
                            _ => {}
                        }
                        inner2 = sub_end;
                    }
                    if track == Some(track_number) {
                        if let (Some(cluster), Some(relative)) = (cluster, relative) {
                            positions.push((
                                cluster,
                                relative,
                                duration.map(|ticks| ticks_to_ms(ticks, timecode_scale)),
                            ));
                        }
                    }
                }
                inner = field_end;
            }
            if let Some(cue_time) = cue_time {
                for (cluster_position, relative_position, duration_ms) in positions {
                    result.push(CueEntry {
                        start_ticks: cue_time,
                        duration_ms,
                        cluster_position,
                        relative_position,
                    });
                }
            }
        }
        offset = point_end;
    }
    result
}

fn parse_all_cue_cluster_positions(cues_bytes: &[u8]) -> Vec<u64> {
    let Some(cues) = read_element(cues_bytes, 0) else {
        return Vec::new();
    };
    let Some(cues_end) = cues.data_end else {
        return Vec::new();
    };
    if cues.id != MATROSKA_ID_CUES || cues_end > cues_bytes.len() {
        return Vec::new();
    }
    let mut positions = HashSet::new();
    let mut offset = cues.data_start;
    while offset < cues_end {
        let Some(point) = read_element(cues_bytes, offset) else {
            break;
        };
        let Some(point_end) = point.data_end else {
            break;
        };
        if point_end > cues_bytes.len() {
            break;
        }
        if point.id == MATROSKA_ID_POINTENTRY {
            let mut inner = point.data_start;
            while inner < point_end {
                let Some(field) = read_element(cues_bytes, inner) else {
                    break;
                };
                let Some(field_end) = field.data_end else {
                    break;
                };
                if field_end > cues_bytes.len() || field_end > point_end {
                    break;
                }
                if field.id == MATROSKA_ID_CUETRACKPOSITION {
                    let mut inner2 = field.data_start;
                    while inner2 < field_end {
                        let Some(sub) = read_element(cues_bytes, inner2) else {
                            break;
                        };
                        let Some(sub_end) = sub.data_end else {
                            break;
                        };
                        if sub_end > cues_bytes.len() || sub_end > field_end {
                            break;
                        }
                        if sub.id == MATROSKA_ID_CUECLUSTERPOSITION {
                            if let Some(value) = read_uint(
                                cues_bytes,
                                sub.data_start,
                                sub_end - sub.data_start,
                            ) {
                                positions.insert(value);
                            }
                        }
                        inner2 = sub_end;
                    }
                }
                inner = field_end;
            }
        }
        offset = point_end;
    }
    let mut sorted: Vec<u64> = positions.into_iter().collect();
    sorted.sort_unstable();
    sorted
}

fn ebml_size_field_length(value: u64) -> u64 {
    for length in 1..=8u64 {
        if value < (1u64 << (7 * length)) - 1 {
            return length;
        }
    }
    8
}

fn cluster_header_length(total_bytes: u64) -> Option<u64> {
    let mut candidates = Vec::new();
    for length in 1..=8u64 {
        let Some(data_size) = total_bytes.checked_sub(4 + length) else {
            continue;
        };
        if ebml_size_field_length(data_size) == length {
            candidates.push(length);
        }
    }
    if candidates.len() == 1 {
        Some(4 + candidates[0])
    } else {
        None
    }
}

fn derive_cluster_header_lengths(
    sorted_positions: &[u64],
    cues_relative: u64,
) -> HashMap<u64, u64> {
    let mut result = HashMap::new();
    for (index, &position) in sorted_positions.iter().enumerate() {
        let next = sorted_positions
            .get(index + 1)
            .copied()
            .unwrap_or(cues_relative);
        if next <= position {
            continue;
        }
        if let Some(length) = cluster_header_length(next - position) {
            result.insert(position, length);
        }
    }
    result
}

fn choose_merge_gap(
    addresses: &[u64],
    file_size_approx: u64,
    rtt_seconds: f64,
    throughput_bytes_per_second: f64,
    target_seconds: f64,
) -> u64 {
    let throughput = if throughput_bytes_per_second.is_finite()
        && throughput_bytes_per_second > 0.0
    {
        throughput_bytes_per_second
    } else {
        CUE_BLOCK_ASSUMED_THROUGHPUT_BYTES
    };
    let rtt = if rtt_seconds.is_finite() && rtt_seconds >= 0.0 {
        rtt_seconds
    } else {
        CUE_BLOCK_ASSUMED_RTT_SECONDS
    };
    let concurrency = CUE_BLOCK_FETCH_CONCURRENCY as f64;
    let window_bytes = CUE_BLOCK_FETCH_BYTES as f64;
    let hard_cap = ((file_size_approx as f64) * CUE_BLOCK_MAX_EXTRA_FRACTION).floor() as u64;
    let mut sorted: Vec<u64> = addresses.to_vec();
    sorted.sort_unstable();
    sorted.dedup();
    let needed_bytes = sorted.len() as f64 * window_bytes;
    let mut gaps: Vec<u64> = sorted.windows(2).map(|pair| pair[1] - pair[0]).collect();
    gaps.sort_unstable();
    let time_for = |requests: usize, extra: u64| {
        (requests as f64 * rtt + (needed_bytes + extra as f64) / throughput) / concurrency
    };
    let fastest_seconds = time_for(sorted.len(), 0);
    if fastest_seconds <= target_seconds {
        return 0;
    }
    let mut fastest = (0u64, fastest_seconds);
    let mut extra = 0u64;
    for (index, &gap) in gaps.iter().enumerate() {
        if gap > CUE_BLOCK_MERGE_GAP_BYTES {
            break;
        }
        let Some(next_extra) = extra.checked_add(gap) else {
            break;
        };
        if next_extra > hard_cap {
            break;
        }
        extra = next_extra;
        let requests = sorted.len() - (index + 1);
        let seconds = time_for(requests, extra);
        if seconds <= target_seconds {
            return gap;
        }
        if seconds < fastest.1 {
            fastest = (gap, seconds);
        }
    }
    fastest.0
}

async fn fetch_cues_element<R: RangeReader>(
    reader: &R,
    cues_offset: u64,
    total_len: u64,
) -> io::Result<Option<Vec<u8>>> {
    if cues_offset >= total_len {
        return Ok(None);
    }
    let head_end = cues_offset.saturating_add(16).min(total_len);
    let head = reader.read_range(cues_offset..head_end).await?;
    let Some(id) = read_vint(&head, 0, VintMode::Id) else {
        return Ok(None);
    };
    if id.value != MATROSKA_ID_CUES {
        return Ok(None);
    }
    let Some(size) = read_vint(&head, id.length, VintMode::Size) else {
        return Ok(None);
    };
    if size.unknown {
        return Ok(None);
    }
    let total = (id.length as u64)
        .saturating_add(size.length as u64)
        .saturating_add(size.value);
    if total == 0 || total > MAX_CUES_BYTES {
        return Ok(None);
    }
    let Some(end) = cues_offset.checked_add(total) else {
        return Ok(None);
    };
    if end > total_len {
        return Ok(None);
    }
    let bytes = reader.read_range(cues_offset..end).await?;
    Ok(Some(bytes))
}

async fn calibrate_request_seconds<R: RangeReader + 'static>(
    reader: Arc<R>,
    addresses: &[u64],
) -> (f64, f64) {
    if addresses.is_empty() {
        return (CUE_BLOCK_ASSUMED_RTT_SECONDS, 0.0);
    }
    let step = (addresses.len() / CUE_BLOCK_PROBE_REQUESTS).max(1);
    let mut sample = Vec::new();
    let mut index = 0usize;
    while index < addresses.len() && sample.len() < CUE_BLOCK_PROBE_REQUESTS {
        sample.push(addresses[index]);
        index += step;
    }
    if sample.is_empty() {
        return (CUE_BLOCK_ASSUMED_RTT_SECONDS, 0.0);
    }
    let started = Instant::now();
    let semaphore = Arc::new(Semaphore::new(CUE_BLOCK_FETCH_CONCURRENCY));
    let mut tasks = JoinSet::new();
    for address in sample.iter().copied() {
        let permit = Arc::clone(&semaphore)
            .acquire_owned()
            .await
            .expect("semaphore closed");
        let reader = Arc::clone(&reader);
        tasks.spawn(async move {
            let _permit = permit;
            let end = address.saturating_add(CUE_BLOCK_FETCH_BYTES);
            let _ = reader.read_range(address..end).await;
        });
    }
    while tasks.join_next().await.is_some() {}
    let elapsed = started.elapsed().as_secs_f64();
    let per_request = (elapsed * CUE_BLOCK_FETCH_CONCURRENCY as f64) / sample.len() as f64;
    (per_request.max(0.001), elapsed)
}

struct FetchedBlocks {
    ranges: Vec<(u64, u64)>,
    bytes: HashMap<u64, Vec<u8>>,
}

impl FetchedBlocks {
    fn get(&self, address: u64) -> Option<(&[u8], usize)> {
        let index = self
            .ranges
            .partition_point(|&(start, _)| start <= address);
        if index == 0 {
            return None;
        }
        let &(start, end) = self.ranges.get(index - 1)?;
        if address > end {
            return None;
        }
        let bytes = self.bytes.get(&start)?;
        let offset = usize::try_from(address - start).ok()?;
        if offset >= bytes.len() {
            return None;
        }
        Some((bytes.as_slice(), offset))
    }
}

async fn fetch_blocks_at<R: RangeReader + 'static>(
    reader: Arc<R>,
    addresses: &[u64],
    merge_gap: u64,
    progress: &(dyn Fn(f64) + Send + Sync),
) -> FetchedBlocks {
    let mut sorted: Vec<u64> = addresses.to_vec();
    sorted.sort_unstable();
    sorted.dedup();
    let mut ranges: Vec<(u64, u64)> = Vec::new();
    for address in sorted {
        if let Some(last) = ranges.last_mut() {
            if address.saturating_sub(last.1) <= merge_gap {
                last.1 = address.saturating_add(CUE_BLOCK_FETCH_BYTES - 1);
                continue;
            }
        }
        ranges.push((
            address,
            address.saturating_add(CUE_BLOCK_FETCH_BYTES - 1),
        ));
    }
    let semaphore = Arc::new(Semaphore::new(CUE_BLOCK_FETCH_CONCURRENCY));
    let mut tasks = JoinSet::new();
    for &(start, end) in &ranges {
        let permit = Arc::clone(&semaphore)
            .acquire_owned()
            .await
            .expect("semaphore closed");
        let reader = Arc::clone(&reader);
        tasks.spawn(async move {
            let _permit = permit;
            let result = reader
                .read_range(start..end.saturating_add(1))
                .await;
            (start, result)
        });
    }
    let mut bytes = HashMap::new();
    let total_ranges = ranges.len().max(1);
    let mut completed = 0usize;
    while let Some(joined) = tasks.join_next().await {
        if let Ok((start, Ok(data))) = joined {
            bytes.insert(start, data);
        }
        completed += 1;
        progress(completed as f64 / total_ranges as f64);
    }
    FetchedBlocks { ranges, bytes }
}

struct BlockRef {
    track_number: u64,
    relative_timestamp: i16,
    element_start: usize,
    element_end: usize,
}

fn read_matroska_block(bytes: &[u8], offset: usize) -> Option<BlockRef> {
    let element = read_element(bytes, offset)?;
    let element_end = element.data_end?;
    if element.id != MATROSKA_ID_SIMPLEBLOCK && element.id != MATROSKA_ID_BLOCKGROUP {
        return None;
    }
    let payload_start = if element.id == MATROSKA_ID_SIMPLEBLOCK {
        element.data_start
    } else {
        let mut inner = element.data_start;
        let limit = element_end.min(bytes.len());
        let mut found = None;
        while inner < limit {
            let Some(child) = read_element(bytes, inner) else {
                break;
            };
            let Some(child_end) = child.data_end else {
                break;
            };
            if child.id == MATROSKA_ID_BLOCK {
                found = Some(child.data_start);
                break;
            }
            inner = child_end;
        }
        found?
    };
    let track = read_vint(bytes, payload_start, VintMode::Size)?;
    if track.unknown {
        return None;
    }
    let timestamp_offset = payload_start.checked_add(track.length)?;
    if timestamp_offset.checked_add(2)? > bytes.len() {
        return None;
    }
    let relative_timestamp =
        i16::from_be_bytes([bytes[timestamp_offset], bytes[timestamp_offset + 1]]);
    Some(BlockRef {
        track_number: track.value,
        relative_timestamp,
        element_start: offset,
        element_end,
    })
}

struct DecodedBlock<'a> {
    track_number: u64,
    duration_ticks: Option<u64>,
    frames: Vec<&'a [u8]>,
}

fn read_vint_checked(
    bytes: &[u8],
    offset: usize,
    end: usize,
    mode: VintMode,
) -> Option<Vint> {
    let vint = read_vint(bytes, offset, mode)?;
    if offset.checked_add(vint.length)? > end {
        return None;
    }
    Some(vint)
}

fn parse_frames(
    bytes: &[u8],
    start: usize,
    end: usize,
    lacing: u8,
) -> Option<Vec<&[u8]>> {
    if start > end || end > bytes.len() {
        return None;
    }
    if lacing == 0 {
        return Some(vec![&bytes[start..end]]);
    }
    if start >= end {
        return None;
    }
    let count = bytes[start] as usize + 1;
    let mut cursor = start + 1;
    let mut sizes: Vec<usize> = Vec::with_capacity(count.saturating_sub(1));
    match lacing {
        1 => {
            for _ in 0..count - 1 {
                let mut size = 0usize;
                loop {
                    if cursor >= end {
                        return None;
                    }
                    let byte = bytes[cursor];
                    cursor += 1;
                    size = size.checked_add(byte as usize)?;
                    if byte != 255 {
                        break;
                    }
                }
                sizes.push(size);
            }
        }
        2 => {
            let remaining = end - cursor;
            let size = remaining / count;
            sizes = vec![size; count - 1];
        }
        3 => {
            if count > 1 {
                let first = read_vint_checked(bytes, cursor, end, VintMode::Size)?;
                if first.unknown {
                    return None;
                }
                cursor += first.length;
                let first_size = usize::try_from(first.value).ok()?;
                sizes.push(first_size);
                let mut previous = first_size;
                for _ in 1..count - 1 {
                    let delta_vint = read_vint_checked(bytes, cursor, end, VintMode::Size)?;
                    if delta_vint.unknown {
                        return None;
                    }
                    cursor += delta_vint.length;
                    let bias = (1i64 << (7 * delta_vint.length - 1)) - 1;
                    let delta = i64::try_from(delta_vint.value).ok()? - bias;
                    let next = i64::try_from(previous).ok()?.checked_add(delta)?;
                    let next = usize::try_from(next).ok()?;
                    sizes.push(next);
                    previous = next;
                }
            }
        }
        _ => return None,
    }
    let mut frames = Vec::with_capacity(count);
    let mut data = cursor;
    for index in 0..count {
        let size = if index + 1 == count {
            end.checked_sub(data)?
        } else {
            *sizes.get(index)?
        };
        let frame_end = data.checked_add(size)?;
        if frame_end > end {
            return None;
        }
        frames.push(&bytes[data..frame_end]);
        data = frame_end;
    }
    if data != end {
        return None;
    }
    Some(frames)
}

fn parse_block_payload<'a>(
    bytes: &'a [u8],
    start: usize,
    end: usize,
    duration_ticks: Option<u64>,
) -> Option<DecodedBlock<'a>> {
    if start > end || end > bytes.len() {
        return None;
    }
    let track = read_vint_checked(bytes, start, end, VintMode::Size)?;
    if track.unknown {
        return None;
    }
    let offset = start.checked_add(track.length)?;
    if offset.checked_add(3)? > end {
        return None;
    }
    let flags = bytes[offset + 2];
    let lacing = (flags & 0x06) >> 1;
    let data_start = offset + 3;
    let frames = parse_frames(bytes, data_start, end, lacing)?;
    Some(DecodedBlock {
        track_number: track.value,
        duration_ticks,
        frames,
    })
}

fn parse_block_element(bytes: &[u8]) -> Option<DecodedBlock<'_>> {
    let element = read_element(bytes, 0)?;
    let element_end = element.data_end?;
    if element_end > bytes.len() {
        return None;
    }
    let (payload_start, payload_end, duration_ticks) = match element.id {
        MATROSKA_ID_SIMPLEBLOCK => (element.data_start, element_end, None),
        MATROSKA_ID_BLOCKGROUP => {
            let mut block_range: Option<(usize, usize)> = None;
            let mut duration: Option<u64> = None;
            let mut inner = element.data_start;
            while inner < element_end {
                let Some(child) = read_element(bytes, inner) else {
                    break;
                };
                let Some(child_end) = child.data_end else {
                    break;
                };
                if child_end > element_end {
                    return None;
                }
                if child.id == MATROSKA_ID_BLOCK {
                    block_range = Some((child.data_start, child_end));
                } else if child.id == MATROSKA_ID_BLOCKDURATION {
                    duration = read_uint(bytes, child.data_start, child_end - child.data_start);
                }
                inner = child_end;
            }
            let (start, end) = block_range?;
            (start, end, duration)
        }
        _ => return None,
    };
    parse_block_payload(bytes, payload_start, payload_end, duration_ticks)
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum SubtitleCodec {
    Srt,
    Ass,
    Vtt,
}

impl SubtitleCodec {
    fn extension(self) -> &'static str {
        match self {
            Self::Srt => "srt",
            Self::Ass => "ass",
            Self::Vtt => "vtt",
        }
    }
}

struct SubtitleTrack {
    ordinal: usize,
    track_number: u64,
    codec: SubtitleCodec,
    language: Option<String>,
    codec_private: Vec<u8>,
    zlib: bool,
}

fn collect_subtitle_tracks(raw_tracks: &[RawTrack]) -> (Vec<SubtitleTrack>, usize) {
    let mut tracks = Vec::new();
    let mut unsupported = 0usize;
    let mut ordinal = 0usize;
    for raw in raw_tracks {
        if raw.track_type != TRACK_TYPE_SUBTITLE {
            continue;
        }
        ordinal += 1;
        let codec = match raw.codec_id.as_str() {
            "S_TEXT/UTF8" => SubtitleCodec::Srt,
            "S_TEXT/ASS" | "S_TEXT/SSA" => SubtitleCodec::Ass,
            "S_TEXT/WEBVTT" => SubtitleCodec::Vtt,
            _ => {
                unsupported += 1;
                continue;
            }
        };
        let zlib = match raw.compression {
            TrackCompression::None => false,
            TrackCompression::Zlib => true,
            TrackCompression::Unsupported => {
                unsupported += 1;
                continue;
            }
        };
        let codec_private = if zlib && !raw.codec_private.is_empty() {
            match decompress_to_vec_zlib(&raw.codec_private) {
                Ok(decoded) => decoded,
                Err(_) => {
                    unsupported += 1;
                    continue;
                }
            }
        } else {
            raw.codec_private.clone()
        };
        let language = if raw.language.is_empty() {
            None
        } else {
            Some(raw.language.clone())
        };
        tracks.push(SubtitleTrack {
            ordinal,
            track_number: raw.track_number,
            codec,
            language,
            codec_private,
            zlib,
        });
    }
    (tracks, unsupported)
}

fn sanitize_component(value: &str) -> String {
    let mut out = String::with_capacity(value.len());
    for ch in value.chars() {
        if ch.is_control()
            || matches!(
                ch,
                '<' | '>' | ':' | '"' | '|' | '?' | '*' | '/' | '\\'
            )
        {
            out.push('_');
        } else {
            out.push(ch);
        }
    }
    out.trim().to_string()
}

fn base_stem(filename: &str) -> String {
    let base = crate::engine::nzb::basename(filename);
    let stem = match base.rsplit_once('.') {
        Some((before, _)) if !before.is_empty() => before,
        _ => base,
    };
    let cleaned = sanitize_component(stem);
    if cleaned.is_empty() {
        "subtitle".to_string()
    } else {
        cleaned
    }
}

fn sanitize_external_name(raw: &str, ordinal: usize) -> String {
    let base = raw.rsplit(['/', '\\']).next().unwrap_or("");
    let cleaned = sanitize_component(base);
    if cleaned.is_empty() {
        format!("subtitle-{ordinal}")
    } else {
        cleaned
    }
}

fn unique_name(desired: &str, used: &mut HashSet<String>) -> String {
    if used.insert(desired.to_lowercase()) {
        return desired.to_string();
    }
    let (stem, extension) = match desired.rsplit_once('.') {
        Some((stem, extension)) if !stem.is_empty() && !extension.is_empty() => {
            (stem.to_string(), Some(extension.to_string()))
        }
        _ => (desired.to_string(), None),
    };
    let mut counter = 2u32;
    loop {
        let candidate = match &extension {
            Some(extension) => format!("{stem}-{counter}.{extension}"),
            None => format!("{stem}-{counter}"),
        };
        if used.insert(candidate.to_lowercase()) {
            return candidate;
        }
        counter += 1;
    }
}

fn short_language(language: &str, ordinal: usize) -> String {
    let code = language.trim().to_ascii_lowercase();
    let shortened = match code.as_str() {
        "eng" | "en" => "en",
        "rus" | "ru" => "ru",
        "ger" | "deu" | "de" => "de",
        "fra" | "fre" | "fr" => "fr",
        "spa" | "es" => "es",
        "ita" | "it" => "it",
        "por" | "pt" => "pt",
        "tur" | "tr" => "tr",
        "jpn" | "ja" => "ja",
        "kor" | "ko" => "ko",
        "chi" | "zho" | "zh" => "zh",
        "ara" | "ar" => "ar",
        "hin" | "hi" => "hi",
        "fas" | "per" | "fa" => "fa",
        "nld" | "dut" | "nl" => "nl",
        "pol" | "pl" => "pl",
        "swe" | "sv" => "sv",
        "nor" | "no" | "nb" | "nn" => "no",
        "dan" | "da" => "da",
        "fin" | "fi" => "fi",
        "ell" | "gre" | "el" => "el",
        "heb" | "he" => "he",
        "tha" | "th" => "th",
        "vie" | "vi" => "vi",
        "ind" | "id" => "id",
        "ukr" | "uk" => "uk",
        "ces" | "cze" | "cs" => "cs",
        "slk" | "slo" | "sk" => "sk",
        "hun" | "hu" => "hu",
        "ron" | "rum" | "ro" => "ro",
        "bul" | "bg" => "bg",
        "hrv" | "hr" => "hr",
        "srp" | "sr" => "sr",
        "slv" | "sl" => "sl",
        "lit" | "lt" => "lt",
        "lav" | "lv" => "lv",
        "est" | "et" => "et",
        "cat" | "ca" => "ca",
        "glg" | "gl" => "gl",
        "baq" | "eus" | "eu" => "eu",
        "wel" | "cym" | "cy" => "cy",
        "isl" | "ice" | "is" => "is",
        "msa" | "may" | "ms" => "ms",
        "tgl" | "tl" => "tl",
        "ben" | "bn" => "bn",
        "tam" | "ta" => "ta",
        "tel" | "te" => "te",
        "mar" | "mr" => "mr",
        "guj" | "gu" => "gu",
        "kan" | "kn" => "kn",
        "mal" | "ml" => "ml",
        "pan" | "pa" => "pa",
        "urd" | "ur" => "ur",
        "mkd" | "mac" | "mk" => "mk",
        "sqi" | "alb" | "sq" => "sq",
        "hye" | "arm" | "hy" => "hy",
        "kat" | "geo" | "ka" => "ka",
        "aze" | "az" => "az",
        "kaz" | "kk" => "kk",
        _ => return format!("track{ordinal}"),
    };
    shortened.to_string()
}

const DEFAULT_ASS_HEADER: &str = "[Script Info]\nScriptType: v4.00+\nWrapStyle: 0\nScaledBorderAndShadow: yes\nPlayResX: 384\nPlayResY: 288\n\n[V4+ Styles]\nFormat: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding\nStyle: Default,Arial,20,&H00FFFFFF,&H000000FF,&H00000000,&H00000000,0,0,0,0,100,100,0,0,1,2,0,2,10,10,10,1\n\n[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n";

struct RawSubtitleCue {
    start_ticks: u64,
    duration_ms: Option<u64>,
    block_duration_ticks: Option<u64>,
    order: usize,
    payload: String,
}

fn normalize_text(text: &str) -> String {
    text.replace("\\N", "\n")
        .replace("\r\n", "\n")
        .replace('\r', "\n")
        .trim_end_matches('\n')
        .to_string()
}

fn format_srt_time(ms: u64) -> String {
    let hours = ms / 3_600_000;
    let minutes = (ms / 60_000) % 60;
    let seconds = (ms / 1_000) % 60;
    let millis = ms % 1_000;
    format!("{hours:02}:{minutes:02}:{seconds:02},{millis:03}")
}

fn format_vtt_time(ms: u64) -> String {
    let hours = ms / 3_600_000;
    let minutes = (ms / 60_000) % 60;
    let seconds = (ms / 1_000) % 60;
    let millis = ms % 1_000;
    format!("{hours:02}:{minutes:02}:{seconds:02}.{millis:03}")
}

fn format_ass_time(ms: u64) -> String {
    let centiseconds = ms / 10;
    let hours = centiseconds / 360_000;
    let minutes = (centiseconds / 6_000) % 60;
    let seconds = (centiseconds / 100) % 60;
    let fraction = centiseconds % 100;
    format!("{hours}:{minutes:02}:{seconds:02}.{fraction:02}")
}

fn resolve_duration_ms(cues: &[RawSubtitleCue], index: usize, timecode_scale: u64) -> u64 {
    let Some(cue) = cues.get(index) else {
        return DEFAULT_CUE_DURATION_MS;
    };
    if let Some(ticks) = cue.block_duration_ticks {
        if ticks > 0 {
            let ms = ticks_to_ms(ticks, timecode_scale);
            if ms > 0 {
                return ms;
            }
        }
    }
    if let Some(ms) = cue.duration_ms {
        if ms > 0 {
            return ms;
        }
    }
    if let Some(next) = cues.get(index + 1) {
        if next.start_ticks > cue.start_ticks {
            let ms = ticks_to_ms(next.start_ticks - cue.start_ticks, timecode_scale);
            if ms > 0 {
                return ms;
            }
        }
    }
    DEFAULT_CUE_DURATION_MS
}

fn format_srt(cues: &mut [RawSubtitleCue], timecode_scale: u64) -> Option<Vec<u8>> {
    if cues.is_empty() {
        return None;
    }
    cues.sort_by_key(|cue| (cue.start_ticks, cue.order));
    let mut out = String::new();
    for (index, cue) in cues.iter().enumerate() {
        let start = ticks_to_ms(cue.start_ticks, timecode_scale);
        let duration = resolve_duration_ms(cues, index, timecode_scale);
        let end = start.saturating_add(duration);
        let text = normalize_text(&cue.payload);
        out.push_str(&format!(
            "{}\n{} --> {}\n{}\n\n",
            index + 1,
            format_srt_time(start),
            format_srt_time(end),
            text
        ));
    }
    Some(out.into_bytes())
}

fn format_vtt(cues: &mut [RawSubtitleCue], timecode_scale: u64) -> Option<Vec<u8>> {
    if cues.is_empty() {
        return None;
    }
    cues.sort_by_key(|cue| (cue.start_ticks, cue.order));
    let mut out = String::from("WEBVTT\n\n");
    for (index, cue) in cues.iter().enumerate() {
        let start = ticks_to_ms(cue.start_ticks, timecode_scale);
        let duration = resolve_duration_ms(cues, index, timecode_scale);
        let end = start.saturating_add(duration);
        let text = normalize_text(&cue.payload);
        out.push_str(&format!(
            "{} --> {}\n{}\n\n",
            format_vtt_time(start),
            format_vtt_time(end),
            text
        ));
    }
    Some(out.into_bytes())
}

struct AssFields<'a> {
    layer: &'a str,
    style: &'a str,
    name: &'a str,
    margin_l: &'a str,
    margin_r: &'a str,
    margin_v: &'a str,
    effect: &'a str,
    text: &'a str,
}

fn parse_ass_fields(payload: &str) -> (Option<i64>, AssFields<'_>) {
    let parts: Vec<&str> = payload.splitn(9, ',').collect();
    if parts.len() == 9 {
        let read_order = parts[0].trim().parse::<i64>().ok();
        (
            read_order,
            AssFields {
                layer: parts[1],
                style: parts[2],
                name: parts[3],
                margin_l: parts[4],
                margin_r: parts[5],
                margin_v: parts[6],
                effect: parts[7],
                text: parts[8],
            },
        )
    } else {
        (
            None,
            AssFields {
                layer: "0",
                style: "Default",
                name: "",
                margin_l: "0",
                margin_r: "0",
                margin_v: "0",
                effect: "",
                text: payload,
            },
        )
    }
}

fn format_ass(
    cues: &mut [RawSubtitleCue],
    timecode_scale: u64,
    codec_private: &[u8],
) -> Option<Vec<u8>> {
    if cues.is_empty() {
        return None;
    }
    cues.sort_by_cached_key(|cue| {
        let (read_order, _) = parse_ass_fields(&cue.payload);
        (
            cue.start_ticks,
            read_order.unwrap_or(cue.order as i64),
            cue.order,
        )
    });
    let header = if codec_private.is_empty() {
        DEFAULT_ASS_HEADER
    } else {
        std::str::from_utf8(codec_private).unwrap_or(DEFAULT_ASS_HEADER)
    };
    let mut out = header.trim_end_matches(['\r', '\n']).to_string();
    out.push('\n');
    for (index, cue) in cues.iter().enumerate() {
        let start = ticks_to_ms(cue.start_ticks, timecode_scale);
        let duration = resolve_duration_ms(cues, index, timecode_scale);
        let end = start.saturating_add(duration);
        let (_, fields) = parse_ass_fields(&cue.payload);
        out.push_str(&format!(
            "Dialogue: {},{},{},{},{},{},{},{},{},{}\n",
            fields.layer,
            format_ass_time(start),
            format_ass_time(end),
            fields.style,
            fields.name,
            fields.margin_l,
            fields.margin_r,
            fields.margin_v,
            fields.effect,
            fields.text
        ));
    }
    Some(out.into_bytes())
}

fn write_u16(out: &mut Vec<u8>, value: u16) {
    out.extend_from_slice(&value.to_le_bytes());
}

fn write_u32(out: &mut Vec<u8>, value: u32) {
    out.extend_from_slice(&value.to_le_bytes());
}

fn build_store_zip(entries: &[(String, Vec<u8>)]) -> Result<Vec<u8>, String> {
    let mut out = Vec::new();
    let mut central = Vec::new();
    for (name, data) in entries {
        let name_bytes = name.as_bytes();
        let name_len = u16::try_from(name_bytes.len())
            .map_err(|_| "subtitle file name is too long for ZIP".to_string())?;
        let size = u32::try_from(data.len())
            .map_err(|_| "subtitle file is too large for ZIP".to_string())?;
        let crc = crc32fast::hash(data);
        let offset = u32::try_from(out.len())
            .map_err(|_| "subtitle archive is too large for ZIP".to_string())?;
        let flags: u16 = 0x0800;
        let method: u16 = 0;
        let time: u16 = 0;
        let date: u16 = 0x0021;
        let version: u16 = 20;
        write_u32(&mut out, 0x0403_4b50);
        write_u16(&mut out, version);
        write_u16(&mut out, flags);
        write_u16(&mut out, method);
        write_u16(&mut out, time);
        write_u16(&mut out, date);
        write_u32(&mut out, crc);
        write_u32(&mut out, size);
        write_u32(&mut out, size);
        write_u16(&mut out, name_len);
        write_u16(&mut out, 0);
        out.extend_from_slice(name_bytes);
        out.extend_from_slice(data);
        write_u32(&mut central, 0x0201_4b50);
        write_u16(&mut central, version);
        write_u16(&mut central, version);
        write_u16(&mut central, flags);
        write_u16(&mut central, method);
        write_u16(&mut central, time);
        write_u16(&mut central, date);
        write_u32(&mut central, crc);
        write_u32(&mut central, size);
        write_u32(&mut central, size);
        write_u16(&mut central, name_len);
        write_u16(&mut central, 0);
        write_u16(&mut central, 0);
        write_u16(&mut central, 0);
        write_u16(&mut central, 0);
        write_u32(&mut central, 0);
        write_u32(&mut central, offset);
        central.extend_from_slice(name_bytes);
    }
    let central_offset = u32::try_from(out.len())
        .map_err(|_| "subtitle archive is too large for ZIP".to_string())?;
    let central_size = u32::try_from(central.len())
        .map_err(|_| "subtitle archive is too large for ZIP".to_string())?;
    let entry_count = u16::try_from(entries.len())
        .map_err(|_| "too many subtitle files for ZIP".to_string())?;
    out.extend_from_slice(&central);
    write_u32(&mut out, 0x0605_4b50);
    write_u16(&mut out, 0);
    write_u16(&mut out, 0);
    write_u16(&mut out, entry_count);
    write_u16(&mut out, entry_count);
    write_u32(&mut out, central_size);
    write_u32(&mut out, central_offset);
    write_u16(&mut out, 0);
    Ok(out)
}

pub fn build_subtitle_archive(
    extraction: SubtitleExtraction,
    external: Vec<(String, Vec<u8>)>,
) -> Result<SubtitleArchive, String> {
    let SubtitleExtraction {
        files, warning, ..
    } = extraction;
    let mut used = HashSet::new();
    let mut entries: Vec<(String, Vec<u8>)> = Vec::new();
    let mut names = Vec::new();
    for file in files {
        let name = unique_name(&file.name, &mut used);
        names.push(name.clone());
        entries.push((name, file.bytes));
    }
    for (index, (raw_name, bytes)) in external.into_iter().enumerate() {
        let desired = sanitize_external_name(&raw_name, index + 1);
        let name = unique_name(&desired, &mut used);
        names.push(name.clone());
        entries.push((name, bytes));
    }
    if entries.is_empty() {
        return Err(warning.unwrap_or_else(|| "No subtitles were found.".to_string()));
    }
    let zip_bytes = build_store_zip(&entries)?;
    Ok(SubtitleArchive {
        zip_bytes,
        names,
        warning,
    })
}

fn empty_extraction(message: String, skipped: &Option<String>) -> SubtitleExtraction {
    let warning = match skipped {
        Some(skipped) if !skipped.is_empty() => format!("{message} {skipped}"),
        _ => message,
    };
    SubtitleExtraction {
        is_matroska: true,
        files: Vec::new(),
        warning: Some(warning),
    }
}

struct AddressedCue {
    entry: CueEntry,
    address: u64,
}

struct TrackPlan {
    track: SubtitleTrack,
    addressed: Vec<AddressedCue>,
}

pub async fn extract_subtitles<R: RangeReader + 'static>(
    reader: Arc<R>,
    base_filename: &str,
) -> Result<SubtitleExtraction, String> {
    extract_subtitles_with_progress(reader, base_filename, Arc::new(|_| {})).await
}

pub async fn extract_subtitles_with_progress<R: RangeReader + 'static>(
    reader: Arc<R>,
    base_filename: &str,
    progress: ProgressCallback,
) -> Result<SubtitleExtraction, String> {
    let total_len = reader.total_len();
    let (header, segment_data_start) =
        match load_header(reader.as_ref(), total_len).await? {
            HeaderOutcome::NotMatroska => {
                return Ok(SubtitleExtraction {
                    is_matroska: false,
                    files: Vec::new(),
                    warning: Some(
                        "File is not a Matroska container; subtitles were not extracted."
                            .to_string(),
                    ),
                });
            }
            HeaderOutcome::Invalid(message) => {
                return Ok(SubtitleExtraction {
                    is_matroska: true,
                    files: Vec::new(),
                    warning: Some(message),
                });
            }
            HeaderOutcome::Ready {
                header,
                segment_data_start,
            } => (header, segment_data_start),
        };
    progress(0.05);

    let raw_tracks = parse_matroska_tracks(&header, segment_data_start);
    let (tracks, unsupported_count) = collect_subtitle_tracks(&raw_tracks);
    let skipped = (unsupported_count > 0)
        .then(|| format!("Skipped {unsupported_count} unsupported subtitle track(s)."));
    if tracks.is_empty() {
        let message = if unsupported_count > 0 {
            "No supported subtitle tracks were found.".to_string()
        } else {
            "No embedded subtitle tracks were found.".to_string()
        };
        return Ok(empty_extraction(message, &skipped));
    }
    let Some(located) = find_matroska_seek_head_cues(&header, segment_data_start) else {
        return Ok(empty_extraction(
            "Cues index was not found; subtitles were not extracted.".to_string(),
            &skipped,
        ));
    };
    let Some(cues_relative) = located
        .cues_offset
        .checked_sub(located.segment_data_start)
    else {
        return Ok(empty_extraction(
            "Cues index offset is invalid; subtitles were not extracted.".to_string(),
            &skipped,
        ));
    };
    let cues_started = Instant::now();
    let cues_bytes = match fetch_cues_element(
        reader.as_ref(),
        located.cues_offset,
        total_len,
    )
    .await
    {
        Ok(Some(bytes)) => bytes,
        Ok(None) => {
            return Ok(empty_extraction(
                "Cues index could not be read; subtitles were not extracted.".to_string(),
                &skipped,
            ));
        }
        Err(error) => {
            return Ok(empty_extraction(
                format!("Could not read Cues index: {error}"),
                &skipped,
            ));
        }
    };
    progress(0.1);
    let cues_elapsed = cues_started.elapsed().as_secs_f64().max(0.001);
    let cues_len = cues_bytes.len() as f64;
    let throughput = if cues_len > 0.0 {
        (cues_len / cues_elapsed).max(1.0)
    } else {
        CUE_BLOCK_ASSUMED_THROUGHPUT_BYTES
    };
    let cluster_positions = parse_all_cue_cluster_positions(&cues_bytes);
    if cluster_positions.is_empty() {
        return Ok(empty_extraction(
            "Cues index has no cluster positions; subtitles were not extracted."
                .to_string(),
            &skipped,
        ));
    }
    let header_lengths = derive_cluster_header_lengths(&cluster_positions, cues_relative);
    let mut plans: Vec<TrackPlan> = Vec::new();
    let mut all_addresses: Vec<u64> = Vec::new();
    for track in tracks {
        let entries = parse_subtitle_cue_entries(
            &cues_bytes,
            located.timecode_scale,
            track.track_number,
        );
        let mut addressed = Vec::new();
        for entry in entries {
            let Some(header_length) = header_lengths
                .get(&entry.cluster_position)
                .copied()
            else {
                continue;
            };
            let Some(address) = located
                .segment_data_start
                .checked_add(entry.cluster_position)
                .and_then(|value| value.checked_add(header_length))
                .and_then(|value| value.checked_add(entry.relative_position))
            else {
                continue;
            };
            all_addresses.push(address);
            addressed.push(AddressedCue { entry, address });
        }
        if !addressed.is_empty() {
            plans.push(TrackPlan { track, addressed });
        }
    }
    if all_addresses.is_empty() {
        return Ok(empty_extraction(
            "No subtitle cue blocks were found in the Cues index.".to_string(),
            &skipped,
        ));
    }

    let probe = calibrate_request_seconds(Arc::clone(&reader), &all_addresses).await;
    progress(0.15);
    let target_seconds = (CUE_BLOCK_TARGET_SECONDS - probe.1).max(5.0);
    let merge_gap = choose_merge_gap(
        &all_addresses,
        located.cues_offset,
        probe.0,
        throughput,
        target_seconds,
    );
    let fetched = fetch_blocks_at(Arc::clone(&reader), &all_addresses, merge_gap, &|fraction| {
        progress(0.15 + 0.70 * fraction.clamp(0.0, 1.0));
    })
    .await;
    progress(0.85);

    let base = base_stem(base_filename);
    let mut files: Vec<SubtitleFile> = Vec::new();
    let mut used_names = HashSet::new();
    let mut tracks_without_cues = 0usize;
    for plan in plans {
        let mut cues: Vec<RawSubtitleCue> = Vec::new();
        for item in &plan.addressed {
            let Some((window, offset)) = fetched.get(item.address) else {
                continue;
            };
            let Some(block_ref) = read_matroska_block(window, offset) else {
                continue;
            };
            if block_ref.track_number != plan.track.track_number {
                continue;
            }
            let timestamp_ticks =
                item.entry.start_ticks as i128 - block_ref.relative_timestamp as i128;
            if timestamp_ticks < 0 {
                continue;
            }
            let exact_storage: Option<Vec<u8>> = if block_ref.element_end <= window.len() {
                None
            } else {
                let Some(element_length) = block_ref
                    .element_end
                    .checked_sub(block_ref.element_start)
                else {
                    continue;
                };
                let Some(end) = item.address.checked_add(element_length as u64) else {
                    continue;
                };
                let Ok(exact) = reader.read_range(item.address..end).await else {
                    continue;
                };
                let Some(recheck) = read_matroska_block(&exact, 0) else {
                    continue;
                };
                if recheck.element_end > exact.len() {
                    continue;
                }
                Some(exact[recheck.element_start..recheck.element_end].to_vec())
            };
            let block_slice: &[u8] = match &exact_storage {
                Some(bytes) => bytes.as_slice(),
                None => &window[block_ref.element_start..block_ref.element_end],
            };
            let Some(parsed) = parse_block_element(block_slice) else {
                continue;
            };
            if parsed.track_number != plan.track.track_number {
                continue;
            }
            for frame in parsed.frames {
                let decoded = if plan.track.zlib {
                    match decompress_to_vec_zlib(frame) {
                        Ok(data) => data,
                        Err(_) => continue,
                    }
                } else {
                    frame.to_vec()
                };
                let payload = String::from_utf8_lossy(&decoded).into_owned();
                cues.push(RawSubtitleCue {
                    start_ticks: item.entry.start_ticks,
                    duration_ms: item.entry.duration_ms,
                    block_duration_ticks: parsed.duration_ticks,
                    order: cues.len(),
                    payload,
                });
            }
        }
        if cues.is_empty() {
            tracks_without_cues += 1;
            continue;
        }
        let formatted = match plan.track.codec {
            SubtitleCodec::Srt => format_srt(&mut cues, located.timecode_scale),
            SubtitleCodec::Vtt => format_vtt(&mut cues, located.timecode_scale),
            SubtitleCodec::Ass => format_ass(
                &mut cues,
                located.timecode_scale,
                &plan.track.codec_private,
            ),
        };
        let Some(bytes) = formatted else {
            continue;
        };
        let language = match plan.track.language.as_deref() {
            Some(language) => short_language(language, plan.track.ordinal),
            None => format!("track{}", plan.track.ordinal),
        };
        let stem = format!("{}.{}", base, sanitize_component(&language));
        let desired = format!("{}.{}", stem, plan.track.codec.extension());
        let name = unique_name(&desired, &mut used_names);
        files.push(SubtitleFile { name, bytes });
    }

    let mut warnings: Vec<String> = Vec::new();
    if let Some(skipped) = skipped {
        warnings.push(skipped);
    }
    if files.is_empty() {
        if tracks_without_cues > 0 {
            warnings.push(
                "No subtitle cues could be extracted from the Cues index.".to_string(),
            );
        } else {
            warnings.push("No subtitles were extracted from the Cues index.".to_string());
        }
    }
    let warning = (!warnings.is_empty()).then(|| warnings.join(" "));
    progress(0.95);
    Ok(SubtitleExtraction {
        is_matroska: true,
        files,
        warning,
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use miniz_oxide::deflate::compress_to_vec_zlib;
    use std::sync::Mutex;

    struct MemoryReader {
        bytes: Vec<u8>,
        reads: Mutex<Vec<(u64, u64)>>,
    }

    impl MemoryReader {
        fn new(bytes: Vec<u8>) -> Arc<Self> {
            Arc::new(Self {
                bytes,
                reads: Mutex::new(Vec::new()),
            })
        }

        fn requests(&self) -> Vec<(u64, u64)> {
            self.reads.lock().unwrap().clone()
        }
    }

    impl RangeReader for MemoryReader {
        fn total_len(&self) -> u64 {
            self.bytes.len() as u64
        }

        fn read_range<'a>(
            &'a self,
            range: Range<u64>,
        ) -> Pin<Box<dyn Future<Output = io::Result<Vec<u8>>> + Send + 'a>> {
            Box::pin(async move {
                self.reads
                    .lock()
                    .unwrap()
                    .push((range.start, range.end));
                let len = self.bytes.len() as u64;
                let start = range.start.min(len) as usize;
                let end = range.end.min(len) as usize;
                if start >= end {
                    return Ok(Vec::new());
                }
                Ok(self.bytes[start..end].to_vec())
            })
        }
    }

    fn id_bytes(id: u64) -> Vec<u8> {
        let bytes = id.to_be_bytes();
        let start = bytes
            .iter()
            .position(|&byte| byte != 0)
            .unwrap_or(bytes.len() - 1);
        bytes[start..].to_vec()
    }

    fn size_bytes(size: u64) -> Vec<u8> {
        for len in 1..=8usize {
            let max = (1u64 << (7 * len)) - 1;
            if size < max {
                let mut out = vec![0u8; len];
                let mut rest = size;
                for index in (1..len).rev() {
                    out[index] = (rest & 0xff) as u8;
                    rest >>= 8;
                }
                out[0] = (0x80u8 >> (len - 1)) | rest as u8;
                return out;
            }
        }
        panic!("size too large");
    }

    fn cat(parts: &[Vec<u8>]) -> Vec<u8> {
        let mut out = Vec::new();
        for part in parts {
            out.extend_from_slice(part);
        }
        out
    }

    fn el(id: u64, payload: &[u8]) -> Vec<u8> {
        let mut out = id_bytes(id);
        out.extend_from_slice(&size_bytes(payload.len() as u64));
        out.extend_from_slice(payload);
        out
    }

    fn uint_bytes(value: u64) -> Vec<u8> {
        let bytes = value.to_be_bytes();
        let start = bytes
            .iter()
            .position(|&byte| byte != 0)
            .unwrap_or(bytes.len() - 1);
        bytes[start..].to_vec()
    }

    fn uint_el(id: u64, value: u64) -> Vec<u8> {
        el(id, &uint_bytes(value))
    }

    fn segment(payload: &[u8]) -> Vec<u8> {
        let mut out = id_bytes(MATROSKA_ID_SEGMENT);
        out.extend_from_slice(&[0x01, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff]);
        out.extend_from_slice(payload);
        out
    }

    fn ebml_header() -> Vec<u8> {
        el(EBML_ID_HEADER, &el(0x4282, b"matroska"))
    }

    fn simple_block(track: u64, relative_ts: i16, flags: u8, body: &[u8]) -> Vec<u8> {
        let mut payload = size_bytes(track);
        payload.extend_from_slice(&relative_ts.to_be_bytes());
        payload.push(flags);
        payload.extend_from_slice(body);
        el(MATROSKA_ID_SIMPLEBLOCK, &payload)
    }

    fn cluster(blocks: &[Vec<u8>]) -> (Vec<u8>, Vec<u64>) {
        let mut payload = Vec::new();
        let mut offsets = Vec::with_capacity(blocks.len());
        for block in blocks {
            offsets.push(payload.len() as u64);
            payload.extend_from_slice(block);
        }
        (el(MATROSKA_ID_CLUSTER, &payload), offsets)
    }

    fn track_entry_with(
        number: u64,
        track_type: u64,
        codec: &str,
        language: &str,
        codec_private: Option<&[u8]>,
        compression_algo: Option<u64>,
    ) -> Vec<u8> {
        let mut parts = vec![
            uint_el(MATROSKA_ID_TRACKNUMBER, number),
            uint_el(MATROSKA_ID_TRACKTYPE, track_type),
            el(MATROSKA_ID_CODECID, codec.as_bytes()),
        ];
        if !language.is_empty() {
            parts.push(el(MATROSKA_ID_LANGUAGE, language.as_bytes()));
        }
        if let Some(private) = codec_private {
            parts.push(el(MATROSKA_ID_CODECPRIVATE, private));
        }
        if let Some(algo) = compression_algo {
            let compression = el(
                MATROSKA_ID_CONTENTCOMPRESSION,
                &uint_el(MATROSKA_ID_CONTENTCOMPALGO, algo),
            );
            let encoding = el(
                MATROSKA_ID_CONTENTENCODING,
                &cat(&[
                    uint_el(MATROSKA_ID_CONTENTENCODINGTYPE, 0),
                    compression,
                ]),
            );
            parts.push(el(MATROSKA_ID_CONTENTENCODINGS, &encoding));
        }
        el(MATROSKA_ID_TRACKENTRY, &cat(&parts))
    }

    fn subtitle_track(number: u64, codec: &str, language: &str) -> Vec<u8> {
        track_entry_with(number, TRACK_TYPE_SUBTITLE, codec, language, None, None)
    }

    fn video_track(number: u64) -> Vec<u8> {
        track_entry_with(number, 1, "V_MPEG4/ISO/AVC", "", None, None)
    }

    fn build_mkv(
        timecode_scale: u64,
        tracks: &[Vec<u8>],
        clusters: &[Vec<u8>],
        cues: &[(u64, u64, usize, u64, Option<u64>)],
    ) -> Vec<u8> {
        let ebml = ebml_header();
        let info = el(
            MATROSKA_ID_INFO,
            &uint_el(MATROSKA_ID_TIMECODESCALE, timecode_scale),
        );
        let tracks_el = el(MATROSKA_ID_TRACKS, &cat(tracks));
        let cues_id = MATROSKA_ID_CUES.to_be_bytes()[4..].to_vec();
        let seek_head_template = el(
            MATROSKA_ID_SEEKHEAD,
            &el(
                MATROSKA_ID_SEEKENTRY,
                &cat(&[
                    el(MATROSKA_ID_SEEKID, &cues_id),
                    el(MATROSKA_ID_SEEKPOSITION, &0u64.to_be_bytes()),
                ]),
            ),
        );
        let clusters_offset = seek_head_template.len() + info.len() + tracks_el.len();
        let mut cluster_offsets = Vec::with_capacity(clusters.len());
        let mut cluster_blob = Vec::new();
        for cluster_bytes in clusters {
            cluster_offsets.push(cluster_blob.len() + clusters_offset);
            cluster_blob.extend_from_slice(cluster_bytes);
        }
        let cues_relative = (clusters_offset + cluster_blob.len()) as u64;
        let seek_head = el(
            MATROSKA_ID_SEEKHEAD,
            &el(
                MATROSKA_ID_SEEKENTRY,
                &cat(&[
                    el(MATROSKA_ID_SEEKID, &cues_id),
                    el(MATROSKA_ID_SEEKPOSITION, &cues_relative.to_be_bytes()),
                ]),
            ),
        );
        assert_eq!(seek_head.len(), seek_head_template.len());
        let mut points = Vec::new();
        for &(cue_time, track, cluster_index, relative, duration) in cues {
            let mut position_fields = vec![
                uint_el(MATROSKA_ID_CUETRACK, track),
                uint_el(
                    MATROSKA_ID_CUECLUSTERPOSITION,
                    cluster_offsets[cluster_index] as u64,
                ),
                uint_el(MATROSKA_ID_CUERELATIVEPOSITION, relative),
            ];
            if let Some(duration) = duration {
                position_fields.push(uint_el(MATROSKA_ID_CUEDURATION, duration));
            }
            points.push(el(
                MATROSKA_ID_POINTENTRY,
                &cat(&[
                    uint_el(MATROSKA_ID_CUETIME, cue_time),
                    el(MATROSKA_ID_CUETRACKPOSITION, &cat(&position_fields)),
                ]),
            ));
        }
        let cues_el = el(MATROSKA_ID_CUES, &cat(&points));
        let mut payload = Vec::new();
        payload.extend_from_slice(&seek_head);
        payload.extend_from_slice(&info);
        payload.extend_from_slice(&tracks_el);
        payload.extend_from_slice(&cluster_blob);
        payload.extend_from_slice(&cues_el);
        cat(&[ebml, segment(&payload)])
    }

    fn point_entry(
        cue_time: u64,
        track: u64,
        cluster: u64,
        relative: u64,
        duration: Option<u64>,
    ) -> Vec<u8> {
        let mut fields = vec![
            uint_el(MATROSKA_ID_CUETRACK, track),
            uint_el(MATROSKA_ID_CUECLUSTERPOSITION, cluster),
            uint_el(MATROSKA_ID_CUERELATIVEPOSITION, relative),
        ];
        if let Some(duration) = duration {
            fields.push(uint_el(MATROSKA_ID_CUEDURATION, duration));
        }
        el(
            MATROSKA_ID_POINTENTRY,
            &cat(&[
                uint_el(MATROSKA_ID_CUETIME, cue_time),
                el(MATROSKA_ID_CUETRACKPOSITION, &cat(&fields)),
            ]),
        )
    }

    #[test]
    fn vint_and_cluster_header_helpers_round_trip() {
        for value in [0u64, 1, 126, 127, 16_382, 16_383, 100_000, (1u64 << 30) + 5] {
            let bytes = size_bytes(value);
            let parsed = read_vint(&bytes, 0, VintMode::Size).expect("vint");
            assert_eq!(parsed.value, value);
            assert_eq!(parsed.length, bytes.len());
            assert!(!parsed.unknown);
            assert_eq!(ebml_size_field_length(value), bytes.len() as u64);
        }
        let id = id_bytes(MATROSKA_ID_CUES);
        let parsed_id = read_vint(&id, 0, VintMode::Id).expect("id");
        assert_eq!(parsed_id.value, MATROSKA_ID_CUES);
        assert_eq!(parsed_id.length, 4);
        let unknown_size = [0x01, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff];
        let unknown = read_vint(&unknown_size, 0, VintMode::Size).expect("unknown");
        assert!(unknown.unknown);
        assert_eq!(unknown.length, 8);
        assert!(read_vint(&[], 0, VintMode::Size).is_none());
        assert!(read_vint(&[0x00], 0, VintMode::Size).is_none());
        assert!(read_vint(&[0x40], 0, VintMode::Size).is_none());
        assert_eq!(read_uint(&[0x01, 0x02, 0x03], 0, 3), Some(0x010203));
        assert_eq!(read_uint(&[0x01, 0x02], 0, 3), None);
        for payload_len in [10usize, 200, 5_000, 100_000] {
            let cluster_el = el(MATROSKA_ID_CLUSTER, &vec![0u8; payload_len]);
            assert_eq!(
                cluster_header_length(cluster_el.len() as u64),
                Some((4 + size_bytes(payload_len as u64).len()) as u64)
            );
        }
        assert_eq!(cluster_header_length(3), None);
    }

    #[test]
    fn inspect_header_classifies_containers() {
        assert!(matches!(
            inspect_header(b"not matroska"),
            HeaderProbe::NotMatroska
        ));
        assert!(matches!(inspect_header(&[]), HeaderProbe::Incomplete));
        assert!(matches!(
            inspect_header(&[0x1A, 0x45]),
            HeaderProbe::Incomplete
        ));
        let mkv = build_mkv(1_000_000, &[], &[], &[]);
        match inspect_header(&mkv) {
            HeaderProbe::Ready { segment_data_start } => {
                assert!(segment_data_start > 0);
                assert!(segment_data_start < mkv.len());
            }
            _ => panic!("expected ready header"),
        }
        assert!(matches!(
            inspect_header(&mkv[..10]),
            HeaderProbe::Incomplete
        ));
        let bad_segment = cat(&[ebml_header(), el(0x1853_8068, &[])]);
        assert!(matches!(
            inspect_header(&bad_segment),
            HeaderProbe::Invalid(_)
        ));
        let ebml = ebml_header();
        let mut payload = el(
            MATROSKA_ID_INFO,
            &uint_el(MATROSKA_ID_TIMECODESCALE, 1_000_000),
        );
        payload.extend_from_slice(&el(MATROSKA_ID_CLUSTER, &[]));
        let no_tracks = cat(&[ebml, segment(&payload)]);
        assert!(matches!(
            inspect_header(&no_tracks),
            HeaderProbe::Invalid(_)
        ));
    }

    #[test]
    fn parses_tracks_cues_and_compression_markers() {
        let ass_private = b"[Script Info]\nTitle: Test\n";
        let compressed_private = compress_to_vec_zlib(ass_private, 6);
        let tracks = vec![
            video_track(1),
            subtitle_track(2, "S_TEXT/UTF8", "eng"),
            track_entry_with(
                3,
                TRACK_TYPE_SUBTITLE,
                "S_TEXT/ASS",
                "rus",
                Some(&compressed_private),
                Some(0),
            ),
            track_entry_with(
                4,
                TRACK_TYPE_SUBTITLE,
                "S_TEXT/UTF8",
                "deu",
                None,
                Some(3),
            ),
        ];
        let (cluster_el, offsets) = cluster(&[simple_block(2, 5, 0, b"Line")]);
        let mkv = build_mkv(
            2_000_000,
            &tracks,
            &[cluster_el],
            &[
                (100, 2, 0, offsets[0], Some(7)),
                (200, 3, 0, offsets[0], None),
            ],
        );
        match inspect_header(&mkv) {
            HeaderProbe::Ready { segment_data_start } => {
                let parsed = parse_matroska_tracks(&mkv, segment_data_start);
                assert_eq!(parsed.len(), 4);
                assert_eq!(parsed[0].track_number, 1);
                assert_eq!(parsed[0].track_type, 1);
                assert_eq!(parsed[0].codec_id, "V_MPEG4/ISO/AVC");
                assert_eq!(parsed[1].track_number, 2);
                assert_eq!(parsed[1].track_type, TRACK_TYPE_SUBTITLE);
                assert_eq!(parsed[1].codec_id, "S_TEXT/UTF8");
                assert_eq!(parsed[1].language, "eng");
                assert_eq!(parsed[1].compression, TrackCompression::None);
                assert_eq!(parsed[2].language, "rus");
                assert_eq!(parsed[2].compression, TrackCompression::Zlib);
                assert_eq!(parsed[2].codec_private, compressed_private);
                assert_eq!(parsed[3].compression, TrackCompression::Unsupported);
                let (collected, unsupported) = collect_subtitle_tracks(&parsed);
                assert_eq!(unsupported, 1);
                assert_eq!(collected.len(), 2);
                assert_eq!(collected[0].ordinal, 1);
                assert_eq!(collected[0].codec, SubtitleCodec::Srt);
                assert_eq!(collected[1].ordinal, 2);
                assert_eq!(collected[1].codec, SubtitleCodec::Ass);
                assert_eq!(collected[1].codec_private, ass_private.to_vec());
            }
            _ => panic!("expected header"),
        }
        let cues = el(
            MATROSKA_ID_CUES,
            &cat(&[
                point_entry(100, 2, 77, 12, Some(7)),
                point_entry(200, 3, 77, 40, None),
                point_entry(300, 4, 50, 1, None),
            ]),
        );
        let track2 = parse_subtitle_cue_entries(&cues, 2_000_000, 2);
        assert_eq!(track2.len(), 1);
        assert_eq!(track2[0].start_ticks, 100);
        assert_eq!(track2[0].duration_ms, Some(14));
        assert_eq!(track2[0].cluster_position, 77);
        assert_eq!(track2[0].relative_position, 12);
        let track3 = parse_subtitle_cue_entries(&cues, 2_000_000, 3);
        assert_eq!(track3.len(), 1);
        assert_eq!(track3[0].duration_ms, None);
        assert_eq!(track3[0].relative_position, 40);
        let track4 = parse_subtitle_cue_entries(&cues, 2_000_000, 4);
        assert_eq!(track4.len(), 1);
        assert_eq!(track4[0].cluster_position, 50);
        assert!(parse_subtitle_cue_entries(&cues, 2_000_000, 9).is_empty());
        assert_eq!(parse_all_cue_cluster_positions(&cues), vec![50, 77]);
    }

    #[tokio::test]
    async fn extracts_srt_ass_and_vtt_from_cues() {
        let tracks = vec![
            video_track(1),
            subtitle_track(2, "S_TEXT/UTF8", "eng"),
            track_entry_with(
                3,
                TRACK_TYPE_SUBTITLE,
                "S_TEXT/ASS",
                "rus",
                Some(b"[Script Info]\nTitle: Custom\n"),
                None,
            ),
            subtitle_track(4, "S_TEXT/WEBVTT", "deu"),
            subtitle_track(5, "S_HDMV/PGS", ""),
            subtitle_track(6, "S_TEXT/UTF8", ""),
        ];
        let (c0, o0) = cluster(&[simple_block(2, -200, 0, b"Hello\\Nworld")]);
        let (c1, o1) = cluster(&[simple_block(2, 0, 0, b"Second")]);
        let (c2, o2) = cluster(&[simple_block(2, 0, 0, b"Third")]);
        let (c3, o3) = cluster(&[
            simple_block(3, 0, 0, b"2,0,Default,,0,0,0,,Second"),
            simple_block(3, 0, 0, b"1,0,Default,,0,0,0,,First"),
        ]);
        let (c4, o4) = cluster(&[simple_block(4, 0, 0, b"Hi there")]);
        let (c5, o5) = cluster(&[simple_block(6, 0, 0, b"No lang")]);
        let mkv = build_mkv(
            1_000_000,
            &tracks,
            &[c0, c1, c2, c3, c4, c5],
            &[
                (1000, 2, 0, o0[0], Some(1500)),
                (3000, 2, 1, o1[0], None),
                (6000, 2, 2, o2[0], None),
                (2000, 3, 3, o3[0], Some(500)),
                (2000, 3, 3, o3[1], Some(500)),
                (4000, 4, 4, o4[0], Some(500)),
                (7000, 6, 5, o5[0], Some(500)),
            ],
        );
        let extraction = extract_subtitles(MemoryReader::new(mkv), "Shows/Show.MKV")
            .await
            .expect("extract");
        assert!(extraction.is_matroska);
        assert_eq!(extraction.files.len(), 4);
        let names: Vec<&str> = extraction
            .files
            .iter()
            .map(|file| file.name.as_str())
            .collect();
        assert_eq!(
            names,
            vec!["Show.en.srt", "Show.ru.ass", "Show.de.vtt", "Show.track5.srt"]
        );
        assert_eq!(
            extraction.warning.as_deref(),
            Some("Skipped 1 unsupported subtitle track(s).")
        );
        let srt = String::from_utf8(extraction.files[0].bytes.clone()).unwrap();
        assert_eq!(
            srt,
            "1\n00:00:01,000 --> 00:00:02,500\nHello\nworld\n\n2\n00:00:03,000 --> 00:00:06,000\nSecond\n\n3\n00:00:06,000 --> 00:00:08,000\nThird\n\n"
        );
        let ass = String::from_utf8(extraction.files[1].bytes.clone()).unwrap();
        assert_eq!(
            ass,
            "[Script Info]\nTitle: Custom\nDialogue: 0,0:00:02.00,0:00:02.50,Default,,0,0,0,,First\nDialogue: 0,0:00:02.00,0:00:02.50,Default,,0,0,0,,Second\n"
        );
        let vtt = String::from_utf8(extraction.files[2].bytes.clone()).unwrap();
        assert_eq!(
            vtt,
            "WEBVTT\n\n00:00:04.000 --> 00:00:04.500\nHi there\n\n"
        );
        let no_lang = String::from_utf8(extraction.files[3].bytes.clone()).unwrap();
        assert_eq!(
            no_lang,
            "1\n00:00:07,000 --> 00:00:07,500\nNo lang\n\n"
        );
    }

    #[test]
    fn formats_subtitles_with_duration_fallbacks() {
        let mut srt_cues = vec![
            RawSubtitleCue {
                start_ticks: 3_000,
                duration_ms: Some(999),
                block_duration_ticks: Some(2_500),
                order: 0,
                payload: "First\\Nline".to_string(),
            },
            RawSubtitleCue {
                start_ticks: 1_000,
                duration_ms: Some(400),
                block_duration_ticks: None,
                order: 1,
                payload: "Second".to_string(),
            },
            RawSubtitleCue {
                start_ticks: 5_000,
                duration_ms: Some(700),
                block_duration_ticks: None,
                order: 2,
                payload: "Third".to_string(),
            },
        ];
        let srt = String::from_utf8(format_srt(&mut srt_cues, 1_000_000).unwrap()).unwrap();
        assert_eq!(
            srt,
            "1\n00:00:01,000 --> 00:00:01,400\nSecond\n\n2\n00:00:03,000 --> 00:00:05,500\nFirst\nline\n\n3\n00:00:05,000 --> 00:00:05,700\nThird\n\n"
        );
        let mut vtt_cues = vec![
            RawSubtitleCue {
                start_ticks: 0,
                duration_ms: None,
                block_duration_ticks: None,
                order: 0,
                payload: "A".to_string(),
            },
            RawSubtitleCue {
                start_ticks: 2_000,
                duration_ms: None,
                block_duration_ticks: None,
                order: 1,
                payload: "B".to_string(),
            },
        ];
        let vtt = String::from_utf8(format_vtt(&mut vtt_cues, 1_000_000).unwrap()).unwrap();
        assert_eq!(
            vtt,
            "WEBVTT\n\n00:00:00.000 --> 00:00:02.000\nA\n\n00:00:02.000 --> 00:00:04.000\nB\n\n"
        );
        let mut ass_cues = vec![RawSubtitleCue {
            start_ticks: 10,
            duration_ms: None,
            block_duration_ticks: Some(1_234),
            order: 0,
            payload: "0,2,Style,,1,2,3,fx,Text, with, commas".to_string(),
        }];
        let ass = String::from_utf8(format_ass(&mut ass_cues, 1_000_000, b"").unwrap()).unwrap();
        assert!(ass.starts_with(DEFAULT_ASS_HEADER));
        assert!(ass.ends_with(
            "Dialogue: 2,0:00:00.01,0:00:01.24,Style,,1,2,3,fx,Text, with, commas\n"
        ));
        let fallback =
            String::from_utf8(format_ass(&mut ass_cues, 1_000_000, b"\xff\xfe").unwrap())
                .unwrap();
        assert!(fallback.starts_with(DEFAULT_ASS_HEADER));
        let mut empty: Vec<RawSubtitleCue> = Vec::new();
        assert!(format_srt(&mut empty, 1_000_000).is_none());
        assert!(format_vtt(&mut empty, 1_000_000).is_none());
        assert!(format_ass(&mut empty, 1_000_000, b"").is_none());
    }

    #[test]
    fn decodes_simpleblock_lacing_and_block_groups() {
        let xiph = [0x02u8, 2, 2, b'a', b'b', b'c', b'd', b'e'];
        let frames = parse_frames(&xiph, 0, xiph.len(), 1).expect("xiph");
        assert_eq!(
            frames,
            vec![
                b"ab".as_slice(),
                b"cd".as_slice(),
                b"e".as_slice()
            ]
        );
        let fixed = [0x02u8, b'a', b'b', b'c', b'd', b'e', b'f'];
        let frames = parse_frames(&fixed, 0, fixed.len(), 2).expect("fixed");
        assert_eq!(
            frames,
            vec![
                b"ab".as_slice(),
                b"cd".as_slice(),
                b"ef".as_slice()
            ]
        );
        let ebml = [0x02u8, 0x82, 0xC0, b'a', b'b', b'c', b'd', b'e', b'f'];
        let frames = parse_frames(&ebml, 0, ebml.len(), 3).expect("ebml");
        assert_eq!(
            frames,
            vec![
                b"ab".as_slice(),
                b"cde".as_slice(),
                b"f".as_slice()
            ]
        );
        assert!(parse_frames(&[], 0, 0, 1).is_none());
        assert!(parse_frames(&[0u8], 0, 1, 9).is_none());
        let sb = simple_block(2, -200, 0, b"x");
        let block_ref = read_matroska_block(&sb, 0).expect("block ref");
        assert_eq!(block_ref.track_number, 2);
        assert_eq!(block_ref.relative_timestamp, -200);
        assert_eq!(block_ref.element_start, 0);
        assert_eq!(block_ref.element_end, sb.len());
        let mut block_payload = size_bytes(3);
        block_payload.extend_from_slice(&(-5i16).to_be_bytes());
        block_payload.push(0);
        block_payload.extend_from_slice(b"grouped");
        let group = el(
            MATROSKA_ID_BLOCKGROUP,
            &cat(&[
                uint_el(MATROSKA_ID_BLOCKDURATION, 900),
                el(MATROSKA_ID_BLOCK, &block_payload),
            ]),
        );
        let decoded = parse_block_element(&group).expect("group");
        assert_eq!(decoded.track_number, 3);
        assert_eq!(decoded.duration_ticks, Some(900));
        assert_eq!(decoded.frames, vec![b"grouped".as_slice()]);
    }

    #[tokio::test]
    async fn extracts_zlib_compressed_subtitles() {
        let header = b"[Script Info]\nTitle: Compressed\n";
        let frame = compress_to_vec_zlib(b"0,0,Default,,0,0,0,,Secret line", 6);
        let private = compress_to_vec_zlib(header, 6);
        let tracks = vec![
            track_entry_with(
                2,
                TRACK_TYPE_SUBTITLE,
                "S_TEXT/ASS",
                "eng",
                Some(&private),
                Some(0),
            ),
            track_entry_with(
                3,
                TRACK_TYPE_SUBTITLE,
                "S_TEXT/UTF8",
                "rus",
                None,
                Some(99),
            ),
        ];
        let (c0, o0) = cluster(&[simple_block(2, 0, 0, &frame)]);
        let (c1, o1) = cluster(&[simple_block(2, 0, 0, b"not zlib")]);
        let mkv = build_mkv(
            1_000_000,
            &tracks,
            &[c0, c1],
            &[
                (500, 2, 0, o0[0], Some(300)),
                (1500, 2, 1, o1[0], Some(300)),
            ],
        );
        let extraction = extract_subtitles(MemoryReader::new(mkv), "Clip.mkv")
            .await
            .expect("extract");
        assert_eq!(extraction.files.len(), 1);
        assert_eq!(extraction.files[0].name, "Clip.en.ass");
        let text = String::from_utf8(extraction.files[0].bytes.clone()).unwrap();
        assert!(text.starts_with("[Script Info]\nTitle: Compressed\n"));
        assert!(text.contains(
            "Dialogue: 0,0:00:00.50,0:00:00.80,Default,,0,0,0,,Secret line\n"
        ));
        assert_eq!(text.matches("Dialogue:").count(), 1);
        assert_eq!(
            extraction.warning.as_deref(),
            Some("Skipped 1 unsupported subtitle track(s).")
        );
    }

    #[tokio::test]
    async fn fetches_exact_block_beyond_probe_window() {
        let long_text = "a".repeat(5_000);
        let block = simple_block(2, 0, 0, long_text.as_bytes());
        let element_len = block.len() as u64;
        let (c0, o0) = cluster(&[block]);
        let tracks = vec![subtitle_track(2, "S_TEXT/UTF8", "eng")];
        let mkv = build_mkv(
            1_000_000,
            &tracks,
            &[c0],
            &[(1_000, 2, 0, o0[0], Some(500))],
        );
        let reader = MemoryReader::new(mkv);
        let extraction = extract_subtitles(Arc::clone(&reader), "Long.mkv")
            .await
            .expect("extract");
        assert_eq!(extraction.files.len(), 1);
        let text = String::from_utf8(extraction.files[0].bytes.clone()).unwrap();
        assert!(text.contains(&long_text));
        assert!(reader
            .requests()
            .iter()
            .any(|&(start, end)| start > 0 && end - start == element_len));
    }

    #[tokio::test]
    async fn reports_progress_while_extracting() {
        let block = simple_block(2, 0, 0, b"Progress line");
        let (c0, o0) = cluster(&[block]);
        let tracks = vec![subtitle_track(2, "S_TEXT/UTF8", "eng")];
        let mkv = build_mkv(
            1_000_000,
            &tracks,
            &[c0],
            &[(1_000, 2, 0, o0[0], Some(500))],
        );
        let samples = Arc::new(Mutex::new(Vec::new()));
        let sink = Arc::clone(&samples);
        let extraction = extract_subtitles_with_progress(
            MemoryReader::new(mkv),
            "Progress.mkv",
            Arc::new(move |fraction| sink.lock().unwrap().push(fraction)),
        )
        .await
        .expect("extract");
        assert_eq!(extraction.files.len(), 1);
        let samples = samples.lock().unwrap();
        assert!(!samples.is_empty());
        assert!(samples.windows(2).all(|pair| pair[0] <= pair[1]));
        assert!(samples.last().is_some_and(|&fraction| fraction >= 0.9));
    }

    #[tokio::test]
    async fn reports_non_matroska_and_missing_index_cases() {
        let extraction = extract_subtitles(MemoryReader::new(b"hello world".to_vec()), "clip.mp4")
            .await
            .expect("non mkv");
        assert!(!extraction.is_matroska);
        assert!(extraction.files.is_empty());
        assert!(extraction
            .warning
            .as_deref()
            .unwrap()
            .contains("not a Matroska"));
        let video_only = build_mkv(1_000_000, &[video_track(1)], &[], &[]);
        let extraction = extract_subtitles(MemoryReader::new(video_only), "clip.mkv")
            .await
            .expect("video only");
        assert!(extraction.is_matroska);
        assert!(extraction.files.is_empty());
        assert_eq!(
            extraction.warning.as_deref(),
            Some("No embedded subtitle tracks were found.")
        );
        let pgs_only = build_mkv(
            1_000_000,
            &[subtitle_track(2, "S_HDMV/PGS", "eng")],
            &[],
            &[],
        );
        let extraction = extract_subtitles(MemoryReader::new(pgs_only), "clip.mkv")
            .await
            .expect("pgs only");
        assert_eq!(
            extraction.warning.as_deref(),
            Some("No supported subtitle tracks were found. Skipped 1 unsupported subtitle track(s).")
        );
        let tracks_el = el(
            MATROSKA_ID_TRACKS,
            &cat(&[subtitle_track(2, "S_TEXT/UTF8", "eng")]),
        );
        let mut payload = el(
            MATROSKA_ID_INFO,
            &uint_el(MATROSKA_ID_TIMECODESCALE, 1_000_000),
        );
        payload.extend_from_slice(&tracks_el);
        payload.extend_from_slice(&el(MATROSKA_ID_CLUSTER, &[]));
        let no_seek = cat(&[ebml_header(), segment(&payload)]);
        let extraction = extract_subtitles(MemoryReader::new(no_seek), "clip.mkv")
            .await
            .expect("no seek");
        assert_eq!(
            extraction.warning.as_deref(),
            Some("Cues index was not found; subtitles were not extracted.")
        );
    }

    #[test]
    fn builds_store_zip_with_unique_and_external_names() {
        let extraction = SubtitleExtraction {
            is_matroska: true,
            files: vec![
                SubtitleFile {
                    name: "Show.en.srt".to_string(),
                    bytes: b"one".to_vec(),
                },
                SubtitleFile {
                    name: "Show.en.srt".to_string(),
                    bytes: b"two".to_vec(),
                },
            ],
            warning: Some("partial".to_string()),
        };
        let external = vec![
            ("../dir/Ext.srt".to_string(), b"ext".to_vec()),
            ("SHOW.EN.SRT".to_string(), b"dup".to_vec()),
            ("   ".to_string(), b"blank".to_vec()),
        ];
        let archive = build_subtitle_archive(extraction, external).expect("archive");
        assert_eq!(
            archive.names,
            vec![
                "Show.en.srt",
                "Show.en-2.srt",
                "Ext.srt",
                "SHOW.EN-3.SRT",
                "subtitle-3"
            ]
        );
        assert_eq!(archive.warning.as_deref(), Some("partial"));
        let zip = &archive.zip_bytes;
        assert_eq!(&zip[..4], &[0x50, 0x4b, 0x03, 0x04]);
        let first_header = &zip[0..30];
        assert_eq!(
            u16::from_le_bytes([first_header[6], first_header[7]]),
            0x0800
        );
        assert_eq!(
            u16::from_le_bytes([first_header[8], first_header[9]]),
            0
        );
        assert_eq!(
            u16::from_le_bytes([first_header[10], first_header[11]]),
            0
        );
        assert_eq!(
            u16::from_le_bytes([first_header[12], first_header[13]]),
            0x0021
        );
        let first_crc = u32::from_le_bytes(first_header[14..18].try_into().unwrap());
        assert_eq!(first_crc, crc32fast::hash(b"one"));
        let first_name_len = u16::from_le_bytes([first_header[26], first_header[27]]) as usize;
        assert_eq!(&zip[30..30 + first_name_len], b"Show.en.srt");
        assert_eq!(&zip[30 + first_name_len..30 + first_name_len + 3], b"one");
        let eocd = &zip[zip.len() - 22..];
        assert_eq!(&eocd[..4], &[0x50, 0x4b, 0x05, 0x06]);
        assert_eq!(u16::from_le_bytes([eocd[8], eocd[9]]), 5);
        assert_eq!(u16::from_le_bytes([eocd[10], eocd[11]]), 5);
        let central_offset = u32::from_le_bytes(eocd[16..20].try_into().unwrap()) as usize;
        let central_size = u32::from_le_bytes(eocd[12..16].try_into().unwrap()) as usize;
        assert_eq!(central_offset + central_size, zip.len() - 22);
        assert_eq!(
            &zip[central_offset..central_offset + 4],
            &[0x50, 0x4b, 0x01, 0x02]
        );
        let central_name_len =
            u16::from_le_bytes([zip[central_offset + 28], zip[central_offset + 29]]) as usize;
        assert_eq!(
            &zip[central_offset + 46..central_offset + 46 + central_name_len],
            b"Show.en.srt"
        );
        assert_eq!(
            &zip[central_offset + 42..central_offset + 46],
            &[0u8; 4]
        );
        let empty = SubtitleExtraction {
            is_matroska: false,
            files: Vec::new(),
            warning: None,
        };
        assert_eq!(
            build_subtitle_archive(empty, Vec::new())
                .err()
                .expect("error"),
            "No subtitles were found."
        );
        let empty_warn = SubtitleExtraction {
            is_matroska: true,
            files: Vec::new(),
            warning: Some("custom".to_string()),
        };
        assert_eq!(
            build_subtitle_archive(empty_warn, Vec::new())
                .err()
                .expect("error"),
            "custom"
        );
    }

    #[test]
    fn normalizes_names_and_languages() {
        assert_eq!(base_stem("C:\\dir\\My:Movie?.2026.mkv"), "My_Movie_.2026");
        assert_eq!(base_stem("dir/sub/Show.MKV"), "Show");
        assert_eq!(base_stem("NoExt"), "NoExt");
        assert_eq!(base_stem("C:\\dir\\   .mkv"), "subtitle");
        assert_eq!(
            sanitize_component(" a<b>c:d\"e|f?g*h/i\\j "),
            "a_b_c_d_e_f_g_h_i_j"
        );
        assert_eq!(
            sanitize_external_name("C:\\srt\\My Subs.srt", 4),
            "My Subs.srt"
        );
        assert_eq!(sanitize_external_name("   ", 4), "subtitle-4");
        let mut used = HashSet::new();
        assert_eq!(unique_name("Show.en.srt", &mut used), "Show.en.srt");
        assert_eq!(unique_name("show.en.SRT", &mut used), "show.en-2.SRT");
        assert_eq!(unique_name("SHOW.EN.SRT", &mut used), "SHOW.EN-3.SRT");
        assert_eq!(unique_name("Show.en.srt", &mut used), "Show.en-4.srt");
        let mut no_ext = HashSet::new();
        assert_eq!(unique_name("Subtitle", &mut no_ext), "Subtitle");
        assert_eq!(unique_name("subtitle", &mut no_ext), "subtitle-2");
        assert_eq!(short_language("ENG", 1), "en");
        assert_eq!(short_language(" rus ", 2), "ru");
        assert_eq!(short_language("fre", 3), "fr");
        assert_eq!(short_language("ger", 4), "de");
        assert_eq!(short_language("klingon", 5), "track5");
        assert_eq!(short_language("", 6), "track6");
    }

    #[test]
    fn chooses_merge_gap_within_target_and_cap() {
        let throughput = 5.0 * 1024.0 * 1024.0;
        assert_eq!(
            choose_merge_gap(&[0, 1000, 2000], 10_000_000, 0.3, throughput, 120.0),
            0
        );
        assert_eq!(
            choose_merge_gap(&[0, 1000, 2000], 10_000_000, 0.3, throughput, 0.1),
            1000
        );
        assert_eq!(
            choose_merge_gap(&[0, 10000], 1000, 0.3, throughput, 0.01),
            0
        );
        assert_eq!(
            choose_merge_gap(
                &[0, 2 * 1024 * 1024],
                100_000_000,
                0.3,
                throughput,
                0.01
            ),
            0
        );
        assert_eq!(
            choose_merge_gap(&[], 10_000_000, f64::NAN, f64::NAN, 120.0),
            0
        );
        assert_eq!(
            choose_merge_gap(&[5], 10_000_000, -1.0, -5.0, 120.0),
            0
        );
    }

    #[test]
    fn fetched_blocks_returns_offsets_and_bounds() {
        let mut bytes = HashMap::new();
        bytes.insert(100u64, vec![1u8; 100]);
        bytes.insert(1000u64, vec![2u8; 50]);
        let fetched = FetchedBlocks {
            ranges: vec![(100, 199), (1000, 1049)],
            bytes,
        };
        let get = |address| {
            fetched
                .get(address)
                .map(|(data, offset)| (data[offset], data.len()))
        };
        assert_eq!(get(100), Some((1, 100)));
        assert_eq!(get(199), Some((1, 100)));
        assert_eq!(get(99), None);
        assert_eq!(get(200), None);
        assert_eq!(get(1000), Some((2, 50)));
        assert_eq!(get(1049), Some((2, 50)));
        assert_eq!(get(1050), None);
        let empty = FetchedBlocks {
            ranges: vec![(10, 20)],
            bytes: HashMap::new(),
        };
        assert!(empty.get(10).is_none());
    }
}
