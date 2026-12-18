import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:zanzibarr/player/chapter.dart';
import 'package:zanzibarr/player/gyuni_player_controls.dart';

import 'l10n_test_helper.dart';

Widget _buildChrome({
  bool visible = true,
  bool ready = true,
  bool doubleTapEnabled = true,
  bool playing = true,
  bool buffering = false,
  double volume = 80,
  VoidCallback? onVideoTap,
  VoidCallback? onActivity,
  ValueChanged<int>? onDoubleTapSeek,
  VoidCallback? onToggleFullscreen,
  ValueChanged<double>? onVolumeChanged,
  VoidCallback? onToggleMute,
  VoidCallback? onLoadExternalAudio,
  VoidCallback? onLoadExternalSubtitle,
  VoidCallback? onDownloadAllSubtitles,
  double? subtitleDownloadProgress,
  ValueChanged<Offset>? onShowAdvancedSettings,
  VoidCallback? onOpenTuning,
  VoidCallback? onOpenExternalPlayer,
  FocusNode? playButtonFocusNode,
  double width = 780,
  double height = 500,
  bool hasMultipleEpisodes = false,
  VoidCallback? onEpisodeSwitch,
  List<Chapter> chapters = const [],
  ValueChanged<Duration>? onChapterTap,
  bool showChapters = true,
}) {
  return l10nTestApp(
    Scaffold(
      body: SizedBox(
        width: width,
        height: height,
        child: GyuniPlayerChrome(
          visible: visible,
          ready: ready,
          doubleTapEnabled: doubleTapEnabled,
          playing: playing,
          buffering: buffering,
          periodicInfoVisible: false,
          filename: 'ornek.mkv',
          status: 'Hazır',
          position: const Duration(seconds: 30),
          duration: const Duration(minutes: 90),
          rate: 1.0,
          tracks: const Tracks(),
          selectedTrack: const Track(),
          volume: volume,
          onActivity: onActivity ?? () {},
          onVideoTap: onVideoTap ?? () {},
          onTogglePlay: () {},
          onClose: () {},
          onToggleFullscreen: onToggleFullscreen ?? () {},
          onTogglePictureInPicture: () {},
          onToggleCanvas: () {},
          onToggleVideoFit: () {},
          onToggleSubtitleControls: () {},
          onDoubleTapSeek: onDoubleTapSeek ?? (_) {},
          seekStepSeconds: 10,
          onSkipBackward: () {},
          onSkipForward: () {},
          onFrameBackward: () {},
          onFrameForward: () {},
          onScrubStart: (_) {},
          onScrubUpdate: (_) {},
          onScrubEnd: (_) {},
          onRateSelected: (_) {},
          onSubtitleSelected: (_) {},
          onAudioSelected: (_) {},
          onShowAdvancedSettings: onShowAdvancedSettings ?? (_) {},
          onOpenTuning: onOpenTuning,
          onOpenExternalPlayer: onOpenExternalPlayer,
          playButtonFocusNode: playButtonFocusNode,
          onVolumeChanged: onVolumeChanged ?? (_) {},
          onToggleMute: onToggleMute ?? () {},
          chapters: chapters,
          onChapterTap: onChapterTap ?? (_) {},
          showChapters: showChapters,
          onLoadExternalAudio: onLoadExternalAudio,
          onLoadExternalSubtitle: onLoadExternalSubtitle,
          onDownloadAllSubtitles: onDownloadAllSubtitles,
          subtitleDownloadProgress: subtitleDownloadProgress,
          hasMultipleEpisodes: hasMultipleEpisodes,
          onEpisodeSwitch: onEpisodeSwitch,
        ),
      ),
    ),
  );
}

