import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resq_flutter/screens/home_screen.dart';

void main() {
  testWidgets('SOSButton renders Hold-for-SOS label cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: SOSButton()),
        ),
      ),
    );

    expect(find.text('HOLD FOR SOS'), findsOneWidget);
  });
}
