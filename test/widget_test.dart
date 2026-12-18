import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:startup_app/main.dart';
import 'package:startup_app/models/donation.dart';
import 'package:startup_app/services/donation_repository.dart';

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

  testWidgets('DonationRepository persists listings and claims correctly', (WidgetTester tester) async {
    final repo = DonationRepository.instance;
    await repo.init();

    final initialListings = repo.listingsNotifier.value;
    expect(initialListings.isNotEmpty, isTrue);

    // Test creating a new listing
    final newListing = DonationListing(
      id: 'TEST-BATCH-999',
      listingCode: 'BH-TEST-999',
      title: 'Grand Banquet Surplus Sadhya',
      donorOrgName: 'Malabar Palace Banquet',
      donorContactPerson: 'Kabeer Chef',
      donorType: 'Banquet Hall',
      donorPhone: '+91 98765 43210',
      donorAddress: 'Loading Dock #2, Calicut',
      district: 'Kozhikode',
      distanceKm: 2.1,
      dietaryType: DietaryType.veg,
      foodCategory: 'Cooked Veg',
      servings: 150,
      quantityDetails: '35 kg fresh sadhya excess',
      prepTime: 'Today, 12:00 PM',
      pickupDeadline: 'Today, 4:00 PM',
      pickupInstructions: 'Enter from Rear Gate B',
      fssaiNumber: '11322007000123',
      storageStatus: 'Hot Held at 65°C',
      vesselRequirement: 'Bring 4 large stainless steel drums',
      verificationPin: '8821',
      status: DonationStatus.available,
      isEvent: false,
    );

    await repo.addListing(newListing);
    expect(repo.listingsNotifier.value.any((item) => item.id == 'TEST-BATCH-999'), isTrue);

    // Test claiming the listing
    await repo.claimListing(
      id: 'TEST-BATCH-999',
      recipientName: 'Aashraya Care Home',
      recipientType: 'Shelter',
      recipientPhone: '+91 94471 22334',
      assignedDriver: 'Manoj Driver (KL-07-CD-4421)',
    );

    final claimedItem = repo.listingsNotifier.value.firstWhere((item) => item.id == 'TEST-BATCH-999');
    expect(claimedItem.status, equals(DonationStatus.claimed));
    expect(claimedItem.recipientNgoName, equals('Aashraya Care Home'));

    // Test PIN Handover Verification
    final invalidPinResult = await repo.verifyAndCompleteHandover(
      id: 'TEST-BATCH-999',
      enteredPin: '0000',
      sensoryPassed: true,
    );
    expect(invalidPinResult, isFalse);

    final validPinResult = await repo.verifyAndCompleteHandover(
      id: 'TEST-BATCH-999',
      enteredPin: '8821',
      sensoryPassed: true,
    );
    expect(validPinResult, isTrue);

    final completedItem = repo.listingsNotifier.value.firstWhere((item) => item.id == 'TEST-BATCH-999');
    expect(completedItem.status, equals(DonationStatus.completed));
  });

  testWidgets('Receiver Portal mounts with radar feed and LSG verification badge', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final repo = DonationRepository.instance;
    await repo.init();
    await repo.setActiveRole('Community Receiver');

    await tester.pumpWidget(const BhojanaApp());
    await tester.pumpAndSettle();

    // Open App Portal in receiver mode
    final appPortalButton = find.text('Open App Portal').first;
    await tester.tap(appPortalButton);
    await tester.pumpAndSettle();

    // Verify Receiver portal indicators
    expect(find.textContaining('Surplus Discovery Radar'), findsWidgets);
    expect(find.textContaining('Ward Verified Receiver'), findsWidgets);
  });
}
