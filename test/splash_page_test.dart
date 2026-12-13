import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:resq_flutter/screens/splash_page.dart';
import 'package:resq_flutter/services/theme_provider.dart';

void main() {
  testWidgets('SplashPage displays branding and navigates after startup init',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: MaterialApp(
          home: SplashPage(
            minDisplay: const Duration(milliseconds: 50),
            maxTimeout: const Duration(milliseconds: 200),
            onInit: () async {},
            nextScreenBuilder: (_) => const Scaffold(
              body: Center(child: Text('NEXT_SCREEN')),
            ),
          ),
        ),
      ),
    );

    expect(find.text('ResQ'), findsOneWidget);
    expect(find.text('Emergency Response & First Aid'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('NEXT_SCREEN'), findsOneWidget);
  });
}
