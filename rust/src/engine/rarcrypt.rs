//! RAR5 şifreleme primitifleri: özel KDF ve AES-256-CBC yardımcıları.
//!
//! RAR5, paroladan anahtar türetmek için standart PBKDF2'nin değiştirilmiş bir
//! sürümünü kullanır (unrar `crypt5.cpp` ile çapraz doğrulandı): tek bir
//! birikim (`Fn`) üç çıktı üretir — AES anahtarı, hash anahtarı ve parola
//! doğrulama değeri. Doğrulama değeri 8 bayta katlanarak başlıktaki
//! PswCheck alanıyla karşılaştırılır; eşleşme, parolanın doğru olduğunun
//! kesin kanıtıdır.

use aes::{Aes128, Aes256};
use cbc::cipher::{BlockDecryptMut, KeyIvInit};
use hmac::{Hmac, Mac};
use sha2::Sha256;
use zeroize::Zeroizing;

type HmacSha256 = Hmac<Sha256>;
type Aes256CbcDec = cbc::Decryptor<Aes256>;
type Aes128CbcDec = cbc::Decryptor<Aes128>;

/// AES/CBC blok boyutu; şifreli başlıklar ve dosya verisi bu hizadadır.
pub(crate) const AES_BLOCK_SIZE: u64 = 16;
/// RAR5 tuz ve başlatma vektörü uzunlukları.
pub(crate) const SALT_SIZE: usize = 16;
pub(crate) const RAR4_SALT_SIZE: usize = 8;
pub(crate) const INITV_SIZE: usize = 16;
pub(crate) const PSW_CHECK_SIZE: usize = 8;
/// Kabul edilen en büyük KDF tur sayısının log2'si (unrar sınırıyla aynı).
pub(crate) const MAX_KDF_LG2_COUNT: u8 = 24;

/// KDF çıktıları: dosya/başlık anahtarı, hash anahtarı (şimdilik
/// kullanılmıyor) ve parola doğrulama değeri.
pub(crate) struct Kdf5Output {
    pub key: Zeroizing<[u8; 32]>,
    #[allow(dead_code)]
    pub hash_key: Zeroizing<[u8; 32]>,
    pub psw_check_value: Zeroizing<[u8; 32]>,
}

pub(crate) struct Kdf3Output {
    pub key: Zeroizing<[u8; 16]>,
    pub initv: [u8; INITV_SIZE],
}

#[derive(Clone)]
struct Sha1 {
    state: [u32; 5],
    buffer: [u8; 64],
    buffered: usize,
    length: u64,
}

impl Sha1 {
    fn new() -> Self {
        Self {
            state: [0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476, 0xC3D2E1F0],
            buffer: [0u8; 64],
            buffered: 0,
            length: 0,
        }
    }

    fn update(&mut self, mut data: &[u8]) {
        self.length = self.length.wrapping_add(data.len() as u64);
        if self.buffered > 0 {
            let take = (64 - self.buffered).min(data.len());
            self.buffer[self.buffered..self.buffered + take].copy_from_slice(&data[..take]);
            self.buffered += take;
            data = &data[take..];
            if self.buffered == 64 {
                let block = self.buffer;
                self.compress(&block);
                self.buffered = 0;
            }
        }
        while data.len() >= 64 {
            let block: &[u8; 64] = data[..64].try_into().expect("64-byte block");
            self.compress(block);
            data = &data[64..];
        }
        if !data.is_empty() {
            self.buffer[..data.len()].copy_from_slice(data);
            self.buffered = data.len();
        }
    }

