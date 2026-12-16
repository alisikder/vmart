import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vmart/app/app.dart';

void main() {
  testWidgets('VMartApp smoke test', (WidgetTester tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const VMartApp());
    // Allow initial mock service delay (500ms) to complete cleanly.
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(VMartApp), findsOneWidget);
  });
}
