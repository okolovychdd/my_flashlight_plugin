import 'package:material_ui/material_ui.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

void main() => runApp(const ExampleApp());

/// Демонстраційний застосунок плагіна: одна кнопка, що перемикає ліхтарик.
class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('my_flashlight_plugin')),
        body: const Center(child: FlashlightButton()),
      ),
    );
  }
}

class FlashlightButton extends StatefulWidget {
  const FlashlightButton({super.key});

  @override
  State<FlashlightButton> createState() => _FlashlightButtonState();
}

class _FlashlightButtonState extends State<FlashlightButton> {
  String _status = 'Ліхтарик вимкнено';

  Future<void> _toggle() async {
    try {
      final bool isOn = await MyFlashlightPlugin.toggle();
      if (mounted) {
        setState(
          () => _status = isOn ? 'Ліхтарик увімкнено' : 'Ліхтарик вимкнено',
        );
      }
    } on FlashlightUnavailableException catch (error) {
      if (mounted) {
        setState(() => _status = error.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(_status),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _toggle,
          child: const Text('Перемкнути ліхтарик'),
        ),
      ],
    );
  }
}