Future<void> _doubleTapAt(WidgetTester tester, Offset location) async {
  await tester.tapAt(location);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tapAt(location);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('oynat düğmesi yalnız alt çubukta bir kez bulunur', (
    tester,
  ) async {
    await tester.pumpWidget(_buildChrome(playing: false));

    // Üst araç çubuğundaki yinelenen düğme kaldırıldı; oynat simgesi tekil.
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(find.byTooltip('Oynatıcıyı kapat'), findsOneWidget);
  });

  testWidgets('ses kontrolü alt çubukta görünür ve kaydırıcı değeri yansıtır', (
    tester,
  ) async {
    await tester.pumpWidget(_buildChrome());

    expect(find.byTooltip('Sesi kapat'), findsOneWidget);
    final sliders = tester.widgetList<Slider>(find.byType(Slider)).toList();
    // Zaman çizelgesi kaydırıcısının yanında ses kaydırıcısı (0.8) da var.
    expect(sliders.any((slider) => slider.value == 0.8), isTrue);
  });

  testWidgets('tek tık video üzerinde onVideoTap tetikler', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_buildChrome(onVideoTap: () => taps++));

    await tester.tapAt(const Offset(390, 250));
    await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 50));

    expect(taps, 1);
  });

  testWidgets('fare mikro hareketleri onActivity tetiklemez, eşik aşımı tetikler', (
    tester,
  ) async {
    var activities = 0;
    await tester.pumpWidget(_buildChrome(onActivity: () => activities++));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(390, 250));
    await tester.pump();
    expect(activities, 1);

    await mouse.moveTo(const Offset(395, 252));
    await mouse.moveTo(const Offset(387, 248));
    await mouse.moveTo(const Offset(393, 251));
    await tester.pump();
    expect(activities, 1);

    await mouse.moveTo(const Offset(421, 250));
    await tester.pump();
    expect(activities, 2);

    await mouse.removePointer();
  });

  testWidgets('duraklatmada visible false iken chrome gizlenir, hazır değilken görünür', (
    tester,
  ) async {
    await tester.pumpWidget(_buildChrome(playing: false, visible: false));
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      0,
    );

    await tester.pumpWidget(
      _buildChrome(playing: false, visible: false, ready: false),
    );
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      1,
    );
  });

  testWidgets('çift tık sol/sağ bölgede seek, ortada tam ekran tetikler', (
    tester,
  ) async {
    final seeks = <int>[];
    var fullscreenToggles = 0;
    await tester.pumpWidget(
      _buildChrome(
        onDoubleTapSeek: seeks.add,
        onToggleFullscreen: () => fullscreenToggles++,
      ),
    );

    // Sol bölge: -10 sn
    await _doubleTapAt(tester, const Offset(90, 250));
    expect(seeks, [-1]);

    // Sağ bölge: +10 sn
    await _doubleTapAt(tester, const Offset(690, 250));
    expect(seeks, [-1, 1]);

    // Orta bölge: tam ekran
    await _doubleTapAt(tester, const Offset(390, 250));
    expect(fullscreenToggles, 1);
    expect(seeks, [-1, 1]);
  });

  testWidgets('çift dokunma kapalıyken tek dokunma gecikmesiz tetikler', (
    tester,
  ) async {
    var taps = 0;
    final seeks = <int>[];
    var fullscreenToggles = 0;
    await tester.pumpWidget(
      _buildChrome(
        doubleTapEnabled: false,
        onVideoTap: () => taps++,
        onDoubleTapSeek: seeks.add,
        onToggleFullscreen: () => fullscreenToggles++,
      ),
    );

    await tester.tapAt(const Offset(690, 250));
    await tester.pump();
    expect(taps, 1);
    expect(seeks, isEmpty);

    await tester.tapAt(const Offset(390, 250));
    await tester.pump();
    expect(taps, 2);
    expect(fullscreenToggles, 0);
  });

  testWidgets('ara belleğe alma göstergesi merkezde tekil görünür', (
    tester,
  ) async {
    await tester.pumpWidget(_buildChrome(buffering: true));

    // Alt çubuktaki küçük gösterge kaldırıldı; yalnız merkezi halka kalır.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('parça menülerinde dosyadan yükle girişi callback tetikler', (
    tester,
  ) async {
    var audioLoads = 0;
    var subtitleLoads = 0;
    await tester.pumpWidget(
      _buildChrome(
        onLoadExternalAudio: () => audioLoads++,
        onLoadExternalSubtitle: () => subtitleLoads++,
      ),
    );

    // Popup route'un açılış animasyonu fake-async altında koordinatları
    // kaydırdığından fiziksel dokunma yerine menü öğesinin onTap'i doğrudan
    // çağrılır; öğenin varlığı ve bağlantısı burada doğrulanır.
    Future<void> settleMenu() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await tester.tap(find.byTooltip('Ses izi'));
    await settleMenu();
    final audioItem = find.widgetWithText(
      PopupMenuItem<AudioTrack>,
      'Dosyadan yükle…',
    );
    expect(audioItem, findsOneWidget);
    tester.widget<PopupMenuItem<AudioTrack>>(audioItem).onTap!();
    // Gerçek kullanımda InkWell dokunması route'u da kapatır; testte menüyü
    // aynı şekilde elle kapatıyoruz ki ikinci menünün bariyeri açık kalmasın.
    Navigator.of(tester.element(audioItem)).pop();
    await settleMenu();
    expect(audioLoads, 1);
    expect(subtitleLoads, 0);

    await tester.tap(find.byTooltip('Altyazı izi'));
    await settleMenu();
    final subtitleItem = find.widgetWithText(
      PopupMenuItem<SubtitleTrack>,
      'Dosyadan yükle…',
    );
    expect(subtitleItem, findsOneWidget);
    tester.widget<PopupMenuItem<SubtitleTrack>>(subtitleItem).onTap!();
    Navigator.of(tester.element(subtitleItem)).pop();
    await settleMenu();
    expect(subtitleLoads, 1);
    expect(audioLoads, 1);
  });

  testWidgets('yükleme callback yoksa menüde dosya girişi gösterilmez', (
    tester,
  ) async {
    await tester.pumpWidget(_buildChrome());

    await tester.tap(find.byTooltip('Altyazı izi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Dosyadan yükle…'), findsNothing);
  });

  testWidgets('tüm altyazıları indir girişi menünün başında ve callback tetikler', (
    tester,
  ) async {
    var downloads = 0;
    await tester.pumpWidget(
      _buildChrome(
        onLoadExternalSubtitle: () {},
        onDownloadAllSubtitles: () => downloads++,
      ),
    );

    await tester.tap(find.byTooltip('Altyazı izi'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final downloadItem = find.widgetWithText(
      PopupMenuItem<SubtitleTrack>,
      'Tüm altyazıları indir (.zip)',
    );
    expect(downloadItem, findsOneWidget);
    final items = tester
        .widgetList<PopupMenuItem<SubtitleTrack>>(
          find.byType(PopupMenuItem<SubtitleTrack>),
        )
        .toList();
    expect(
      items.first,
      same(tester.widget<PopupMenuItem<SubtitleTrack>>(downloadItem)),
    );

    tester.widget<PopupMenuItem<SubtitleTrack>>(downloadItem).onTap!();
    Navigator.of(tester.element(downloadItem)).pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(downloads, 1);
  });

  testWidgets('shows percentage badge and locks menu item while downloading', (
    tester,
  ) async {
    var downloads = 0;
    await tester.pumpWidget(
      _buildChrome(
        onLoadExternalSubtitle: () {},
        onDownloadAllSubtitles: () => downloads++,
        subtitleDownloadProgress: 0.42,
      ),
    );

    expect(find.text('42%'), findsOneWidget);
    final badge = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(badge.value, 0.42);

    await tester.tap(find.byTooltip('Altyazı izi'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final item = find.widgetWithText(
      PopupMenuItem<SubtitleTrack>,
      'Altyazılar indiriliyor… 42%',
    );
    expect(item, findsOneWidget);
    final menuItem = tester.widget<PopupMenuItem<SubtitleTrack>>(item);
    expect(menuItem.enabled, isFalse);
    expect(menuItem.onTap, isNull);
    final spinner = tester.widget<CircularProgressIndicator>(
      find.descendant(
        of: item,
        matching: find.byType(CircularProgressIndicator),
      ),
    );
    expect(spinner.value, 0.42);
    await tester.tap(item, warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));
    expect(downloads, 0);
  });

  testWidgets('tüm altyazıları indir callback yoksa gösterilmez', (
    tester,
  ) async {
    await tester.pumpWidget(_buildChrome());

    await tester.tap(find.byTooltip('Altyazı izi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Tüm altyazıları indir (.zip)'), findsNothing);
  });

  testWidgets(
    'gelişmiş ayarlar düğmesi alt çubukta görünür ve konumuyla tetikler',
    (tester) async {
      final positions = <Offset>[];
      await tester.pumpWidget(
        _buildChrome(onShowAdvancedSettings: positions.add),
      );

      final button = find.byTooltip('Gelişmiş ayarlar');
      expect(button, findsOneWidget);

      await tester.tap(button);
      // Dış GestureDetector'da çift tık tanıyıcısı yarıştığından tek tık
      // geri çağrısı arena zaman aşımı sonrası düşer (dosyadaki diğer tık
      // testleriyle aynı desen).
      await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 50));

      // Menü düğmenin ekran konumundan açılır (orijin değil).
      expect(positions, hasLength(1));
      expect(positions.single.dx, greaterThan(0));
      expect(positions.single.dy, greaterThan(0));
    },
  );

  testWidgets('mobil/TV ayar düğmesi uzun menü yerine tuningi doğrudan açar', (
    tester,
  ) async {
    var tuningOpens = 0;
    final menuPositions = <Offset>[];
    await tester.pumpWidget(
      _buildChrome(
        onOpenTuning: () => tuningOpens++,
        onShowAdvancedSettings: menuPositions.add,
      ),
    );

    await tester.tap(find.byTooltip('Gelişmiş ayarlar'));
    await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 50));

    expect(tuningOpens, 1);
    expect(menuPositions, isEmpty);
  });

  testWidgets('geniş TV düzeninde Play-Tune-OK zinciri Slidera takılmaz', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final playFocus = FocusNode(debugLabel: 'play');
    addTearDown(playFocus.dispose);
    var tuningOpens = 0;
    await tester.pumpWidget(
      _buildChrome(
        playing: false,
        width: 1200,
        height: 800,
        volume: 100,
        playButtonFocusNode: playFocus,
        onOpenTuning: () => tuningOpens++,
      ),
    );

    playFocus.requestFocus();
    await tester.pump();
    String? focusedTooltip() => FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<Tooltip>()
        ?.message;
    expect(focusedTooltip(), 'Oynat');
    for (var i = 0; i < 12; i++) {
      if (focusedTooltip() == 'Gelişmiş ayarlar') break;
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
    }
    expect(focusedTooltip(), 'Gelişmiş ayarlar');

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump();
    expect(tuningOpens, 1);
  });

  testWidgets('Android harici oynatıcı düğmesi doğrudan callback tetikler', (
    tester,
  ) async {
    var opens = 0;
    await tester.pumpWidget(_buildChrome(onOpenExternalPlayer: () => opens++));

    await tester.tap(find.byTooltip('Harici oynatıcıda aç'));
    await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 50));
    expect(opens, 1);
  });

  testWidgets('sağ tık gelişmiş ayarlar menüsünü açmaz', (tester) async {
    final positions = <Offset>[];
    await tester.pumpWidget(
      _buildChrome(onShowAdvancedSettings: positions.add),
    );

    // Menünün tek girişi alt çubuktaki düğmedir; video üzerinde sağ tık
    // (dokunmatik/TV karşılığı yok) artık bağlı değil.
    await tester.tapAt(const Offset(390, 250), buttons: kSecondaryMouseButton);
    await tester.pump();

    expect(positions, isEmpty);
  });

  testWidgets('chapter ticks are drawn for each chapter', (tester) async {
    final taps = <Duration>[];
    await tester.pumpWidget(
      _buildChrome(
        chapters: const [
          Chapter(start: Duration(seconds: 10), title: 'Intro'),
        ],
        onChapterTap: taps.add,
        showChapters: true,
      ),
    );

    final tick = find.byKey(ValueKey(Duration(seconds: 10)));
    expect(tick, findsOneWidget);

    final dot = tester.widget<Container>(
      find.descendant(of: tick, matching: find.byType(Container)),
    );
    final decoration = dot.decoration! as BoxDecoration;
    expect(decoration.shape, BoxShape.circle);
    expect(dot.constraints?.maxWidth, 5);
    expect(dot.constraints?.maxHeight, 5);

    await tester.tap(tick);
    await tester.pump(const Duration(milliseconds: 301));

    expect(taps, <Duration>[Duration(seconds: 10)]);
  });

  testWidgets('chapter ticks follow the slider track geometry', (tester) async {
    await tester.pumpWidget(
      _buildChrome(
        chapters: const [
          Chapter(start: Duration(seconds: 10), title: 'Intro'),
          Chapter(start: Duration(minutes: 45), title: 'Mid'),
        ],
      ),
    );

    // The thumb (and therefore a chapter tick) is mapped over the track
    // rect, which the default RoundedRectSliderTrackShape insets by half
    // the overlay width (12) on each side. The chrome adds 16 px of
    // horizontal padding around the slider.
    const chromePadding = 16.0;
    const trackInset = 12.0;
    const sliderWidth = 780.0 - 2 * chromePadding;
    double expectedX(Duration start) {
      final ratio = start.inMilliseconds /
          const Duration(minutes: 90).inMilliseconds;
      return chromePadding +
          trackInset +
          ratio * (sliderWidth - 2 * trackInset);
    }

    // A chapter near the start is the discriminating case: the old
    // ratio * fullWidth mapping put it at ~17 px while the track only
    // begins at 16 + 12 = 28 px.
    final intro = find.byKey(ValueKey(Duration(seconds: 10)));
    expect(intro, findsOneWidget);
    expect(
      tester.getRect(intro).center.dx,
      closeTo(expectedX(const Duration(seconds: 10)), 0.5),
    );

    final mid = find.byKey(ValueKey(Duration(minutes: 45)));
    expect(mid, findsOneWidget);

    final tapTarget = tester.getRect(mid);
    expect(tapTarget.center.dx, closeTo(expectedX(const Duration(minutes: 45)), 0.5));
    // 16 px wide tap target centered on the tick, spanning the bar height.
    expect(tapTarget.width, 16);
  });

  testWidgets('no chapter ticks when chapters list is empty', (tester) async {
    await tester.pumpWidget(_buildChrome(chapters: const []));

    expect(find.byKey(ValueKey(Duration(seconds: 10))), findsNothing);
  });

  testWidgets('chapter ticks are hidden when showChapters is false', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildChrome(
        chapters: const [
          Chapter(start: Duration(seconds: 10), title: 'Intro'),
        ],
        showChapters: false,
      ),
    );

    expect(find.byKey(ValueKey(Duration(seconds: 10))), findsNothing);
  });
}
