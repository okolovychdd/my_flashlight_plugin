import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Помилка, коли ліхтарик недоступний: непідтримувана платформа,
/// відсутній спалах або апаратна відмова.
class FlashlightUnavailableException implements Exception {
  const FlashlightUnavailableException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Публічний API плагіна: уся комунікація з нативним кодом інкапсульована тут.
///
/// Застосунок не створює [MethodChannel] і не знає про Kotlin —
/// він викликає лише [MyFlashlightPlugin.toggle].
class MyFlashlightPlugin {
  const MyFlashlightPlugin._();

  /// Ім'я каналу збігається з тим, що слухає нативна частина (Kotlin).
  static const MethodChannel channel = MethodChannel(
    'my_flashlight_plugin/torch',
  );

  /// Нативна логіка реалізована лише для Android.
  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Перемикає ліхтарик і повертає новий стан (`true` — увімкнено).
  ///
  /// Ніколи не кидає `PlatformException`/`MissingPluginException`:
  /// усі нативні помилки транслюються у [FlashlightUnavailableException],
  /// щоб застосунок міг показати діалог замість падіння.
  static Future<bool> toggle() async {
    if (!isSupported) {
      throw const FlashlightUnavailableException(
        'Ліхтарик підтримується лише на Android.',
      );
    }
    try {
      final bool? state = await channel.invokeMethod<bool>('toggle');
      return state ?? false;
    } on PlatformException catch (error) {
      throw FlashlightUnavailableException(
        error.message ?? 'Ліхтарик недоступний на цьому пристрої.',
      );
    } on MissingPluginException {
      throw const FlashlightUnavailableException(
        'Нативна частина плагіна не підключена.',
      );
    }
  }
}
