import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zanzibarr/app_shell.dart';
import 'package:zanzibarr/settings/ui_preferences.dart';

class _TestUiPreferences extends UiPreferencesController {
  _TestUiPreferences({required this.onLoad}) : super(UiPreferencesStore());

  final Future<void> Function() onLoad;
  var loadCount = 0;

  @override
  Future<void> load() {
    loadCount++;
    return onLoad();
  }
}

void main() {
  test(
    'kritik olmayan arayüz tercihleri motor ve ana ekran açılışını beklemez',
    () async {
      final preferences = _TestUiPreferences(
        onLoad: () => Completer<void>().future,
      );
      var engineStarted = false;

      await initializeNativeEngine(
        preferences,
        engineInitializer: () async {
          engineStarted = true;
        },
      );

      expect(engineStarted, isTrue);
      expect(preferences.loadCount, 1);
    },
  );

  test('motor hazır olmadan başlangıç tamamlanmaz', () async {
    final preferences = _TestUiPreferences(onLoad: () async {});
    final engine = Completer<void>();
    var completed = false;
    final initialization = initializeNativeEngine(
      preferences,
      engineInitializer: () => engine.future,
    ).then((_) => completed = true);
    await Future<void>.delayed(Duration.zero);

    expect(completed, isFalse);
    engine.complete();
    await initialization;
    expect(completed, isTrue);
  });

  testWidgets(
    'ilk native frame gelmese bile başlangıç beklemesi zamanında biter',
    (tester) async {
      var completed = false;
      final never = Completer<void>();
      final waiting = waitForStartupFrame(
        frame: never.future,
      ).then((_) => completed = true);

      await tester.pump(const Duration(milliseconds: 800));

      expect(completed, isTrue);
      await waiting;
    },
  );

  testWidgets(
    'timeout retry aynı native başlangıcı bekler ve double-init yapmaz',
    (tester) async {
      var starts = 0;
      final engine = Completer<void>();
      final preferences = _TestUiPreferences(onLoad: () async {});
      await tester.pumpWidget(
        ZanzibarrBootstrap(
          uiPreferences: preferences,
          initialize: () {
            starts++;
            return engine.future;
          },
        ),
      );
      await tester.pump();
      expect(find.text('Preparing the local playback engine…'), findsOneWidget);

      await tester.pump(const Duration(seconds: 26));
      expect(
        find.text('The local playback engine could not be started'),
        findsOneWidget,
      );

      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(starts, 1);
      expect(find.text('Preparing the local playback engine…'), findsOneWidget);

      engine.complete();
      await tester.pump();
      await tester.pump();
      expect(starts, 1);
      expect(find.byType(HomeScreen), findsOneWidget);
    },
  );
}
