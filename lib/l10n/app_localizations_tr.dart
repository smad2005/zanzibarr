// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Zanzibarr';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get appSectionTitle => 'Uygulama';

  @override
  String get appSectionSubtitle =>
      'Dil ve görünüm tercihi bu cihazda saklanır.';

  @override
  String get languageLabel => 'Dil';

  @override
  String get themeLabel => 'Görünüm';

  @override
  String get themeDark => 'Koyu';

  @override
  String get themeLight => 'Açık';

  @override
  String get advancedSettings => 'Gelişmiş ayarlar';

  @override
  String get openExternalPlayer => 'Harici oynatıcıda aç';

  @override
  String get externalPlayerOpened =>
      'Harici oynatıcıda açıldı. Yerel oynatma duraklatıldı.';

  @override
  String externalPlayerOpenFailed(String error) {
    return 'Harici oynatıcı açılamadı: $error';
  }

  @override
  String get play => 'Oynat';

  @override
  String get pause => 'Duraklat';

  @override
  String get selectNzbAndPlay => 'NZB seç ve oynat';

  @override
  String get selectNzbHint => 'Dosya sisteminden bir .nzb aç';

  @override
  String get searchIndexerCard => 'Indexer\'da ara';

  @override
  String get searchIndexerCardHint => 'Newznab indexer\'ında sürüm bul';

  @override
  String get searchTitle => 'Ara';

  @override
  String get searchHint => 'Sürüm adı…';

  @override
  String get searchTooltip => 'Ara';

  @override
  String get searchClearTooltip => 'Temizle';

  @override
  String get searchNoResults => 'Sonuç bulunamadı';

  @override
  String get searchEmptyHint =>
      'Indexer\'ınızda aramak için bir sürüm adı yazın.';

  @override
  String searchResultsTotal(int count) {
    return '$count sonuç';
  }

  @override
  String searchDownloadFailed(String error) {
    return 'NZB indirilemedi: $error';
  }

  @override
  String get indexerMissingHint =>
      'Önce ayarlardan indexer URL\'sini ve API anahtarını girin.';

  @override
  String get goToIndexerSettings => 'Ayarlara git';

  @override
  String get engineStarting => 'Yerel oynatma motoru hazırlanıyor…';

  @override
  String get engineStartFailed => 'Yerel oynatma motoru başlatılamadı';

  @override
  String get engineStartFailedHint =>
      'Motor dosyalarını ve uygulama kurulumunu kontrol edip yeniden deneyin.';

  @override
  String get retry => 'Yeniden dene';

  @override
  String errorOpenNzb(String error) {
    return 'NZB dosyası açılamadı: $error';
  }

  @override
  String get providerSettingsTooltip => 'Sağlayıcı ayarları';

  @override
  String get backTooltip => 'Geri';

  @override
  String get providerTitle => 'Sağlayıcı';

  @override
  String get nntpSectionTitle => 'NNTP bağlantısı';

  @override
  String get nntpSectionSubtitle =>
      'Bilgiler yalnızca bu cihazın güvenli anahtar zincirinde saklanır.';

  @override
  String get serverAddressLabel => 'Sunucu adresi';

  @override
  String get portLabel => 'Port';

  @override
  String get connectionLimitLabel => 'Bağlantı limiti';

  @override
  String get connectionLimitHint => 'Plan limiti';

  @override
  String get usernameLabel => 'Kullanıcı adı';

  @override
  String get passwordLabel => 'Parola';

  @override
  String get passwordShowTooltip => 'Parolayı göster';

  @override
  String get passwordHideTooltip => 'Parolayı gizle';

  @override
  String get saveSecurelyLabel => 'Güvenle kaydet';

  @override
  String get savingLabel => 'Kaydediliyor…';

  @override
  String get settingsSaved => 'Ayarlar güvenli depoya kaydedildi.';

  @override
  String settingsSaveFailed(String error) {
    return 'Kaydedilemedi: $error';
  }

  @override
  String get secureStorageUnavailable => 'Güvenli depoya erişilemedi';

  @override
  String get connectionLimitWarning =>
      'Bağlantı limitini sağlayıcınızın planından yüksek seçmek, “çok fazla bağlantı” hatasına yol açabilir.';

  @override
  String get indexerSectionTitle => 'Indexer (Newznab)';

  @override
  String get indexerSectionSubtitle =>
      'Newznab uyumlu indexer\'da arama yapın; API anahtarı bu cihazın güvenli anahtar zincirinde saklanır. Indexer\'ı kapatmak için URL\'yi boş bırakın.';

  @override
  String get indexerUrlLabel => 'Indexer URL\'si';

  @override
  String get indexerUrlInvalid =>
      'http:// veya https:// ile başlayan geçerli bir URL girin';

  @override
  String get indexerApiKeyLabel => 'API anahtarı';

  @override
  String get indexerSaveLabel => 'Indexer\'ı kaydet';

  @override
  String get indexerTestButton => 'Bağlantıyı sına';

  @override
  String indexerTestSuccess(String name) {
    return 'Bağlandı: $name';
  }

  @override
  String indexerTestFailed(String error) {
    return 'Bağlantı kurulamadı: $error';
  }

  @override
  String validationRequired(String field) {
    return '$field gerekli';
  }

  @override
  String validationIntegerRange(String field, int min, int max) {
    return '$field $min–$max arasında olmalı';
  }

  @override
  String get validationHostNoProtocol =>
      'Yalnız sunucu adını girin; protokol ve port eklemeyin';

  @override
  String get validationHostInvalid => 'Geçerli bir sunucu adı girin';

  @override
  String get closePlayer => 'Oynatıcıyı kapat';

  @override
  String get fullscreen => 'Tam ekran';

  @override
  String get subtitleControlsTooltip => 'Ekran üstü altyazı kontrolleri';

  @override
  String get miniPlayer => 'Mini oynatıcı';

  @override
  String get exitMiniPlayer => 'Mini oynatıcıdan çık';

  @override
  String get previousFrame => 'Önceki kare';

  @override
  String get nextFrame => 'Sonraki kare';

  @override
  String get playbackSpeedTooltip => 'Oynatma hızı';

  @override
  String get audioTrack => 'Ses izi';

  @override
  String get subtitleTrack => 'Altyazı izi';

  @override
  String get muteTooltip => 'Sesi kapat';

  @override
  String get unmuteTooltip => 'Sesi aç';

  @override
  String get loadFromFile => 'Dosyadan yükle…';

  @override
  String get subtitleDownloadAll => 'Tüm altyazıları indir (.zip)';

  @override
  String get subtitleDownloading => 'Altyazılar indiriliyor…';

  @override
  String subtitleDownloadAllSaved(String path) {
    return 'Altyazılar $path konumuna kaydedildi';
  }

  @override
  String subtitleDownloadAllPartial(String path, String warning) {
    return 'Altyazılar $path konumuna uyarılarla kaydedildi: $warning';
  }

  @override
  String subtitleDownloadAllFailed(String error) {
    return 'Altyazılar indirilemedi: $error';
  }

  @override
  String get auto => 'Otomatik';

  @override
  String get off => 'Kapalı';

  @override
  String get subtitleDecreaseTooltip => 'Altyazıyı küçült';

  @override
  String get continueWatching => 'İzlemeye devam et';

  @override
  String get videoFitCover => 'Ekranı doldur';

  @override
  String get videoFitContain => 'Ekrana sığdır';

  @override
  String get updateAvailable => 'Güncelleme mevcut';

  @override
  String get updateNow => 'Şimdi güncelle';

  @override
  String get updateLater => 'Daha sonra';

  @override
  String get updateSkip => 'Bu sürümü atla';

  @override
  String get updateDownloading => 'Güncelleme indiriliyor…';

  @override
  String get updateOpenPage => 'İndirme sayfasını aç';

  @override
  String updateFailed(String error) {
    return 'Güncelleme başarısız: $error';
  }

  @override
  String get historyRemoveTooltip => 'Geçmişten kaldır';

  @override
  String historyRemaining(String time) {
    return '$time kaldı';
  }

  @override
  String get subtitleColor => 'Altyazı rengi';

  @override
  String get subtitleIncreaseTooltip => 'Altyazıyı büyüt';

  @override
  String get subtitleMoveUpTooltip => 'Altyazıyı yukarı taşı';

  @override
  String get subtitleMoveDownTooltip => 'Altyazıyı aşağı taşı';

  @override
  String get subtitleEarlierTooltip => 'Altyazıyı 0,1 saniye erkene al';

  @override
  String get subtitleLaterTooltip => 'Altyazıyı 0,1 saniye geciktir';

  @override
  String get closeSubtitleControlsTooltip => 'Altyazı kontrollerini kapat';

  @override
  String get smartCanvasAreaLabel => 'Smart Canvas kırpma alanı';

  @override
  String get smartCanvasSemanticsHint =>
      'Çift tıklayarak uygula. Escape ile iptal et.';

  @override
  String get smartCanvasHintText => 'Çift tık: uygula · Esc: iptal';

  @override
  String get cropHandleTopLeft => 'Sol üst kırpma tutamacı';

  @override
  String get cropHandleTopRight => 'Sağ üst kırpma tutamacı';

  @override
  String get cropHandleBottomLeft => 'Sol alt kırpma tutamacı';

  @override
  String get cropHandleBottomRight => 'Sağ alt kırpma tutamacı';

  @override
  String get statusPreparing => 'Hazırlanıyor…';

  @override
  String get engineBadgePreparing => 'Native libmpv hazırlanıyor…';

  @override
  String get errorProviderSettingsMissing =>
      'Sağlayıcı ayarları eksik. Önce ayar ekranından bilgileri girin.';

  @override
  String get statusConnecting =>
      'Bağlanılıyor ve ilk segment çekiliyor (yerleşim öğreniliyor)…';

  @override
  String statusReadingVideoStructure(String filename) {
    return 'Video yapısı okunuyor: $filename';
  }

  @override
  String get statusPreparingCompressed =>
      'Sıkıştırılmış arşiv — sırayla çözülüyor, ilk açılış uzun sürebilir…';

  @override
  String get repairButton => 'PAR2 ile onar';

  @override
  String get repairCancelButton => 'Onarımı iptal et';

  @override
  String get repairPhaseLoading => 'PAR2 dizini yükleniyor…';

  @override
  String get repairPhaseVerifying =>
      'Dilimler doğrulanıyor (set üzerinde tam tur)…';

  @override
  String get repairPhaseSolving => 'Kurtarma matrisi çözülüyor…';

  @override
  String get repairPhaseRepairing => 'Hasarlı dilimler yeniden kuruluyor…';

  @override
  String get repairPhaseWriting => 'Onarım katmanı yazılıyor…';

  @override
  String get repairPhaseDone => 'Onarım tamamlandı';

  @override
  String repairSuccess(int count) {
    return 'Onarım tamam: $count dilim yeniden kuruldu. Yeniden açılıyor…';
  }

  @override
  String get repairClean => 'Doğrulama tamam — bu yayında hasar bulunamadı.';

  @override
  String repairFailed(String error) {
    return 'Onarım başarısız: $error';
  }

  @override
  String statusBuffering(String filename) {
    return 'Arabelleğe alınıyor: $filename';
  }

  @override
  String statusPlaying(String filename) {
    return 'Oynatılıyor: $filename';
  }

  @override
  String statusWaitingTracks(String filename) {
    return 'Video izleri bekleniyor: $filename';
  }

  @override
  String bufferingPercent(String percent) {
    return ' %$percent';
  }

  @override
  String statusStartingVideo(String progress, String filename) {
    return 'Video başlatılıyor$progress: $filename';
  }

  @override
  String errorStreamStartTimeout(int seconds) {
    return 'Usenet akışı $seconds saniye içinde başlatılamadı. Sağlayıcı bağlantısı, ilk segment veya NZB içeriği yanıt vermiyor olabilir.';
  }

  @override
  String errorVideoDetectTimeout(int seconds) {
    return 'Video $seconds saniye içinde tanınamadı. NZB doğrudan video yerine çok parçalı arşiv/PAR2 içeriyor, bir segment eksik veya akış okunamıyor olabilir.';
  }

  @override
  String get engineBadgeDiskCacheOff => 'disk cache kapalı';

  @override
  String get engineBadgeSdrSafePath => 'SDR güvenli yol';

  @override
  String errorControlFailed(String error) {
    return 'Kontrol uygulanamadı: $error';
  }

  @override
  String errorZoomFailed(String error) {
    return 'Zoom uygulanamadı: $error';
  }

  @override
  String get errorPipUnavailable =>
      'Picture-in-Picture bu platformda kullanılamıyor.';

  @override
  String get fileTypeSubtitles => 'Altyazılar';

  @override
  String get fileTypeAudioFiles => 'Ses dosyaları';

  @override
  String seekBackSeconds(int seconds) {
    return '$seconds saniye geri';
  }

  @override
  String seekForwardSeconds(int seconds) {
    return '$seconds saniye ileri';
  }

  @override
  String get cancelCanvasEditing => 'Canvas düzenlemeyi iptal et';

  @override
  String get resetCanvas => 'Canvas ayarını sıfırla';

  @override
  String get subtitleControls => 'Altyazı kontrolleri';

  @override
  String get loopSetA => 'A noktasını seç';

  @override
  String get loopSetB => 'B noktasını seç';

  @override
  String get loopClear => 'A–B döngüsünü temizle';

  @override
  String get tuningMenuItem => 'Görüntü ve ses ayarları…';

  @override
  String get tuningDialogTitle => 'Görüntü ve ses';

  @override
  String get closeTooltip => 'Kapat';

  @override
  String get videoPresetLabel => 'Video teması';

  @override
  String get presetNatural => 'Doğal';

  @override
  String get presetCinema => 'Sinema';

  @override
  String get presetVivid => 'Canlı';

  @override
  String get gpuScalingLabel => 'GPU ölçekleme';

  @override
  String get gpuScalingBilinear => 'bilinear';

  @override
  String get gpuScalingSpline36 => 'spline36';

  @override
  String get gpuScalingLanczos => 'lanczos';

  @override
  String get gpuScalingAnime => 'anime';

  @override
  String get gpuScalingAnime4k => 'anime4k';

  @override
  String get presetLowPower => 'Düşük güç';

  @override
  String get presetBalanced => 'Dengeli';

  @override
  String get presetQuality => 'Kalite';

  @override
  String get audioPresetLabel => 'Ses teması';

  @override
  String get presetDialogue => 'Diyalog';

  @override
  String get presetNight => 'Gece';

  @override
  String get seekStepLabel => 'Seek adımı';

  @override
  String get showChapters => 'Bölümleri göster';

  @override
  String get gpuAdapterLabel => 'Özel grafik bağdaştırıcısı';

  @override
  String get gpuAdapterDeviceLabel => 'Grafik bağdaştırıcısı';

  @override
  String get gpuAdapterPreferenceFailed =>
      'Bu uygulama için Windows grafik tercihi kaydedilemedi.';

  @override
  String get periodicInfoLabel => 'Periyodik bilgi';

  @override
  String get secondsUnitShort => 'sn';

  @override
  String get audioSyncLabel => 'Ses senkronu';

  @override
  String get audioEarlierTooltip => 'Sesi 0,1 sn erkene al';

  @override
  String get audioLaterTooltip => 'Sesi 0,1 sn geciktir';

  @override
  String get decodingLabel => 'Kod çözme';

  @override
  String get decodingHardware => 'Donanım';

  @override
  String get decodingSoftware => 'Yazılım';

  @override
  String get compatibilityPlaybackLabel => 'Uyumluluk oynatması';

  @override
  String get compatibilityPlaybackHint =>
      'Siyah veya bozuk görüntü için yazılım çözme ve SDR kullanır; HDR/Dolby Vision çıkışı ile video/DV filtrelerini kapatır. İşlemci kullanımı artabilir ve Dolby Vision renkleri hatalı olabilir.';

  @override
  String get dynamicRangeLabel => 'Dinamik aralık';

  @override
  String get hdrInfoText =>
      'İçeriğin taşıdığı formatlar seçilebilir, diğerleri pasiftir. SDR seçiliyken HDR içerik bt.709\'a ton eşlenir (BT.2390 + peak detect). HDR10+ dinamik üstverisi libmpv tarafından algılanamadığı için pasiftir; Dolby Vision, HDR10 taban katmanı bulunan profillerde desteklenir.';

  @override
  String get doneLabel => 'Bitti';

  @override
  String get videoPreparing => 'Video hazırlanıyor…';

  @override
  String get dvReshapeApplying => 'Dolby Vision renk düzeltmesi uygulanıyor…';

  @override
  String get dvReshapeActiveHw =>
      'Dolby Vision renk düzeltmesi etkin (donanım çözme)';

  @override
  String get dvReshapeActiveSw =>
      'Dolby Vision renk düzeltmesi etkin (yazılım çözme)';

  @override
  String get dvReshapeFailed =>
      'Dolby Vision renk düzeltmesi bu cihazda başlatılamadı. Ayrıntılar için dokunun.';

  @override
  String get dvReshapeFailedShort =>
      'Dolby Vision renk düzeltmesi başlatılamadı — ayrıntılar gelişmiş ayarlarda.';

  @override
  String get dvReshapeDiagnosticsTitle => 'DV düzeltme tanılaması';

  @override
  String get dvReshapeDiagnosticsEmpty =>
      'Filtre için motor günlüğü satırı yakalanamadı.';

  @override
  String get errFormatNotRecognized =>
      'Medya biçimi tanınamadı. NZB doğrudan bir video yerine arşiv veya PAR2 kurtarma verisi içeriyor olabilir.';

  @override
  String get errLocalStreamUnreadable =>
      'Yerel video akışı okunamadı. Bir Usenet segmenti eksik olabilir veya bağlantı kesilmiş olabilir.';

  @override
  String get errDecoderFailed => 'Video veya ses çözücüsü akışı açamadı.';

  @override
  String get errPlayerGeneric => 'Oynatıcı akışı açamadı.';

  @override
  String get errNoMpvDetail => 'libmpv ayrıntı vermedi.';

  @override
  String get errNoEngineDetail => 'Akış motoru ayrıntı vermedi.';

  @override
  String technicalDetail(String detail) {
    return 'Teknik ayrıntı: $detail';
  }

  @override
  String get errProviderConnectionLimit =>
      'Usenet sağlayıcısının eşzamanlı bağlantı sınırına ulaşıldı. Diğer aktif oturumları kapatın veya kısa süre bekleyip yeniden deneyin. Sorun sürerse uygulamadaki bağlantı sayısını plan limitinize göre düşürün.';

  @override
  String get errAuthFailed =>
      'Usenet kimlik doğrulaması başarısız. Sağlayıcı ayarlarındaki kullanıcı adı ve parolayı kontrol edin.';

  @override
  String get errRarEncrypted =>
      'RAR arşivi şifreli. Parola korumalı RAR yayınları desteklenmiyor; şifresiz hazırlanmış bir STORE yayını seçin.';

  @override
  String get err7zPassword =>
      '7z arşivinin parolası eksik veya geçersiz. Parola bilgisini metadata içinde taşıyan doğru NZB dosyasını seçin.';

  @override
  String get errArchiveCompressed =>
      'Bu arşiv sıkıştırılmış. Anlık oynatma için sıkıştırmasız COPY/STORE (7z/RAR) biçiminde hazırlanmış bir yayın gerekir.';

  @override
  String get errArchiveSolid =>
      'Bu arşiv solid yapıda. Rastgele ileri-geri sarma için non-solid STORE biçiminde hazırlanmış bir yayın gerekir.';

  @override
  String get errRar4 =>
      'Bu RAR arşivi eski (RAR4 veya öncesi) biçimde. Yalnız RAR5 STORE yayınları oynatılabilir.';

  @override
  String get errSplitArchiveBroken =>
      'Çok parçalı arşiv (7z/RAR) eksik veya bozuk. Tüm ciltleri ve segmentleri içeren eksiksiz bir NZB dosyası seçin.';

  @override
  String get errMissingSegments =>
      'NZB eksik veya bozuk: gerekli Usenet segmentlerinin tamamı bulunamıyor. Bu yayın için eksiksiz başka bir NZB dosyası seçin.';

  @override
  String get errConnectionFailed =>
      'Usenet sağlayıcısına bağlanılamadı. İnternet bağlantısını, sunucu adresini, portu ve sağlayıcının erişilebilirliğini kontrol edin.';

  @override
  String get errNzbUnreadable =>
      'NZB dosyası okunamadı veya yapısı bozuk. Geçerli ve eksiksiz bir NZB dosyası seçin.';

  @override
  String get errArchiveNotPlayable =>
      'NZB içindeki arşiv (7z/RAR) oynatmaya uygun değil veya arşiv yapısı bozuk. Eksiksiz bir STORE yayını seçin.';

  @override
  String get errNoPlayableMedia =>
      'NZB içinde desteklenen bir video akışı bulunamadı. Doğrudan medya veya desteklenen STORE arşivi içeren bir yayın seçin.';

  @override
  String get errStreamStartupGeneric =>
      'Akış başlatılamadı. NZB içeriğini ve sağlayıcı bağlantısını kontrol edin.';

  @override
  String get castTooltip => 'TV\'ye yansıt';

  @override
  String get castDialogTitle => 'Cihaza yansıt';

  @override
  String get castSearching => 'Cihazlar aranıyor…';

  @override
  String get castNoDevices => 'Ağınızda yansıtma cihazı bulunamadı.';

  @override
  String get castUnavailable => 'Bu yayın için yansıtma kullanılamıyor';

  @override
  String get castConnecting => 'Bağlanıyor…';

  @override
  String castPlayingOn(String device) {
    return '$device cihazında oynatılıyor';
  }

  @override
  String get castDisconnect => 'Bağlantıyı kes';

  @override
  String castFailed(String error) {
    return 'Yansıtma başarısız: $error';
  }

  @override
  String get episodeSwitch => 'Bölüm değiştir';

  @override
  String get subtitleFont => 'Altyazı yazı tipi';

  @override
  String get entryPickerTitle => 'Ne oynatılsın?';

  @override
  String get entryPickerSubtitle =>
      'Bu NZB birden çok video içeriyor — oynatmak için birini seç.';

  @override
  String get entryKindDirect => 'Video';

  @override
  String get entryKindArchive => 'Arşiv';

  @override
  String get entryDeliveryStream =>
      'Sıkıştırmasız arşiv — doğrudan akış, ileri/geri sarma anında.';

  @override
  String get entryDeliveryDecode =>
      'Sıkıştırılmış arşiv — oynatılırken açılır; sonraki bölümlerin başlaması ve geri sarma daha yavaş.';

  @override
  String get entryDeliveryDownload =>
      'Sıkıştırılmış RAR — önce arşivin tamamı indirilir, ardından bölüm açılır. Başlaması zaman alır.';

  @override
  String get entryDeliveryMixed =>
      'Bazı dosyalar doğrudan akar, diğerlerinin önce açılması veya indirilmesi gerekir.';

  @override
  String entryParts(int count) {
    return '$count parça';
  }

  @override
  String get rssCard => 'RSS beslemeleri';

  @override
  String get rssCardHint => 'Beslemeler ve kayıtlı arama etiketleri';

  @override
  String get rssTitle => 'RSS';

  @override
  String get rssFeeds => 'Beslemeler';

  @override
  String get rssTags => 'Arama etiketleri';

  @override
  String get rssAddFeed => 'Besleme ekle';

  @override
  String get rssEditFeed => 'Beslemeyi düzenle';

  @override
  String get rssAddTag => 'Etiket ekle';

  @override
  String get rssEditTag => 'Etiketi düzenle';

  @override
  String get rssFeedName => 'Ad';

  @override
  String get rssFeedUrl => 'Besleme adresi';

  @override
  String get rssTagName => 'Etiket adı';

  @override
  String get rssTagPattern => 'Arama metni';

  @override
  String get rssTagModeContains => 'İçerir';

  @override
  String get rssTagModeRegex => 'Regex';

  @override
  String get rssTagAllFeeds => 'Tüm beslemeler';

  @override
  String get rssInvalidRegex => 'Geçersiz düzenli ifade';

  @override
  String get rssRefresh => 'Yenile';

  @override
  String get rssPlay => 'Oynat';

  @override
  String get rssEdit => 'Düzenle';

  @override
  String get rssDelete => 'Sil';

  @override
  String get rssSave => 'Kaydet';

  @override
  String get rssCancel => 'Vazgeç';

  @override
  String get rssNoFeeds => 'Başlamak için bir RSS beslemesi ekleyin';

  @override
  String get rssSelectSource => 'Bir besleme ya da etiket seçin';

  @override
  String get rssNoItems => 'Öğe yok';

  @override
  String get rssFilter => 'Başlığa göre süz';

  @override
  String get rssFilterClose => 'Süzgeci kapat';

  @override
  String get rssFilterHint => 'Başlığa göre süz…';

  @override
  String get rssDownloadNzb => 'NZB indir';

  @override
  String rssSaved(String path) {
    return 'Kaydedildi: $path';
  }

  @override
  String get rssTitleCopied => 'Başlık kopyalandı';

  @override
  String get rssFavorites => 'Favoriler';

  @override
  String get rssAddFavorite => 'Favorilere ekle';

  @override
  String get rssRemoveFavorite => 'Favorilerden çıkar';

  @override
  String get settingsRssTransferTitle => 'RSS içe / dışa aktar';

  @override
  String get settingsRssTransferHint =>
      'Beslemeleri, arama etiketlerini ve favorileri JSON olarak yedekleyin veya bir dosyadan geri yükleyin.';

  @override
  String get settingsRssExport => 'JSON olarak dışa aktar';

  @override
  String get settingsRssImport => 'JSON\'dan içe aktar';

  @override
  String settingsRssExportDone(String path) {
    return '$path konumuna aktarıldı';
  }

  @override
  String get settingsRssImportDone => 'RSS verileri içe aktarıldı';

  @override
  String settingsRssExportFailed(String error) {
    return 'RSS verileri dışa aktarılamadı: $error';
  }

  @override
  String settingsRssImportFailed(String error) {
    return 'RSS verileri içe aktarılamadı: $error';
  }

  @override
  String get settingsRssImportInvalid => 'Dosya geçerli bir RSS yedeği değil';

  @override
  String get settingsRssImportDialogTitle => 'RSS verilerini içe aktar';

  @override
  String get settingsRssImportDialogBody =>
      'Geri yüklenecekleri seçin. Seçilenler mevcut verilerin yerini alır.';

  @override
  String settingsRssImportFeeds(int count) {
    return 'Beslemeler ($count)';
  }

  @override
  String settingsRssImportTags(int count) {
    return 'Etiketler ($count)';
  }

  @override
  String settingsRssImportFavorites(int count) {
    return 'Favoriler ($count)';
  }

  @override
  String get settingsRssImportConfirm => 'İçe aktar';

  @override
  String get upNextTitle => 'Sıradaki bölüm';

  @override
  String upNextStarting(Object seconds) {
    return '$seconds sn içinde başlıyor';
  }

  @override
  String get upNextPlayNow => 'Şimdi oynat';

  @override
  String get upNextFinish => 'Bölümü bitir';

  @override
  String get upNextClearQueue => 'Kuyruğu temizle';

  @override
  String get entryWatchedTooltip => 'İzlendi';

  @override
  String get searchHealthGood => 'İyi';

  @override
  String get searchHealthRepairable => 'Onarılabilir';

  @override
  String get searchHealthRisky => 'Riskli';

  @override
  String get searchHealthMissing => 'Eksik';

  @override
  String searchHealthSampled(int missing, int sampled) {
    return '$sampled örneklem article\'dan $missing tanesi eksik';
  }

  @override
  String searchHealthPar2Blocks(int count) {
    return '$count PAR2 onarım bloğu mevcut';
  }

  @override
  String get searchHealthNoPar2 => 'Bu yayında PAR2 onarım verisi yok';

  @override
  String get searchHealthMissingVolumes =>
      'NZB listesinde bazı arşiv ciltleri eksik';

  @override
  String get searchHealthCheckTooltip => 'NZB sağlığını kontrol et';

  @override
  String get subtitleSearchTooltip => 'Altyazıları çevrimiçi ara';

  @override
  String get subtitleSearchTitle => 'OpenSubtitles';

  @override
  String get subtitleSearching => 'Aranıyor…';

  @override
  String get subtitleSearchNoResults => 'Bu yayın için altyazı bulunamadı.';

  @override
  String get subtitleSearchPickLanguage => 'En az bir dil seçin.';

  @override
  String get subtitleSearchFailed => 'Altyazı araması başarısız.';

  @override
  String get subtitleSearchMatch => 'Dosya eşleşmesi';

  @override
  String subtitleSearchDownloads(int count) {
    return '$count indirme';
  }

  @override
  String get subtitleSearchMissingSettings =>
      'Altyazı aramak için Ayarlar\'dan OpenSubtitles API anahtarını ekleyin.';

  @override
  String get subtitleSearchClose => 'Kapat';

  @override
  String get settingsOsSectionTitle => 'OpenSubtitles';

  @override
  String get settingsOsSectionSubtitle =>
      'İsteğe bağlı — oynatıcıya çevrimiçi altyazı araması (OpenSubtitles) ekler. opensubtitles.com\'da ücretsiz hesap açıp Profil → API consumers bölümünden bir API anahtarı oluşturun. Hesabınızla giriş yapmak günlük indirme kotanızı yükseltir.';

  @override
  String get settingsOsUrlLabel => 'API kök adresi';

  @override
  String get settingsOsApiKeyLabel => 'OpenSubtitles API anahtarı';

  @override
  String get settingsOsUsernameLabel => 'Kullanıcı adı (isteğe bağlı)';

  @override
  String get settingsOsPasswordLabel => 'Parola (isteğe bağlı)';

  @override
  String get settingsOsSaveLabel => 'Altyazı ayarlarını kaydet';

  @override
  String get saveSearchTooltip => 'Aramayı kaydet';

  @override
  String get removeSavedSearchTooltip => 'Kayıtlı aramayı kaldır';

  @override
  String get searchClearRecentTooltip => 'Son aramaları temizle';

  @override
  String get searchRecentTitle => 'Son aramalar';

  @override
  String get searchSavedTitle => 'Kayıtlı aramalar';

  @override
  String get settingsAccountLabel => 'Hesap';

  @override
  String get settingsAccountNameLabel => 'Hesap adı';

  @override
  String get settingsAccountNew => '＋ Yeni hesap…';

  @override
  String get settingsAccountSaveHint =>
      'Kaydettiğiniz hesap, akışta kullanılacak hesap olur.';

  @override
  String get settingsAccountDeleteTooltip => 'Hesabı sil';

  @override
  String get settingsAccountDeleteTitle => 'Hesap silinsin mi?';

  @override
  String get settingsAccountDeleteBody =>
      'Bu hesap listeden kaldırılacak. Diğer hesaplar etkilenmez.';

  @override
  String get settingsAccountDeleteConfirm => 'Sil';

  @override
  String get settingsAccountDeleteCancel => 'Vazgeç';

  @override
  String get settingsIndexerAccountLabel => 'Indexer';

  @override
  String get settingsIndexerNameLabel => 'Indexer adı';

  @override
  String get settingsIndexerNew => '＋ Yeni indexer…';

  @override
  String get settingsIndexerJoinLabel => 'Aramalara katıl';

  @override
  String get settingsIndexerJoinHint =>
      'Aramalar açık durumdaki tüm indexer\'ları paralel sorgular ve sonuçları birleştirir.';

  @override
  String get settingsIndexerProxyHint =>
      'Prowlarr / NZBHydra2: Newznab-uyumlu API adreslerini ekleyin (ör. http://prowlarr:9696/prowlarr/1/api ya da http://hydra:5075/api) ve uygulama API anahtarını girin.';

  @override
  String get settingsDohTitle => 'DNS-over-HTTPS';

  @override
  String get settingsDohHint =>
      'Alan adlarını sistem DNS yerine HTTPS DNS çözümleyicisiyle çöz. Sağlayıcınız DNS yanıtlarını engelliyorsa veya değiştiriyorsa yardımcı olur.';

  @override
  String get settingsDohEnable => 'DNS-over-HTTPS kullan';

  @override
  String get settingsDohProvider => 'Çözümleyici';

  @override
  String get settingsDohCustomUrl => 'Özel URL';

  @override
  String get settingsDohSave => 'Kaydet';

  @override
  String get settingsDohSaved => 'DNS-over-HTTPS ayarları kaydedildi';

  @override
  String get settingsDohFailed => 'DNS-over-HTTPS ayarları kaydedilemedi';

  @override
  String get settingsDohConnected => 'Bağlı';

  @override
  String get settingsDohUnreachable => 'Erişilemiyor';

  @override
  String get settingsDohNotTested => 'Test edilmedi';

  @override
  String get settingsDohCheck => 'Kontrol et';
}
