import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:startup_app/main.dart';

void main() {
  testWidgets('Bhojana app renders home screen smoke test', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const BhojanaApp());
    expect(find.byType(BhojanaApp), findsOneWidget);
  });

  testWidgets('Role switcher toggles between Donor and Receiver mode', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const BhojanaApp());
    await tester.pumpAndSettle();

    // Verify initial receiver presence
    expect(find.text('Receiver'), findsWidgets);

    // Tap on the Donor button in the role switcher
    final donorButton = find.text('Donor').first;
    await tester.tap(donorButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify snackbar feedback
    expect(find.textContaining('Switched to Commercial Donor Portal'), findsOneWidget);

    // Enter app portal
    final appPortalButton = find.text('Open App Portal').first;
    await tester.tap(appPortalButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify switched to Commercial Donor Mode in App Portal
    expect(find.textContaining('Donor Kitchen Dispatch'), findsOneWidget);
  });

  testWidgets('Timeline step description does not leak verification PIN', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const BhojanaApp());
    await tester.pumpAndSettle();

    // Enter app portal
    final appPortalButton = find.text('Open App Portal').first;
    await tester.tap(appPortalButton);
    await tester.pumpAndSettle();

    // Verify timeline steps do not contain raw leaked PIN token
    expect(find.textContaining('PIN #4821'), findsNothing);
    expect(find.textContaining('Sensory check on-site and input donor\'s 4-digit handover PIN'), findsNothing); // Item is not claimed initially
  });
}