    fn compress(&mut self, block: &[u8; 64]) {
        let mut words = [0u32; 80];
        for (index, chunk) in block.as_chunks::<4>().0.iter().enumerate() {
            words[index] = u32::from_be_bytes(*chunk);
        }
        for index in 16..80 {
            words[index] = (words[index - 3]
                ^ words[index - 8]
                ^ words[index - 14]
                ^ words[index - 16])
                .rotate_left(1);
        }
        let [mut a, mut b, mut c, mut d, mut e] = self.state;
        for (index, &word) in words.iter().enumerate() {
            let (f, k) = match index {
                0..=19 => ((b & c) | (!b & d), 0x5A827999u32),
                20..=39 => (b ^ c ^ d, 0x6ED9EBA1u32),
                40..=59 => ((b & c) | (b & d) | (c & d), 0x8F1BBCDCu32),
                _ => (b ^ c ^ d, 0xCA62C1D6u32),
            };
            let temp = a
                .rotate_left(5)
                .wrapping_add(f)
                .wrapping_add(e)
                .wrapping_add(k)
                .wrapping_add(word);
            e = d;
            d = c;
            c = b.rotate_left(30);
            b = a;
            a = temp;
        }
        self.state[0] = self.state[0].wrapping_add(a);
        self.state[1] = self.state[1].wrapping_add(b);
        self.state[2] = self.state[2].wrapping_add(c);
        self.state[3] = self.state[3].wrapping_add(d);
        self.state[4] = self.state[4].wrapping_add(e);
    }

    fn digest_word_low_byte(&self, index: usize) -> u8 {
        self.clone().finalize()[index * 4 + 3]
    }

    fn finalize(mut self) -> [u8; 20] {
        let bit_length = self.length.wrapping_mul(8);
        let pad_len = (119 - self.buffered) % 64;
        let mut padding = Vec::with_capacity(pad_len + 9);
        padding.push(0x80);
        padding.resize(pad_len + 1, 0);
        padding.extend_from_slice(&bit_length.to_be_bytes());
        self.update(&padding);
        let mut out = [0u8; 20];
        for (index, word) in self.state.iter().enumerate() {
            out[index * 4..index * 4 + 4].copy_from_slice(&word.to_be_bytes());
        }
        out
    }
}

pub(crate) fn kdf3(password: &str, salt: Option<&[u8; RAR4_SALT_SIZE]>) -> Kdf3Output {
    let mut raw = Zeroizing::new(Vec::with_capacity(RAR4_SALT_SIZE + 254));
    for unit in password.encode_utf16().take(127) {
        raw.extend_from_slice(&unit.to_le_bytes());
    }
    if let Some(salt) = salt {
        raw.extend_from_slice(salt);
    }

    let mut sha = Sha1::new();
    let mut initv = [0u8; INITV_SIZE];
    for round in 0u32..0x40000 {
        sha.update(raw.as_slice());
        sha.update(&[
            round as u8,
            (round >> 8) as u8,
            (round >> 16) as u8,
        ]);
        if round % 0x4000 == 0 {
            initv[(round / 0x4000) as usize] = sha.digest_word_low_byte(4);
        }
    }
    let digest = Zeroizing::new(sha.finalize());
    let mut key = [0u8; 16];
    for word in 0..4 {
        for byte in 0..4 {
            key[word * 4 + byte] = digest[word * 4 + 3 - byte];
        }
    }
    Kdf3Output {
        key: Zeroizing::new(key),
        initv,
    }
}

/// RAR5'in özel KDF'si (standart PBKDF2 DEĞİL): `Count = 1 << lg2_count`.
///
/// `u = HMAC(pw, salt || 00 00 00 01)` ile başlar; birikim `fn = u` zinciri
/// boyunca sıfırlanmaz. `Count-1` tur sonunda birikim AES anahtarı, devam
/// eden 16 tur hash anahtarı, son 16 tur parola doğrulama değeri olur.
/// `salt`, arşivde okunduğu uzunluğuyla verilir (RAR5'te her zaman 16 bayt).
pub(crate) fn kdf5(password: &[u8], salt: &[u8], lg2_count: u8) -> Option<Kdf5Output> {
    if lg2_count > MAX_KDF_LG2_COUNT {
        return None;
    }
    let count = 1u64 << lg2_count;

    let mut salt_block = Zeroizing::new(salt.to_vec());
    salt_block.extend_from_slice(&[0, 0, 0, 1]); // blok indeksi: her zaman 1

    let mut u = hmac_sha256(password, &salt_block);
    let mut function = u;
    let mut outputs = Vec::with_capacity(3);
    for rounds in [count - 1, 16, 16] {
        for _ in 0..rounds {
            u = hmac_sha256(password, &u);
            for (acc, byte) in function.iter_mut().zip(u.iter()) {
                *acc ^= byte;
            }
        }
        outputs.push(function);
    }

    Some(Kdf5Output {
        key: Zeroizing::new(outputs[0]),
        hash_key: Zeroizing::new(outputs[1]),
        psw_check_value: Zeroizing::new(outputs[2]),
    })
}

