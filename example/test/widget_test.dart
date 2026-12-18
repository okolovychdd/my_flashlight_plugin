import 'package:flutter_test/flutter_test.dart';
import 'package:my_flashlight_plugin_example/main.dart';

void main() {
  testWidgets('демо-екран показує кнопку ліхтарика', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());

    expect(find.text('Перемкнути ліхтарик'), findsOneWidget);
    expect(find.text('Ліхтарик вимкнено'), findsOneWidget);
  });
}
