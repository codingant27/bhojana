import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/donation.dart';
import 'storage_service.dart';

class DonationRepository {
  static const String _storageKeyListings = 'bhojana_listings_v2';
  static const String _storageKeyRole = 'bhojana_active_role';
  static const String _storageKeyKarma = 'bhojana_karma_points';
  static const String _storageKeyLang = 'bhojana_lang_is_malayalam';

  static final DonationRepository instance = DonationRepository._internal();
  DonationRepository._internal();

  final ValueNotifier<List<DonationListing>> listingsNotifier = ValueNotifier<List<DonationListing>>([]);
  final ValueNotifier<String> activeRoleNotifier = ValueNotifier<String>('Donor');
  final ValueNotifier<int> karmaNotifier = ValueNotifier<int>(380);
  final ValueNotifier<bool> isMalayalamNotifier = ValueNotifier<bool>(false);

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    final storage = await initStorage();

    // 1. Load active role
    final savedRole = storage.getString(_storageKeyRole);
    if (savedRole != null && (savedRole == 'Donor' || savedRole == 'Community Receiver')) {
      activeRoleNotifier.value = savedRole;
    }

    // 2. Load Karma
    final savedKarma = storage.getInt(_storageKeyKarma);
    if (savedKarma != null) {
      karmaNotifier.value = savedKarma;
    }

    // 3. Load Language
    final savedLang = storage.getBool(_storageKeyLang);
    if (savedLang != null) {
      isMalayalamNotifier.value = savedLang;
    }