/// 32 baytlık doğrulama değerini 8 baytlık PswCheck'e katlar:
/// `check[i % 8] ^= value[i]`.
pub(crate) fn psw_check_fold(value: &[u8; 32]) -> [u8; PSW_CHECK_SIZE] {
    let mut check = [0u8; PSW_CHECK_SIZE];
    for (index, byte) in value.iter().enumerate() {
        check[index % PSW_CHECK_SIZE] ^= byte;
    }
    check
}

fn hmac_sha256(key: &[u8], data: &[u8]) -> [u8; 32] {
    let mut mac = <HmacSha256 as Mac>::new_from_slice(key).expect("HMAC accepts any key");
    mac.update(data);
    mac.finalize().into_bytes().into()
}

/// Yerinde AES-CBC çözümü (16 bayt anahtar AES-128, 32 bayt AES-256);
/// `buffer` 16'nın katı olmalı.
pub(crate) fn decrypt_cbc(key: &[u8], iv: &[u8; INITV_SIZE], buffer: &mut [u8]) -> bool {
    if !buffer.len().is_multiple_of(AES_BLOCK_SIZE as usize) {
        return false;
    }
    match key.len() {
        16 => {
            let Ok(decryptor) = Aes128CbcDec::new_from_slices(key, iv) else {
                return false;
            };
            decryptor
                .decrypt_padded_mut::<cbc::cipher::block_padding::NoPadding>(buffer)
                .is_ok()
        }
        32 => {
            let Ok(decryptor) = Aes256CbcDec::new_from_slices(key, iv) else {
                return false;
            };
            decryptor
                .decrypt_padded_mut::<cbc::cipher::block_padding::NoPadding>(buffer)
                .is_ok()
        }
        _ => false,
    }
}

/// `value`, 16'nın katına yukarı yuvarlanır (şifreli alan uzunlukları).
pub(crate) fn round_up_block(value: u64) -> Option<u64> {
    value
        .checked_add(AES_BLOCK_SIZE - 1)
        .map(|v| v / AES_BLOCK_SIZE * AES_BLOCK_SIZE)
}

#[cfg(test)]
mod tests {
    use super::*;
    use cbc::cipher::BlockEncryptMut;

    type Aes256CbcEnc = cbc::Encryptor<Aes256>;

    fn hex(bytes: &[u8]) -> String {
        bytes.iter().map(|b| format!("{b:02x}")).collect()
    }

    #[test]
    fn kdf_unrar_vektorleri() {
        // unrar crypt5.cpp'nin kendi doğrulama vektörleri; tuz 4 baytlık
        // doğal uzunluğuyla verilir (KDF tuzu okunduğu gibi kullanır).
        let out = kdf5(b"password", b"salt", 0).unwrap();
        assert_eq!(
            hex(&out.key[..]),
            "120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b"
        );
        let out = kdf5(b"password", b"salt", 12).unwrap();
        assert_eq!(
            hex(&out.key[..]),
            "c5e478d59288c841aa530db6845c4c8d962893a001ce4e11a4963873aa98134a"
        );
    }

    #[test]
    fn kdf_ciktilari_birbirinden_ve_paroladan_farklidir() {
        let salt = [7u8; 16];
        let out = kdf5(b"dogru-parola", &salt, 4).unwrap();
        assert_ne!(*out.key, *out.hash_key);
        assert_ne!(*out.key, *out.psw_check_value);
        let other = kdf5(b"yanlis-parola", &salt, 4).unwrap();
        assert_ne!(*out.key, *other.key);
    }

