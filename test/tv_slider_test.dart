import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zanzibarr/tv_focus.dart';

void main() {
  testWidgets('Android D-pad slider keeps right edit and allows down exit', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      final sliderFocus = FocusNode(debugLabel: 'slider');
      final nextFocus = FocusNode(debugLabel: 'next');
      addTearDown(sliderFocus.dispose);
      addTearDown(nextFocus.dispose);
      var value = 0.5;

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              navigationMode: NavigationMode.traditional,
            ),
            child: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => Column(
                  children: [
                    TvDpadSliderScope(
                      child: Slider(
                        value: value,
                        focusNode: sliderFocus,
                        autofocus: true,
                        onChanged: (next) => setState(() => value = next),
                      ),
                    ),
                    TextButton(
                      focusNode: nextFocus,
                      onPressed: () {},
                      child: const Text('Next'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(sliderFocus.hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(value, greaterThan(0.5));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(nextFocus.hasPrimaryFocus, isTrue);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
