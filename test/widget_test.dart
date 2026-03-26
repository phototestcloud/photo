// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:photo_studio_app/brand_logo.dart';
import 'package:photo_studio_app/main.dart';
import 'package:photo_studio_app/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App renders the rebranded home screen', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final themeController = await ThemeController.load();

    await tester.pumpWidget(MyApp(themeController: themeController));

    expect(find.byType(BrandLogo), findsOneWidget);
    expect(find.text('Нэвтрэх / Бүртгүүлэх'), findsOneWidget);
  });
}