    #[test]
    fn kdf_tur_siniri_asilinca_reddedilir() {
        // MAX_KDF_LG2_COUNT + 1 erken ret döner; sınırın kendisini koşturmak
        // (2^24 HMAC) birim testi dakikalarca sürer, bu yüzden yalnız ret kolu
        // ve sınır değerinin kendisi doğrulanır.
        let salt = [0u8; 16];
        assert!(kdf5(b"x", &salt, MAX_KDF_LG2_COUNT + 1).is_none());
        assert!(kdf5(b"x", &salt, MAX_KDF_LG2_COUNT + 30).is_none());
        assert_eq!(MAX_KDF_LG2_COUNT, 24); // unrar CRYPT5_KDF_LG2_COUNT_MAX
    }

    #[test]
    fn psw_check_katlamasi() {
        let mut value = [0u8; 32];
        for (index, byte) in value.iter_mut().enumerate() {
            *byte = index as u8;
        }
        let check = psw_check_fold(&value);
        // Elle: check[i] = value[i] ^ value[i+8] ^ value[i+16] ^ value[i+24].
        for (i, byte) in check.iter().enumerate() {
            assert_eq!(
                *byte,
                (i as u8) ^ (i as u8 + 8) ^ (i as u8 + 16) ^ (i as u8 + 24)
            );
        }
    }

    #[test]
    fn cbc_cozme_sifrelemenin_tersidir() {
        let key = [0x2au8; 32];
        let iv = [0x0bu8; 16];
        let plain = [0x41u8; 48];
        let mut buf = plain;
        let enc = Aes256CbcEnc::new_from_slices(&key, &iv)
            .unwrap()
            .encrypt_padded_mut::<cbc::cipher::block_padding::NoPadding>(&mut buf, 48)
            .unwrap()
            .to_vec();
        assert_ne!(enc, plain);
        let mut cipher = enc;
        assert!(decrypt_cbc(&key, &iv, &mut cipher));
        assert_eq!(cipher, plain);
        // 16 hizasız tampon reddedilir.
        assert!(!decrypt_cbc(&key, &iv, &mut [0u8; 17]));
    }

    #[test]
    fn sha1_standart_vektorlari() {
        let mut sha = Sha1::new();
        sha.update(b"abc");
        assert_eq!(
            hex(&sha.finalize()),
            "a9993e364706816aba3e25717850c26c9cd0d89d"
        );
        let mut sha = Sha1::new();
        sha.update(&[b'a'; 70]);
        assert_eq!(
            hex(&sha.finalize()),
            "ed6c69d9e8b4373af86303dfaa3528dfbc129902"
        );
    }

    #[test]
    fn kdf3_vektoru() {
        let out = kdf3("TestSifresi-2026", Some(&[1, 2, 3, 4, 5, 6, 7, 8]));
        assert_eq!(hex(&out.key[..]), "58bce3f5f858088b08c16d76621e219c");
        assert_eq!(hex(&out.initv), "c573572fee0226109a3b2403314eedde");
    }

    #[test]
    fn aes128_cbc_cozme_sifrelemenin_tersidir() {
        type Aes128CbcEnc = cbc::Encryptor<Aes128>;
        let key = [0x11u8; 16];
        let iv = [0x22u8; 16];
        let plain = [0x33u8; 32];
        let mut buf = plain;
        let enc = Aes128CbcEnc::new_from_slices(&key, &iv)
            .unwrap()
            .encrypt_padded_mut::<cbc::cipher::block_padding::NoPadding>(&mut buf, 32)
            .unwrap()
            .to_vec();
        let mut cipher = enc;
        assert!(decrypt_cbc(&key, &iv, &mut cipher));
        assert_eq!(cipher, plain);
        assert!(!decrypt_cbc(&[0u8; 24], &iv, &mut [0u8; 16]));
    }

    #[test]
    fn round_up_block_hizalama() {
        assert_eq!(round_up_block(0), Some(0));
        assert_eq!(round_up_block(1), Some(16));
        assert_eq!(round_up_block(16), Some(16));
        assert_eq!(round_up_block(17), Some(32));
        assert_eq!(round_up_block(u64::MAX), None);
    }
}
