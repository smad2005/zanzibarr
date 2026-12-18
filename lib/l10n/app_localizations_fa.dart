// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'Zanzibarr';

  @override
  String get settingsTitle => 'تنظیمات';

  @override
  String get appSectionTitle => 'برنامه';

  @override
  String get appSectionSubtitle =>
      'ترجیحات زبان و ظاهر در همین دستگاه ذخیره می‌شود.';

  @override
  String get languageLabel => 'زبان';

  @override
  String get themeLabel => 'ظاهر';

  @override
  String get themeDark => 'تیره';

  @override
  String get themeLight => 'روشن';

  @override
  String get advancedSettings => 'تنظیمات پیشرفته';

  @override
  String get openExternalPlayer => 'Open in external player';

  @override
  String get externalPlayerOpened =>
      'Opened in external player. Local playback is paused.';

  @override
  String externalPlayerOpenFailed(String error) {
    return 'Could not open external player: $error';
  }

  @override
  String get play => 'پخش';

  @override
  String get pause => 'مکث';

  @override
  String get selectNzbAndPlay => 'انتخاب NZB و پخش';

  @override
  String get selectNzbHint => 'باز کردن یک فایل .nzb از سیستم فایل';

  @override
  String get searchIndexerCard => 'Search the indexer';

  @override
  String get searchIndexerCardHint => 'Find releases on a Newznab indexer';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Release name…';

  @override
  String get searchTooltip => 'Search';

  @override
  String get searchClearTooltip => 'Clear';

  @override
  String get searchNoResults => 'No results found';

  @override
  String get searchEmptyHint => 'Type a release name to search your indexer.';

  @override
  String searchResultsTotal(int count) {
    return '$count results';
  }

  @override
  String searchDownloadFailed(String error) {
    return 'Could not download the NZB: $error';
  }

  @override
  String get indexerMissingHint =>
      'Set up the indexer URL and API key in settings first.';

  @override
  String get goToIndexerSettings => 'Open settings';

  @override
  String get engineStarting => 'در حال آماده‌سازی موتور پخش محلی…';

  @override
  String get engineStartFailed => 'موتور پخش محلی راه‌اندازی نشد';

  @override
  String get engineStartFailedHint =>
      'فایل‌های موتور و نصب برنامه را بررسی کنید و دوباره تلاش کنید.';

  @override
  String get retry => 'تلاش دوباره';

  @override
  String errorOpenNzb(String error) {
    return 'فایل NZB باز نشد: $error';
  }

  @override
  String get providerSettingsTooltip => 'تنظیمات ارائه‌دهنده';

  @override
  String get backTooltip => 'بازگشت';

  @override
  String get providerTitle => 'ارائه‌دهنده';

  @override
  String get nntpSectionTitle => 'اتصال NNTP';

  @override
  String get nntpSectionSubtitle =>
      'جزئیات فقط در کیف‌کلید امن همین دستگاه ذخیره می‌شود.';

  @override
  String get serverAddressLabel => 'آدرس سرور';

  @override
  String get portLabel => 'پورت';

  @override
  String get connectionLimitLabel => 'محدودیت اتصال';

  @override
  String get connectionLimitHint => 'محدودیت طرح';

  @override
  String get usernameLabel => 'نام کاربری';

  @override
  String get passwordLabel => 'رمز عبور';

  @override
  String get passwordShowTooltip => 'نمایش رمز عبور';

  @override
  String get passwordHideTooltip => 'پنهان کردن رمز عبور';

  @override
  String get saveSecurelyLabel => 'ذخیره امن';

  @override
  String get savingLabel => 'در حال ذخیره…';

  @override
  String get settingsSaved => 'تنظیمات در حافظه امن ذخیره شد.';

  @override
  String settingsSaveFailed(String error) {
    return 'ذخیره نشد: $error';
  }

  @override
  String get secureStorageUnavailable => 'دسترسی به حافظه امن ممکن نشد';

  @override
  String get connectionLimitWarning =>
      'تنظیم محدودیت اتصال بالاتر از طرح ارائه‌دهنده شما ممکن است خطای «اتصالات بیش از حد» ایجاد کند.';

  @override
  String get indexerSectionTitle => 'Indexer (Newznab)';

  @override
  String get indexerSectionSubtitle =>
      'Search a Newznab-compatible indexer; the API key is stored in this device\'s secure keychain. Leave the URL empty to disable the indexer.';

  @override
  String get indexerUrlLabel => 'Indexer URL';

  @override
  String get indexerUrlInvalid =>
      'Enter a valid URL starting with http:// or https://';

  @override
  String get indexerApiKeyLabel => 'API key';

  @override
  String get indexerSaveLabel => 'Save indexer';

  @override
  String get indexerTestButton => 'Test connection';

  @override
  String indexerTestSuccess(String name) {
    return 'Connected: $name';
  }

  @override
  String indexerTestFailed(String error) {
    return 'Connection failed: $error';
  }

  @override
  String validationRequired(String field) {
    return '$field الزامی است';
  }

  @override
  String validationIntegerRange(String field, int min, int max) {
    return '$field باید بین $min و $max باشد';
  }

  @override
  String get validationHostNoProtocol =>
      'فقط نام سرور را وارد کنید، بدون پروتکل یا پورت';

  @override
  String get validationHostInvalid => 'یک نام سرور معتبر وارد کنید';

  @override
  String get closePlayer => 'بستن پخش‌کننده';

  @override
  String get fullscreen => 'تمام‌صفحه';

  @override
  String get subtitleControlsTooltip => 'کنترل‌های زیرنویس روی صفحه';

  @override
  String get miniPlayer => 'پخش‌کننده کوچک';

  @override
  String get exitMiniPlayer => 'خروج از پخش‌کننده کوچک';

  @override
  String get previousFrame => 'فریم قبلی';

  @override
  String get nextFrame => 'فریم بعدی';

  @override
  String get playbackSpeedTooltip => 'سرعت پخش';

  @override
  String get audioTrack => 'تراک صوتی';

  @override
  String get subtitleTrack => 'تراک زیرنویس';

  @override
  String get muteTooltip => 'بی‌صدا کردن';

  @override
  String get unmuteTooltip => 'صدادار کردن';

  @override
  String get loadFromFile => 'بارگذاری از فایل…';

  @override
  String get subtitleDownloadAll => 'Download all subtitles (.zip)';

  @override
  String get subtitleDownloading => 'Downloading subtitles…';

  @override
  String subtitleDownloadAllSaved(String path) {
    return 'Subtitles saved to $path';
  }

  @override
  String subtitleDownloadAllPartial(String path, String warning) {
    return 'Subtitles saved to $path with warnings: $warning';
  }

  @override
  String subtitleDownloadAllFailed(String error) {
    return 'Could not download subtitles: $error';
  }

  @override
  String get auto => 'خودکار';

  @override
  String get off => 'خاموش';

  @override
  String get subtitleDecreaseTooltip => 'کوچک‌تر کردن زیرنویس';

  @override
  String get continueWatching => 'ادامه تماشا';

  @override
  String get videoFitCover => 'پر کردن صفحه';

  @override
  String get videoFitContain => 'متناسب با صفحه';

  @override
  String get updateAvailable => 'به‌روزرسانی موجود است';

  @override
  String get updateNow => 'همین حالا به‌روزرسانی کن';

  @override
  String get updateLater => 'بعداً';

  @override
  String get updateSkip => 'رد کردن این نسخه';

  @override
  String get updateDownloading => 'در حال دانلود به‌روزرسانی…';

  @override
  String get updateOpenPage => 'باز کردن صفحه دانلود';

  @override
  String updateFailed(String error) {
    return 'به‌روزرسانی ناموفق: $error';
  }

  @override
  String get historyRemoveTooltip => 'حذف از تاریخچه';

  @override
  String historyRemaining(String time) {
    return '$time باقی مانده';
  }

  @override
  String get subtitleColor => 'رنگ زیرنویس';

  @override
  String get subtitleIncreaseTooltip => 'بزرگ‌تر کردن زیرنویس';

  @override
  String get subtitleMoveUpTooltip => 'انتقال زیرنویس به بالا';

  @override
  String get subtitleMoveDownTooltip => 'انتقال زیرنویس به پایین';

  @override
  String get subtitleEarlierTooltip => 'زیرنویس 0.1 ثانیه زودتر';

  @override
  String get subtitleLaterTooltip => 'زیرنویس 0.1 ثانیه دیرتر';

  @override
  String get closeSubtitleControlsTooltip => 'بستن کنترل‌های زیرنویس';

  @override
  String get smartCanvasAreaLabel => 'ناحیه برش Smart Canvas';

  @override
  String get smartCanvasSemanticsHint =>
      'برای اعمال دوبار ضربه بزنید. برای لغو کلید Escape را فشار دهید.';

  @override
  String get smartCanvasHintText => 'دوبار ضربه: اعمال · Esc: لغو';

  @override
  String get cropHandleTopLeft => 'دستگیره برش بالا-چپ';

  @override
  String get cropHandleTopRight => 'دستگیره برش بالا-راست';

  @override
  String get cropHandleBottomLeft => 'دستگیره برش پایین-چپ';

  @override
  String get cropHandleBottomRight => 'دستگیره برش پایین-راست';

  @override
  String get statusPreparing => 'در حال آماده‌سازی…';

  @override
  String get engineBadgePreparing => 'در حال آماده‌سازی libmpv بومی…';

  @override
  String get errorProviderSettingsMissing =>
      'تنظیمات ارائه‌دهنده ناقص است. ابتدا اطلاعات خود را در صفحه تنظیمات وارد کنید.';

  @override
  String get statusConnecting =>
      'در حال اتصال و دریافت اولین قطعه (یادگیری ساختار)…';

  @override
  String statusReadingVideoStructure(String filename) {
    return 'در حال خواندن ساختار ویدیو: $filename';
  }

  @override
  String get statusPreparingCompressed =>
      'Compressed archive — decoding sequentially, the first open may take a while…';

  @override
  String get repairButton => 'Repair with PAR2';

  @override
  String get repairCancelButton => 'Cancel repair';

  @override
  String get repairPhaseLoading => 'Loading PAR2 index…';

  @override
  String get repairPhaseVerifying =>
      'Verifying slices (full pass over the set)…';

  @override
  String get repairPhaseSolving => 'Solving the recovery matrix…';

  @override
  String get repairPhaseRepairing => 'Rebuilding damaged slices…';

  @override
  String get repairPhaseWriting => 'Writing the repair overlay…';

  @override
  String get repairPhaseDone => 'Repair complete';

  @override
  String repairSuccess(int count) {
    return 'Repair complete: $count slices rebuilt. Reopening…';
  }

  @override
  String get repairClean =>
      'Verification finished — no damage found in this release.';

  @override
  String repairFailed(String error) {
    return 'Repair failed: $error';
  }

  @override
  String statusBuffering(String filename) {
    return 'در حال بافر کردن: $filename';
  }

  @override
  String statusPlaying(String filename) {
    return 'در حال پخش: $filename';
  }

  @override
  String statusWaitingTracks(String filename) {
    return 'در انتظار تراک‌های ویدیو: $filename';
  }

  @override
  String bufferingPercent(String percent) {
    return ' $percent%';
  }

  @override
  String statusStartingVideo(String progress, String filename) {
    return 'شروع ویدیو$progress: $filename';
  }

  @override
  String errorStreamStartTimeout(int seconds) {
    return 'استریم Usenet ظرف $seconds ثانیه شروع نشد. ممکن است اتصال ارائه‌دهنده، اولین قطعه یا محتوای NZB پاسخ ندهد.';
  }

  @override
  String errorVideoDetectTimeout(int seconds) {
    return 'ویدیو ظرف $seconds ثانیه شناسایی نشد. ممکن است NZB به‌جای ویدیوی مستقیم حاوی آرشیو چندبخشی/PAR2 باشد، یک قطعه گم شده باشد یا استریم خوانا نباشد.';
  }

  @override
  String get engineBadgeDiskCacheOff => 'کش دیسک خاموش';

  @override
  String get engineBadgeSdrSafePath => 'مسیر امن SDR';

  @override
  String errorControlFailed(String error) {
    return 'کنترل اعمال نشد: $error';
  }

  @override
  String errorZoomFailed(String error) {
    return 'زوم اعمال نشد: $error';
  }

  @override
  String get errorPipUnavailable =>
      'تصویر در تصویر (PiP) در این پلتفرم در دسترس نیست.';

  @override
  String get fileTypeSubtitles => 'زیرنویس‌ها';

  @override
  String get fileTypeAudioFiles => 'فایل‌های صوتی';

  @override
  String seekBackSeconds(int seconds) {
    return '$seconds ثانیه به عقب';
  }

  @override
  String seekForwardSeconds(int seconds) {
    return '$seconds ثانیه به جلو';
  }

  @override
  String get cancelCanvasEditing => 'لغو ویرایش بوم';

  @override
  String get resetCanvas => 'بازنشانی بوم';

  @override
  String get subtitleControls => 'کنترل‌های زیرنویس';

  @override
  String get loopSetA => 'تنظیم نقطه A';

  @override
  String get loopSetB => 'تنظیم نقطه B';

  @override
  String get loopClear => 'پاک کردن حلقه A–B';

  @override
  String get tuningMenuItem => 'تنظیمات ویدیو و صدا…';

  @override
  String get tuningDialogTitle => 'ویدیو و صدا';

  @override
  String get closeTooltip => 'بستن';

  @override
  String get videoPresetLabel => 'پیش‌تنظیم ویدیو';

  @override
  String get presetNatural => 'طبیعی';

  @override
  String get presetCinema => 'سینمایی';

  @override
  String get presetVivid => 'زنده';

  @override
  String get gpuScalingLabel => 'مقیاس‌بندی GPU';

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
  String get presetLowPower => 'مصرف کم';

  @override
  String get presetBalanced => 'متعادل';

  @override
  String get presetQuality => 'کیفیت';

  @override
  String get audioPresetLabel => 'پیش‌تنظیم صدا';

  @override
  String get presetDialogue => 'دیالوگ';

  @override
  String get presetNight => 'شب';

  @override
  String get seekStepLabel => 'گام جستجو';

  @override
  String get showChapters => 'Show chapters';

  @override
  String get gpuAdapterLabel => 'Custom graphics adapter';

  @override
  String get gpuAdapterDeviceLabel => 'Graphics adapter';

  @override
  String get gpuAdapterPreferenceFailed =>
      'Couldn\'t save the Windows graphics preference for this app.';

  @override
  String get periodicInfoLabel => 'اطلاعات دوره‌ای';

  @override
  String get secondsUnitShort => 'ث';

  @override
  String get audioSyncLabel => 'همگام‌سازی صدا';

  @override
  String get audioEarlierTooltip => 'صدا 0.1 ثانیه زودتر';

  @override
  String get audioLaterTooltip => 'صدا 0.1 ثانیه دیرتر';

  @override
  String get decodingLabel => 'رمزگشایی';

  @override
  String get decodingHardware => 'سخت‌افزاری';

  @override
  String get decodingSoftware => 'نرم‌افزاری';

  @override
  String get compatibilityPlaybackLabel => 'Compatibility playback';

  @override
  String get compatibilityPlaybackHint =>
      'For black or incorrect video. Uses software decoding and SDR, and disables HDR/Dolby Vision output and video/DV filters. CPU use may increase; Dolby Vision colors may be inaccurate.';

  @override
  String get dynamicRangeLabel => 'محدوده دینامیک';

  @override
  String get hdrInfoText =>
      'فقط قالب‌هایی که توسط محتوا ارائه می‌شوند قابل انتخاب هستند؛ بقیه غیرفعال‌اند. هنگام انتخاب SDR، محتوای HDR به bt.709 تون-مپ می‌شود (BT.2390 + تشخیص پیک). HDR10+ غیرفعال است زیرا libmpv نمی‌تواند متادیتای دینامیک آن را تشخیص دهد؛ Dolby Vision در پروفایل‌هایی پشتیبانی می‌شود که شامل لایه پایه HDR10 باشند.';

  @override
  String get doneLabel => 'انجام شد';

  @override
  String get videoPreparing => 'در حال آماده‌سازی ویدیو…';

  @override
  String get dvReshapeApplying => 'در حال اعمال تصحیح رنگ Dolby Vision…';

  @override
  String get dvReshapeActiveHw =>
      'تصحیح رنگ Dolby Vision فعال است (رمزگشایی سخت‌افزاری)';

  @override
  String get dvReshapeActiveSw =>
      'تصحیح رنگ Dolby Vision فعال است (رمزگشایی نرم‌افزاری)';

  @override
  String get dvReshapeFailed =>
      'تصحیح رنگ Dolby Vision روی این دستگاه آغاز نشد. برای جزئیات ضربه بزنید.';

  @override
  String get dvReshapeFailedShort =>
      'تصحیح رنگ Dolby Vision آغاز نشد — جزئیات در تنظیمات پیشرفته است.';

  @override
  String get dvReshapeDiagnosticsTitle => 'عیب‌یابی تصحیح DV';

  @override
  String get dvReshapeDiagnosticsEmpty =>
      'هیچ خط گزارشی از موتور برای فیلتر ثبت نشد.';

  @override
  String get errFormatNotRecognized =>
      'قالب رسانه شناسایی نشد. ممکن است NZB به‌جای ویدیوی مستقیم، آرشیو یا دادهٔ بازیابی PAR2 در بر داشته باشد.';

  @override
  String get errLocalStreamUnreadable =>
      'جریان ویدیوی محلی خوانده نشد. ممکن است یک بخش Usenet گم باشد یا اتصال قطع شده باشد.';

  @override
  String get errDecoderFailed =>
      'رمزگشای ویدیو یا صوت نتوانست جریان را باز کند.';

  @override
  String get errPlayerGeneric => 'پخش‌کننده نتوانست جریان را باز کند.';

  @override
  String get errNoMpvDetail => 'libmpv هیچ جزئیاتی ارائه نداد.';

  @override
  String get errNoEngineDetail => 'موتور پخش جریانی هیچ جزئیاتی ارائه نداد.';

  @override
  String technicalDetail(String detail) {
    return 'جزئیات فنی: $detail';
  }

  @override
  String get errProviderConnectionLimit =>
      'به حد اتصال‌های هم‌زمان ارائه‌دهندهٔ Usenet رسیدید. سایر جلسات فعال را ببندید یا کمی بعد دوباره تلاش کنید. اگر ادامه یافت، تعداد اتصال‌ها را در برنامه تا حد بسته‌تان کم کنید.';

  @override
  String get errAuthFailed =>
      'احراز هویت Usenet ناموفق بود. نام کاربری و رمز عبور را در تنظیمات ارائه‌دهنده بررسی کنید.';

  @override
  String get errRarEncrypted =>
      'آرشیو RAR رمزنگاری‌شده است. انتشارهای RAR محافظت‌شده با رمز پشتیبانی نمی‌شوند؛ انتشاری را انتخاب کنید که بدون رمزنگاری بسته‌بندی شده باشد (STORE).';

  @override
  String get err7zPassword =>
      'رمز آرشیو 7z وجود ندارد یا نامعتبر است. NZB‌ای را انتخاب کنید که رمز را در فراداده‌های خود دارد.';

  @override
  String get errArchiveCompressed =>
      'این آرشیو فشرده است. پخش فوری به انتشاری نیاز دارد که بدون فشرده‌سازی (COPY/STORE، 7z/RAR) بسته‌بندی شده باشد.';

  @override
  String get errArchiveSolid =>
      'این آرشیو ساختار solid دارد. جابه‌جایی تصادفی به انتشاری با بسته‌بندی STORE غیر-solid نیاز دارد.';

  @override
  String get errRar4 =>
      'این آرشیو RAR از قالب قدیمی (RAR4 یا قدیمی‌تر) استفاده می‌کند. فقط انتشارهای RAR5 STORE قابل پخش‌اند.';

  @override
  String get errSplitArchiveBroken =>
      'آرشیو چندبخشی (7z/RAR) ناقص یا خراب است. NZB کاملی را انتخاب کنید که همهٔ مجلدها و بخش‌ها را داشته باشد.';

  @override
  String get errMissingSegments =>
      'NZB ناقص یا خراب است: همهٔ بخش‌های لازم Usenet یافت نمی‌شوند. برای این انتشار یک NZB کامل دیگر انتخاب کنید.';

  @override
  String get errConnectionFailed =>
      'اتصال به ارائه‌دهندهٔ Usenet ممکن نشد. اتصال اینترنت، نشانی سرور، درگاه و دسترس‌پذیری ارائه‌دهنده را بررسی کنید.';

  @override
  String get errNzbUnreadable =>
      'فایل NZB خوانده نشد یا خراب است. یک فایل NZB معتبر و کامل انتخاب کنید.';

  @override
  String get errArchiveNotPlayable =>
      'آرشیو (7z/RAR) داخل NZB قابل پخش نیست یا ساختارش خراب است. یک انتشار STORE کامل انتخاب کنید.';

  @override
  String get errNoPlayableMedia =>
      'هیچ جریان ویدیویی پشتیبانی‌شده‌ای در NZB یافت نشد. انتشاری با رسانهٔ مستقیم یا آرشیو STORE پشتیبانی‌شده انتخاب کنید.';

  @override
  String get errStreamStartupGeneric =>
      'جریان آغاز نشد. محتوای NZB و اتصال ارائه‌دهنده را بررسی کنید.';

  @override
  String get castTooltip => 'Cast to TV';

  @override
  String get castDialogTitle => 'Cast to device';

  @override
  String get castSearching => 'Searching for devices…';

  @override
  String get castNoDevices => 'No cast devices found on your network.';

  @override
  String get castUnavailable => 'Casting is unavailable for this stream';

  @override
  String get castConnecting => 'Connecting…';

  @override
  String castPlayingOn(String device) {
    return 'Playing on $device';
  }

  @override
  String get castDisconnect => 'Disconnect';

  @override
  String castFailed(String error) {
    return 'Casting failed: $error';
  }

  @override
  String get episodeSwitch => 'Switch episode';

  @override
  String get subtitleFont => 'Subtitle font';

  @override
  String get entryPickerTitle => 'Choose what to play';

  @override
  String get entryPickerSubtitle =>
      'This NZB contains multiple videos — pick one to start streaming.';

  @override
  String get entryKindDirect => 'Video';

  @override
  String get entryKindArchive => 'Archive';

  @override
  String get entryDeliveryStream =>
      'Stored without compression — streams directly, seeking is instant.';

  @override
  String get entryDeliveryDecode =>
      'Compressed archive — unpacked while streaming; later episodes take longer to start and seeking back is slower.';

  @override
  String get entryDeliveryDownload =>
      'Compressed RAR — the whole archive is downloaded first, then the episode is unpacked. Starting takes a while.';

  @override
  String get entryDeliveryMixed =>
      'Some files stream directly, others have to be unpacked or downloaded first.';

  @override
  String entryParts(int count) {
    return '$count parts';
  }

  @override
  String get rssCard => 'RSS feeds';

  @override
  String get rssCardHint => 'Browse feeds and saved search tags';

  @override
  String get rssTitle => 'RSS';

  @override
  String get rssFeeds => 'Feeds';

  @override
  String get rssTags => 'Search tags';

  @override
  String get rssAddFeed => 'Add feed';

  @override
  String get rssEditFeed => 'Edit feed';

  @override
  String get rssAddTag => 'Add tag';

  @override
  String get rssEditTag => 'Edit tag';

  @override
  String get rssFeedName => 'Name';

  @override
  String get rssFeedUrl => 'Feed URL';

  @override
  String get rssTagName => 'Tag name';

  @override
  String get rssTagPattern => 'Search text';

  @override
  String get rssTagModeContains => 'Contains';

  @override
  String get rssTagModeRegex => 'Regex';

  @override
  String get rssTagAllFeeds => 'All feeds';

  @override
  String get rssInvalidRegex => 'Invalid regular expression';

  @override
  String get rssRefresh => 'Refresh';

  @override
  String get rssPlay => 'Play';

  @override
  String get rssEdit => 'Edit';

  @override
  String get rssDelete => 'Delete';

  @override
  String get rssSave => 'Save';

  @override
  String get rssCancel => 'Cancel';

  @override
  String get rssNoFeeds => 'Add an RSS feed to get started';

  @override
  String get rssSelectSource => 'Select a feed or a tag';

  @override
  String get rssNoItems => 'No items';

  @override
  String get rssFilter => 'Filter by title';

  @override
  String get rssFilterClose => 'Close filter';

  @override
  String get rssFilterHint => 'Filter by title…';

  @override
  String get rssDownloadNzb => 'Download NZB';

  @override
  String rssSaved(String path) {
    return 'Saved: $path';
  }

  @override
  String get rssTitleCopied => 'Title copied';

  @override
  String get rssFavorites => 'Favorites';

  @override
  String get rssAddFavorite => 'Add to favorites';

  @override
  String get rssRemoveFavorite => 'Remove from favorites';

  @override
  String get settingsRssTransferTitle => 'RSS import / export';

  @override
  String get settingsRssTransferHint =>
      'Back up feeds, search tags and favorites to JSON, or restore them from a file.';

  @override
  String get settingsRssExport => 'Export to JSON';

  @override
  String get settingsRssImport => 'Import from JSON';

  @override
  String settingsRssExportDone(String path) {
    return 'Exported to $path';
  }

  @override
  String get settingsRssImportDone => 'RSS data imported';

  @override
  String settingsRssExportFailed(String error) {
    return 'Could not export RSS data: $error';
  }

  @override
  String settingsRssImportFailed(String error) {
    return 'Could not import RSS data: $error';
  }

  @override
  String get settingsRssImportInvalid =>
      'The file is not a valid RSS backup JSON';

  @override
  String get settingsRssImportDialogTitle => 'Import RSS data';

  @override
  String get settingsRssImportDialogBody =>
      'Choose what to restore. Selected items replace your current data.';

  @override
  String settingsRssImportFeeds(int count) {
    return 'Feeds ($count)';
  }

  @override
  String settingsRssImportTags(int count) {
    return 'Tags ($count)';
  }

  @override
  String settingsRssImportFavorites(int count) {
    return 'Favorites ($count)';
  }

  @override
  String get settingsRssImportConfirm => 'Import';

  @override
  String get upNextTitle => 'Up next';

  @override
  String upNextStarting(Object seconds) {
    return 'Starting in ${seconds}s';
  }

  @override
  String get upNextPlayNow => 'Play now';

  @override
  String get upNextFinish => 'Finish episode';

  @override
  String get upNextClearQueue => 'Clear queue';

  @override
  String get entryWatchedTooltip => 'Watched';

  @override
  String get searchHealthGood => 'Good';

  @override
  String get searchHealthRepairable => 'Repairable';

  @override
  String get searchHealthRisky => 'Risky';

  @override
  String get searchHealthMissing => 'Incomplete';

  @override
  String searchHealthSampled(int missing, int sampled) {
    return '$missing of $sampled sampled articles missing';
  }

  @override
  String searchHealthPar2Blocks(int count) {
    return '$count PAR2 recovery blocks available';
  }

  @override
  String get searchHealthNoPar2 => 'No PAR2 repair data in this post';

  @override
  String get searchHealthMissingVolumes =>
      'Some archive volumes are missing from the NZB';

  @override
  String get searchHealthCheckTooltip => 'Check NZB health';

  @override
  String get subtitleSearchTooltip => 'Search subtitles online';

  @override
  String get subtitleSearchTitle => 'OpenSubtitles';

  @override
  String get subtitleSearching => 'Searching…';

  @override
  String get subtitleSearchNoResults => 'No subtitles found for this release.';

  @override
  String get subtitleSearchPickLanguage => 'Pick at least one language.';

  @override
  String get subtitleSearchFailed => 'Subtitle search failed.';

  @override
  String get subtitleSearchMatch => 'Exact file match';

  @override
  String subtitleSearchDownloads(int count) {
    return '$count downloads';
  }

  @override
  String get subtitleSearchMissingSettings =>
      'Add your OpenSubtitles API key in Settings to search subtitles.';

  @override
  String get subtitleSearchClose => 'Close';

  @override
  String get settingsOsSectionTitle => 'OpenSubtitles';

  @override
  String get settingsOsSectionSubtitle =>
      'Optional — brings automatic online subtitle search (OpenSubtitles) to the player. Create a free account and an API key under Profile → API consumers on opensubtitles.com. Signing in raises the daily download limit.';

  @override
  String get settingsOsUrlLabel => 'API base URL';

  @override
  String get settingsOsApiKeyLabel => 'OpenSubtitles API key';

  @override
  String get settingsOsUsernameLabel => 'Username (optional)';

  @override
  String get settingsOsPasswordLabel => 'Password (optional)';

  @override
  String get settingsOsSaveLabel => 'Save subtitle settings';

  @override
  String get saveSearchTooltip => 'Save search';

  @override
  String get removeSavedSearchTooltip => 'Remove saved search';

  @override
  String get searchClearRecentTooltip => 'Clear recent searches';

  @override
  String get searchRecentTitle => 'Recent searches';

  @override
  String get searchSavedTitle => 'Saved searches';

  @override
  String get settingsAccountLabel => 'Account';

  @override
  String get settingsAccountNameLabel => 'Account name';

  @override
  String get settingsAccountNew => '＋ New account…';

  @override
  String get settingsAccountSaveHint =>
      'The account you save becomes the account used for streaming.';

  @override
  String get settingsAccountDeleteTooltip => 'Delete account';

  @override
  String get settingsAccountDeleteTitle => 'Delete account?';

  @override
  String get settingsAccountDeleteBody =>
      'This account will be removed from the list. Other accounts are not affected.';

  @override
  String get settingsAccountDeleteConfirm => 'Delete';

  @override
  String get settingsAccountDeleteCancel => 'Cancel';

  @override
  String get settingsIndexerAccountLabel => 'Indexer';

  @override
  String get settingsIndexerNameLabel => 'Indexer name';

  @override
  String get settingsIndexerNew => '＋ New indexer…';

  @override
  String get settingsIndexerJoinLabel => 'Join searches';

  @override
  String get settingsIndexerJoinHint =>
      'Searches query every enabled indexer in parallel and merge the results.';

  @override
  String get settingsIndexerProxyHint =>
      'Prowlarr / NZBHydra2: add their Newznab-compatible API URL (e.g. http://prowlarr:9696/prowlarr/1/api or http://hydra:5075/api) with the app API key.';

  @override
  String get settingsDohTitle => 'DNS over HTTPS';

  @override
  String get settingsDohHint =>
      'Resolve hostnames through an HTTPS DNS resolver instead of system DNS.';

  @override
  String get settingsDohEnable => 'Use DNS over HTTPS';

  @override
  String get settingsDohProvider => 'Resolver';

  @override
  String get settingsDohCustomUrl => 'Custom resolver URL';

  @override
  String get settingsDohSave => 'Save';

  @override
  String get settingsDohSaved => 'DNS over HTTPS settings saved';

  @override
  String get settingsDohFailed => 'Could not save DNS over HTTPS settings';

  @override
  String get settingsDohConnected => 'Connected';

  @override
  String get settingsDohUnreachable => 'Unreachable';

  @override
  String get settingsDohNotTested => 'Not checked';

  @override
  String get settingsDohCheck => 'Check';
}
