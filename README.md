# my_flashlight_plugin

Flutter-плагін керування ліхтариком пристрою.

- **Android (Kotlin):** `CameraManager.setTorchMode` через `MethodChannel`
  `my_flashlight_plugin/torch`; перед кожним викликом перевіряються
  `PackageManager.FEATURE_CAMERA_FLASH` і `FLASH_INFO_AVAILABLE`, тому планшет
  чи емулятор без спалаху отримує код помилки `NO_FLASH`, а не краш.
- **iOS / Web:** нативної логіки немає — канал повертає помилку `UNSUPPORTED`,
  а Dart-шар перетворює її на `FlashlightUnavailableException`
  (graceful degradation: застосунок показує діалог замість падіння).

## API

```dart
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

// Перевірка платформи перед показом UI
if (MyFlashlightPlugin.isSupported) { ... }

try {
  final bool isOn = await MyFlashlightPlugin.toggle();
} on FlashlightUnavailableException catch (error) {
  // показати error.message користувачу
}
```

## Приклад

`example/` — демонстраційний застосунок з однією кнопкою.

## Перевірки

```bash
flutter analyze --fatal-infos
flutter test
```

Ці самі кроки ганяє CI (`.github/workflows/validation.yaml`).
