import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final List<MethodCall> calls = <MethodCall>[];

  void mockChannel(Future<Object?> Function(MethodCall call) handler) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MyFlashlightPlugin.channel, (
          MethodCall call,
        ) {
          calls.add(call);
          return handler(call);
        });
  }

  setUp(calls.clear);
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MyFlashlightPlugin.channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('на iOS кидає зрозумілий виняток і не чіпає канал', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

    expect(MyFlashlightPlugin.isSupported, isFalse);
    await expectLater(
      MyFlashlightPlugin.toggle(),
      throwsA(isA<FlashlightUnavailableException>()),
    );
    expect(calls, isEmpty);
  });

  test('на Android повертає стан із нативного боку', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    int toggleCount = 0;
    mockChannel((MethodCall call) async {
      expect(call.method, 'toggle');
      toggleCount++;
      return toggleCount.isOdd;
    });

    expect(await MyFlashlightPlugin.toggle(), isTrue);
    expect(await MyFlashlightPlugin.toggle(), isFalse);
    expect(toggleCount, 2);
  });

  test('NO_FLASH перетворюється у FlashlightUnavailableException', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    mockChannel(
      (MethodCall call) async => throw PlatformException(
        code: 'NO_FLASH',
        message: 'Пристрій не має спалаху камери.',
      ),
    );

    await expectLater(
      MyFlashlightPlugin.toggle(),
      throwsA(
        isA<FlashlightUnavailableException>().having(
          (FlashlightUnavailableException error) => error.message,
          'message',
          contains('спалаху'),
        ),
      ),
    );
  });
}
