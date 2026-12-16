import 'package:flutter_test/flutter_test.dart';
import 'package:vmart/app/app.dart';

void main() {
  testWidgets('VMartApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const VMartApp());
    expect(find.byType(VMartApp), findsOneWidget);
  });
}
