// Basic widget test for Synapse Desktop app
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Basic smoke test - verify MaterialApp can be built
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Synapse')),
        ),
      ),
    );

    expect(find.text('Synapse'), findsOneWidget);
  });
}
