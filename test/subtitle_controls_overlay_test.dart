import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:zanzibarr/player/subtitle_controls_overlay.dart';

import 'l10n_test_helper.dart';

Widget buildOverlay({
  String font = 'sans',
  ValueChanged<String>? onFontChanged,
  VoidCallback? onSearchSubtitles,
  VoidCallback? onDownloadAllSubtitles,
  double? subtitleDownloadProgress,
}) {
  return Scaffold(
    body: SubtitleControlsOverlay(
      scale: 1.0,
      position: 100.0,
      delay: Duration.zero,
      color: '#FFFFFF',
      font: font,
      tracks: const [],
      selectedTrack: SubtitleTrack.no(),
      onScaleChanged: (_) {},
      onPositionChanged: (_) {},
      onDelayChanged: (_) {},
      onColorChanged: (_) {},
      onFontChanged: onFontChanged ?? (_) {},
      onTrackSelected: (_) {},
      onSearchSubtitles: onSearchSubtitles,
      onDownloadAllSubtitles: onDownloadAllSubtitles,
      subtitleDownloadProgress: subtitleDownloadProgress,
      onClose: () {},
    ),
  );
}

void main() {
  testWidgets('font menüsü katalogdaki fontları kendi aileleriyle listeler', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWithL10n(
      buildOverlay(onFontChanged: (id) => selected = id),
    );
    await tester.tap(find.byTooltip('Altyazı yazı tipi'));
    await tester.pumpAndSettle();

    expect(find.text('Noto Sans'), findsOneWidget);
    expect(find.text('Noto Serif'), findsOneWidget);
    expect(find.text('Noto Sans Mono'), findsOneWidget);

    await tester.tap(find.text('Noto Serif'));
    await tester.pumpAndSettle();
    expect(selected, 'serif');
  });

  testWidgets('seçili font tik ile işaretlenir', (tester) async {
    await tester.pumpWithL10n(buildOverlay(font: 'mono'));
    await tester.tap(find.byTooltip('Altyazı yazı tipi'));
    await tester.pumpAndSettle();

    final monoItem = find.ancestor(
      of: find.text('Noto Sans Mono'),
      matching: find.byType(PopupMenuItem<String>),
    );
    final sansItem = find.ancestor(
      of: find.text('Noto Sans'),
      matching: find.byType(PopupMenuItem<String>),
    );
    expect(
      find.descendant(of: monoItem, matching: find.byIcon(Icons.check)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sansItem, matching: find.byIcon(Icons.check)),
      findsNothing,
    );
  });

  testWidgets('arama düğmesi yalnız geri çağırma verilince görünür', (
    tester,
  ) async {
    await tester.pumpWithL10n(buildOverlay());
    expect(find.byTooltip('Altyazıları çevrimiçi ara'), findsNothing);

    await tester.pumpWithL10n(
      buildOverlay(onSearchSubtitles: () {}),
    );
    expect(find.byTooltip('Altyazıları çevrimiçi ara'), findsOneWidget);
  });

  testWidgets('arama düğmesi geri çağrıyı tetikler', (tester) async {
    var pressed = 0;
    await tester.pumpWithL10n(
      buildOverlay(onSearchSubtitles: () => pressed++),
    );
    await tester.tap(find.byTooltip('Altyazıları çevrimiçi ara'));
    await tester.pumpAndSettle();

    expect(pressed, 1);
  });

  testWidgets('tüm altyazıları indir girişi menünün başında ve callback tetikler', (
    tester,
  ) async {
    var downloads = 0;
    await tester.pumpWithL10n(
      buildOverlay(onDownloadAllSubtitles: () => downloads++),
    );
    await tester.tap(find.byTooltip('Altyazı izi'));
    await tester.pumpAndSettle();

    final item = find.widgetWithText(
      PopupMenuItem<SubtitleTrack>,
      'Tüm altyazıları indir (.zip)',
    );
    expect(item, findsOneWidget);
    expect(
      tester
          .widgetList<PopupMenuItem<SubtitleTrack>>(
            find.byType(PopupMenuItem<SubtitleTrack>),
          )
          .first,
      same(tester.widget<PopupMenuItem<SubtitleTrack>>(item)),
    );

    tester.widget<PopupMenuItem<SubtitleTrack>>(item).onTap!();
    Navigator.of(tester.element(item)).pop();
    await tester.pumpAndSettle();
    expect(downloads, 1);
  });

  testWidgets('shows percentage and locks menu item while downloading', (
    tester,
  ) async {
    var downloads = 0;
    await tester.pumpWithL10n(
      buildOverlay(
        onDownloadAllSubtitles: () => downloads++,
        subtitleDownloadProgress: 0.42,
      ),
    );
    await tester.tap(find.byTooltip('Altyazı izi'));
    await tester.pumpAndSettle();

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
    await tester.pumpAndSettle();
    expect(downloads, 0);
  });

  testWidgets('tüm altyazıları indir callback yoksa gösterilmez', (
    tester,
  ) async {
    await tester.pumpWithL10n(buildOverlay());
    await tester.tap(find.byTooltip('Altyazı izi'));
    await tester.pumpAndSettle();

    expect(find.text('Tüm altyazıları indir (.zip)'), findsNothing);
  });
}