    // 4. Load or seed listings
    final rawJson = storage.getString(_storageKeyListings);
    if (rawJson != null && rawJson.isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;
        final loaded = decoded.map((e) => DonationListing.fromJson(e as Map<String, dynamic>)).toList();
        listingsNotifier.value = loaded;
      } catch (e) {
        debugPrint('Error parsing stored listings: $e');
        _seedInitialListings();
      }
    } else {
      _seedInitialListings();
    }

    _initialized = true;
  }

  void _seedInitialListings() {
    final seed = [
      DonationListing(
        id: '1',
        listingCode: 'BH-KL-8821',
        title: 'Malabar Dum Biryani & Raitha (Insulated Urulis)',
        donorOrgName: 'Malabar Spice Convention Hotel',
        donorContactPerson: 'Chef Faizal Rahman (Kitchen Lead)',
        donorType: 'Hotel / Restaurant',
        donorPhone: '+91 98470 12345',
        donorAddress: 'Civil Station Road, near InfoPark Phase 1, Kakkanad, Kochi',
        district: 'Ernakulam',
        distanceKm: 2.1,
        dietaryType: DietaryType.nonVeg,
        foodCategory: 'Cooked Non-Veg',
        servings: 55,
        quantityDetails: 'Fresh chicken dum biryani prepared at 1:00 PM, stored in thermal insulated carriers (>65°C). Zero contamination.',
        prepTime: 'Today, 1:15 PM',
        pickupDeadline: 'Today, 6:45 PM',
        pickupInstructions: 'Direct pickup at service bay rear entrance Gate #2. Commercial loading dock.',
        fssaiNumber: 'FSSAI #11321008000452 (Verified Star Hotel)',
        storageStatus: 'Hot Insulated (>60°C)',
        vesselRequirement: 'Bring insulated food containers / urulis for transfer',
        gateInstructions: 'Gate #2 Service Bay, Kakkanad. Ramp direct to kitchen loading dock.',
        allergens: ['Zero Peanuts', 'Contains Milk Ghee / Dairy'],
        status: DonationStatus.claimed,
        recipientNgoName: 'Aashraya Care Shelter & Orphanage',
        recipientType: 'Shelter',
        recipientContactPerson: 'Sister Reena Varghese',
        recipientPhone: '+91 94471 22334',
        assignedVolunteerOrDriver: 'Manoj Kumar (Auto #KL-07-BW-2144)',
        ngoDarpanId: 'KL-EKM-2023-8821',
        countdownMinutesRemaining: 34,
        verificationPin: '4821',
        imageUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=800&auto=format&fit=crop&q=80',
        coordinationSteps: [
          CoordinationStep(
            title: 'Surplus Declared (Quality Pact Attested)',
            description: 'Verified by Chef Faizal (Digital Food Quality Pact signed)',
            timestamp: '1:45 PM',
            isCompleted: true,
          ),
          CoordinationStep(
            title: 'Geofenced Claim by Aashraya Shelter',
            description: '45-Minute Transit Timer locked & Masked Call bridge unlocked',
            timestamp: '2:10 PM',
            isCompleted: true,
          ),
          CoordinationStep(
            title: 'Volunteer En Route (Transit Timer Active)',
            description: 'Driver Manoj Kumar assigned. ETA: 15 mins.',
            timestamp: '2:25 PM',
            isCompleted: true,
            isCurrent: true,
          ),
          CoordinationStep(
            title: 'Dual Verification PIN Handshake',
            description: 'Sensory inspection (smell, texture, temp) & 4-digit PIN authentication',
            timestamp: 'Pending handoff',
            isCompleted: false,
          ),
        ],
      ),
      DonationListing(
        id: '2',
        listingCode: 'BH-KL-8822',
        title: 'Grand Wedding Sadya Excess (Rice, Sambar, Aviyal, Payasam)',
        donorOrgName: 'Ananthapuri Royal Banquet Hall',
        donorContactPerson: 'Sujith Nair (Banquet General Manager)',
        donorType: 'Wedding Caterer',
        donorPhone: '+91 94470 55667',
        donorAddress: 'Kowdiar Palace Road, Thiruvananthapuram',
        district: 'Thiruvananthapuram',
        distanceKm: 4.5,
        dietaryType: DietaryType.veg,
        foodCategory: 'Cooked Veg',
        servings: 110,
        quantityDetails: 'Untouched wedding feast excess: Steamed Matta Rice, Sambar, Aviyal, Thoran, and Ada Pradhaman kept in food-grade vessels.',
        prepTime: 'Today, 2:00 PM',
        pickupDeadline: 'Today, 8:00 PM',
        pickupInstructions: 'High volume. Auto-rickshaw or mini-van required. Ample parking at Banquet Loading Gate #3.',
        fssaiNumber: 'FSSAI #11319001000889 (Verified Banquet)',
        storageStatus: 'Hot Insulated Holding (>60°C)',
        vesselRequirement: 'Bring large stainless-steel vessels / drum cans',
        gateInstructions: 'Banquet Gate 3 Cargo Ramp, Kowdiar. Forklift available for heavy urulis.',
        allergens: ['Zero Peanuts', 'Zero Eggs', 'Contains Coconut & Dairy Milk'],
        isEvent: true,
        status: DonationStatus.available,
        verificationPin: '7392',
        imageUrl: 'https://images.unsplash.com/photo-1610057099443-fde8c4d50f91?w=800&auto=format&fit=crop&q=80',
        coordinationSteps: [
          CoordinationStep(
            title: 'Scheduled Event Notice Pre-Listed',
            description: 'Pre-declared 14h prior; feast excess sealed untouched',
            timestamp: '2:15 PM',
            isCompleted: true,
            isCurrent: true,
          ),
          CoordinationStep(
            title: 'One-Click Claim by Verified Receiver',
            description: 'Awaiting verified community receiver or citizen within geofenced radius',
            timestamp: 'Available Now',
            isCompleted: false,
          ),
          CoordinationStep(
            title: 'Driver Delegation & Transit Countdown',
            description: 'Direct communication bridge unlocked upon claim',
            timestamp: 'Pending claim',
            isCompleted: false,
          ),
          CoordinationStep(
            title: 'Dual Verification PIN Handshake',
            description: 'On-site sensory quality inspection and handoff',
            timestamp: 'Pending',
            isCompleted: false,
          ),
        ],
      ),
      DonationListing(
        id: '3',
        listingCode: 'BH-KL-8823',
        title: 'Whole Wheat Loaves, Multigrain Breads & Veg Puffs',
        donorOrgName: 'Cochin Artisanal Bakehouse',
        donorContactPerson: 'Mathew Thomas (Head Baker)',
        donorType: 'Bakery',
        donorPhone: '+91 97455 33441',
        donorAddress: 'Round North, Swaraj Round, Thrissur',
        district: 'Thrissur',
        distanceKm: 1.4,
        dietaryType: DietaryType.bakeryDry,
        foodCategory: 'Bakery / Dry',
        servings: 40,
        quantityDetails: '25 freshly baked multigrain loaves and 35 vegetable puffs packed in dry corrugated paper cartons.',
        prepTime: 'Today, 10:00 AM',
        pickupDeadline: 'Today, 9:00 PM',
        pickupInstructions: 'Packaged in dry boxes. Easily transportable via two-wheeler or small vehicle.',
        fssaiNumber: 'FSSAI #11320005000312 (Verified Bakehouse)',
        storageStatus: 'Dry Ambient Room Temp (<24°C)',
        vesselRequirement: 'Pre-packaged in sealed paper cartons. Bring cloth bags or crates.',
        gateInstructions: 'Front Dispatch Counter, Swaraj Round, Thrissur.',
        allergens: ['Contains Wheat Gluten', 'Zero Peanuts'],
        status: DonationStatus.completed,
        recipientNgoName: 'St. Joseph Community Kitchen',
        recipientType: 'Community Kitchen',
        recipientContactPerson: 'Father George',
        recipientPhone: '+91 94950 11223',
        assignedVolunteerOrDriver: 'Brother Antony (Community Van)',
        ngoDarpanId: 'KL-TSR-2021-4401',
        verificationPin: '9154',
        imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=800&auto=format&fit=crop&q=80',
        sensoryInspected: true,
        coordinationSteps: [
          CoordinationStep(
            title: 'Bakery Surplus Posted',
            description: 'Freshness certified by Mathew Thomas',
            timestamp: '11:00 AM',
            isCompleted: true,
          ),
          CoordinationStep(
            title: 'Claimed by St. Joseph Kitchen',
            description: 'Direct self-pickup dispatched',
            timestamp: '11:30 AM',
            isCompleted: true,
          ),
          CoordinationStep(
            title: 'On-Site Sensory Inspection',
            description: 'Passed smell, packaging & texture checks',
            timestamp: '12:20 PM',
            isCompleted: true,
          ),
          CoordinationStep(
            title: 'PIN Handshake Authenticated',
            description: '4-digit token #9154 confirmed. Distributed to 40 shelter residents.',
            timestamp: '12:45 PM',
            isCompleted: true,
            isCurrent: true,
          ),
        ],
      ),
      DonationListing(
        id: '4',
        listingCode: 'BH-KL-8824',
        title: 'Fresh Malabar Porotta & Veg Kurma (Insulated Hot Boxes)',
        donorOrgName: 'Calicut Paragon Kitchens',
        donorContactPerson: 'Chef Sreedharan Nair',
        donorType: 'Hotel / Restaurant',
        donorPhone: '+91 98460 99881',
        donorAddress: 'Kannur Road, Near CH Overbridge, Kozhikode',
        district: 'Kozhikode',
        distanceKm: 3.2,
        dietaryType: DietaryType.veg,
        foodCategory: 'Cooked Veg',
        servings: 60,
        quantityDetails: '120 flaky Malabar porottas with 15 liters of coconut vegetable kurma. Packed warm in food-grade thermoware containers.',
        prepTime: 'Today, 3:30 PM',
        pickupDeadline: 'Today, 9:30 PM',
        pickupInstructions: 'Kitchen staff dispatch counter at Rear Service Bay. Easy vehicle access.',
        fssaiNumber: 'FSSAI #11318002000219 (Verified)',
        storageStatus: 'Hot Insulated (>60°C)',
        vesselRequirement: 'Bring clean vessel carriers or insulated crates',
        gateInstructions: 'Rear Service Bay Ramp, CH Overbridge Road, Kozhikode',
        allergens: ['Contains Wheat Gluten', 'Zero Peanuts'],
        status: DonationStatus.available,
        verificationPin: '3142',
        imageUrl: 'https://images.unsplash.com/photo-1626074353765-517a681e40be?w=800&auto=format&fit=crop&q=80',
        coordinationSteps: [
          CoordinationStep(
            title: 'Daily Evening Surplus Declared',
            description: 'Quality tested & sealed hot by Chef Sreedharan',
            timestamp: '3:45 PM',
            isCompleted: true,
            isCurrent: true,
          ),
          CoordinationStep(
            title: 'Radar Broadcast Active',
            description: 'Awaiting verified community receiver within Kozhikode radius',
            timestamp: 'Available Now',
            isCompleted: false,
          ),
          CoordinationStep(
            title: 'Driver Assignment & 45-Min Timer',
            description: 'Coordinate pickup via masked call bridge upon claim',
            timestamp: 'Pending claim',
            isCompleted: false,
          ),
          CoordinationStep(
            title: 'PIN Verification & Handover',
            description: 'Joint sensory quality confirmation and token exchange',
            timestamp: 'Pending',
            isCompleted: false,
          ),
        ],
      ),
    ];

    listingsNotifier.value = seed;
    _persistListings();
  }

  Future<BhojanaStorage> _getStorage() async {
    if (!_initialized) {
      await init();
    }
    return BhojanaStorage.instance;
  }

  Future<void> _persistListings() async {
    final storage = await _getStorage();
    final list = listingsNotifier.value.map((e) => e.toJson()).toList();
    final jsonStr = jsonEncode(list);
    await storage.setString(_storageKeyListings, jsonStr);
  }

  Future<void> setActiveRole(String role) async {
    activeRoleNotifier.value = role;
    final storage = await _getStorage();
    await storage.setString(_storageKeyRole, role);
  }

  Future<void> toggleLanguage() async {
    isMalayalamNotifier.value = !isMalayalamNotifier.value;
    final storage = await _getStorage();
    await storage.setBool(_storageKeyLang, isMalayalamNotifier.value);
  }

  Future<void> addKarma(int points) async {
    final updated = karmaNotifier.value + points;
    karmaNotifier.value = updated;
    final storage = await _getStorage();
    await storage.setInt(_storageKeyKarma, updated);
  }

  Future<void> deductKarma(int points) async {
    final updated = (karmaNotifier.value - points).clamp(0, 999999);
    karmaNotifier.value = updated;
    final storage = await _getStorage();
    await storage.setInt(_storageKeyKarma, updated);
  }

  // --- Core Domain Operations ---

  Future<void> addListing(DonationListing newListing) async {
    final list = List<DonationListing>.from(listingsNotifier.value);
    list.insert(0, newListing);
    listingsNotifier.value = list;
    await _persistListings();
  }

  Future<void> updateListing(DonationListing updated) async {
    final list = List<DonationListing>.from(listingsNotifier.value);
    final idx = list.indexWhere((item) => item.id == updated.id);
    if (idx != -1) {
      list[idx] = updated;
      listingsNotifier.value = list;
      await _persistListings();
    }
  }

  Future<void> claimListing({
    required String id,
    required String recipientName,
    required String recipientType,
    required String recipientPhone,
    required String assignedDriver,
    String? darpanId,
  }) async {
    final list = List<DonationListing>.from(listingsNotifier.value);
    final idx = list.indexWhere((item) => item.id == id);
    if (idx != -1) {
      final current = list[idx];
      final updatedSteps = [
        CoordinationStep(
          title: 'Surplus Declared (Quality Pact Attested)',
          description: 'Attested by ${current.donorContactPerson}',
          timestamp: current.prepTime,
          isCompleted: true,
        ),
        CoordinationStep(
          title: 'Geofenced Claim by $recipientName',
          description: '45-Minute Transit Timer locked. Masked call & coordination unlocked.',
          timestamp: 'Just now',
          isCompleted: true,
        ),
        CoordinationStep(
          title: 'Receiver Transit Active',
          description: 'Assigned: $assignedDriver. ETA: 25 mins.',
          timestamp: 'In transit',
          isCompleted: true,
          isCurrent: true,
        ),
        CoordinationStep(
          title: 'Dual Handover PIN Handshake',
          description: 'Sensory check on-site and input donor\'s 4-digit handover PIN',
          timestamp: 'Pending handoff',
          isCompleted: false,
        ),
      ];

      list[idx] = current.copyWith(
        status: DonationStatus.claimed,
        recipientNgoName: recipientName,
        recipientType: recipientType,
        recipientContactPerson: recipientName,
        recipientPhone: recipientPhone,
        assignedVolunteerOrDriver: assignedDriver,
        ngoDarpanId: darpanId ?? 'KL-LSG-WARD-44',
        countdownMinutesRemaining: 45,
        coordinationSteps: updatedSteps,
      );
      listingsNotifier.value = list;
      await _persistListings();
      await addKarma(30); // Award karma for active claim
    }
  }

  Future<void> cancelClaim(String id, String reason) async {
    final list = List<DonationListing>.from(listingsNotifier.value);
    final idx = list.indexWhere((item) => item.id == id);
    if (idx != -1) {
      final current = list[idx];
      final updatedSteps = [
        CoordinationStep(
          title: 'Surplus Declared',
          description: 'Attested by ${current.donorContactPerson}',
          timestamp: current.prepTime,
          isCompleted: true,
          isCurrent: true,
        ),
        CoordinationStep(
          title: 'Claim Auto-Released / Withdrawn',
          description: 'Reason: $reason. Returned to available surplus radar.',
          timestamp: 'Just now',
          isCompleted: false,
        ),
      ];

      list[idx] = current.copyWith(
        status: DonationStatus.available,
        recipientNgoName: null,
        recipientType: 'Community Receiver',
        recipientContactPerson: null,
        recipientPhone: null,
        assignedVolunteerOrDriver: null,
        countdownMinutesRemaining: 45,
        coordinationSteps: updatedSteps,
      );
      listingsNotifier.value = list;
      await _persistListings();
    }
  }

  Future<bool> verifyAndCompleteHandover({
    required String id,
    required String enteredPin,
    required bool sensoryPassed,
  }) async {
    final list = List<DonationListing>.from(listingsNotifier.value);
    final idx = list.indexWhere((item) => item.id == id);
    if (idx == -1) return false;

    final current = list[idx];
    if (current.verificationPin != enteredPin.trim()) {
      return false;
    }

    final updatedSteps = List<CoordinationStep>.from(current.coordinationSteps);
    for (int i = 0; i < updatedSteps.length; i++) {
      updatedSteps[i] = CoordinationStep(
        title: updatedSteps[i].title,
        description: updatedSteps[i].description,
        timestamp: updatedSteps[i].timestamp,
        isCompleted: true,
        isCurrent: i == updatedSteps.length - 1,
      );
    }

    list[idx] = current.copyWith(
      status: DonationStatus.completed,
      sensoryInspected: sensoryPassed,
      coordinationSteps: updatedSteps,
    );
    listingsNotifier.value = list;
    await _persistListings();
    await addKarma(100); // 100 karma on successful food salvage
    return true;
  }

  Future<void> reportIncident({
    required String id,
    required String notes,
  }) async {
    final list = List<DonationListing>.from(listingsNotifier.value);
    final idx = list.indexWhere((item) => item.id == id);
    if (idx != -1) {
      final current = list[idx];
      list[idx] = current.copyWith(
        incidentReported: true,
        incidentNotes: notes,
      );
      listingsNotifier.value = list;
      await _persistListings();
    }
  }

  Future<void> resetToSeed() async {
    _seedInitialListings();
  }
}
