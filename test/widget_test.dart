import 'package:flutter_test/flutter_test.dart';
import 'package:budget_bank/app.dart';

void main() {
  testWidgets('smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SakuraBankApp());
  });
}