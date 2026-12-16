import 'package:flutter_test/flutter_test.dart';
import 'package:startup_app/main.dart';

void main() {
  testWidgets('Bhojana app renders home screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BhojanaApp());
    expect(find.byType(BhojanaApp), findsOneWidget);
  });
}
