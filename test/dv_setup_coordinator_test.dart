import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zanzibarr/player/dv_setup_coordinator.dart';

void main() {
  test('DV setup is coalesced per media generation', () async {
    final coordinator = DvSetupCoordinator();
    final first = Completer<void>();
    final calls = <int>[];
    final task = coordinator.runOnce((generation) async {
      calls.add(generation);
      await first.future;
    });
    final duplicate = coordinator.runOnce((generation) async {
      calls.add(generation);
    });
    expect(identical(task, duplicate), isTrue);
    first.complete();
    await Future.wait([task, duplicate]);
    expect(calls, [0]);

    await coordinator.runOnce((generation) async => calls.add(generation));
    expect(calls, [0]);
  });

  test('a new media generation discards stale setup work', () async {
    final coordinator = DvSetupCoordinator();
    final calls = <int>[];
    coordinator.beginMedia();
    final stale = coordinator.runOnce(
      (generation) async => calls.add(generation),
    );
    coordinator.beginMedia();
    await coordinator.runOnce((generation) async => calls.add(generation));
    await stale;
    expect(calls, [2]);
  });
}
