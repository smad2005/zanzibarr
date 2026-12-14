import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zanzibarr/player/gpu_adapter_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('lists adapters and derives integrated vs discrete preference', () async {
    const channel = MethodChannel('com.zanzibarr/test-gpu');
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          return <Object?>[
            {'name': ' Intel UHD Graphics ', 'dedicatedMemory': 0},
            {'name': 'NVIDIA GeForce RTX 4060', 'dedicatedMemory': 8589934592},
            {'name': '   ', 'dedicatedMemory': 0},
            {'name': 'NVIDIA GeForce RTX 4060', 'dedicatedMemory': 8589934592},
            'AMD Radeon Graphics',
            {'name': 'AMD Radeon(TM) Graphics', 'dedicatedMemory': 536870912},
            {'name': 'Intel Iris Xe MAX', 'dedicatedMemory': 4294967296},
            42,
          ];
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    final service = WindowsGpuAdapterService(channel: channel, isWindows: true);

    expect(service.isSupported, isTrue);
    expect(await service.listAdapters(), [
      const GpuAdapterInfo(name: 'Intel UHD Graphics', preference: 1),
      const GpuAdapterInfo(name: 'NVIDIA GeForce RTX 4060', preference: 2),
      const GpuAdapterInfo(name: 'AMD Radeon Graphics', preference: 1),
      const GpuAdapterInfo(name: 'AMD Radeon(TM) Graphics', preference: 1),
      const GpuAdapterInfo(name: 'Intel Iris Xe MAX', preference: 2),
    ]);
    expect(calls, ['listGpuAdapters']);
  });

  test('setPreferredGpu forwards the preference and null clears it', () async {
    const channel = MethodChannel('com.zanzibarr/test-gpu-pref');
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return true;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    final service = WindowsGpuAdapterService(channel: channel, isWindows: true);

    expect(await service.setPreferredGpu(2), isTrue);
    expect(await service.setPreferredGpu(null), isTrue);
    expect(calls.map((call) => call.method), [
      'setPreferredGpu',
      'setPreferredGpu',
    ]);
    expect(calls[0].arguments, {'preference': 2});
    expect(calls[1].arguments, isNull);
  });

  test('unsupported platform returns empty without a channel call', () async {
    const channel = MethodChannel('com.zanzibarr/test-gpu-unsupported');
    var calls = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls++;
          return <Object?>[
            {'name': 'NVIDIA GeForce RTX 4060', 'dedicatedMemory': 1},
          ];
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    final service = WindowsGpuAdapterService(
      channel: channel,
      isWindows: false,
    );

    expect(service.isSupported, isFalse);
    expect(await service.listAdapters(), isEmpty);
    expect(await service.setPreferredGpu(2), isFalse);
    expect(calls, 0);
  });

  test('platform failure returns empty and false', () async {
    const channel = MethodChannel('com.zanzibarr/test-gpu-failure');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          throw PlatformException(code: 'unavailable');
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    final service = WindowsGpuAdapterService(channel: channel, isWindows: true);

    expect(await service.listAdapters(), isEmpty);
    expect(await service.setPreferredGpu(2), isFalse);
  });
}
