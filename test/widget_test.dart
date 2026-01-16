// Basic Flutter widget test for SpendWise app

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendwise/main.dart';

void main() {
  testWidgets('SpendWise app loads successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SpendWiseApp());

    // Verify that the app loads (we should see the splash screen)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
