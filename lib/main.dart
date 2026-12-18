import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'models/donation.dart';
import 'portals/donor_portal.dart';
import 'portals/receiver_portal.dart';
import 'services/donation_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DonationRepository.instance.init();
  runApp(const BhojanaApp());
}

// ==========================================
// BHOJANA DESIGN SYSTEM & THEME TOKENS
// ==========================================
class BhojanaColors {
  // AllTrails iOS Design System Palette
  static const Color terracotta = Color(0xFF2C5E3B); // AllTrails Signature Forest Pine Green
  static const Color elayilaGreen = Color(0xFF235330); // Deep Forest Green for Active Elements
  static const Color cream = Color(0xFFF7F9F7); // Clean AllTrails Off-White Canvas
  static const Color charcoal = Color(0xFF111827); // iOS High-Contrast Deep Charcoal Typography
  static const Color sand = Color(0xFFE5E7EB); // iOS Refined Hairline Border Slate
  static const Color cardWhite = Color(0xFFFFFFFF); // Crisp White Card Surface
  static const Color darkSidebar = Color(0xFF1B3B24); // AllTrails Deep Evergreen Sidebar/Header
  static const Color sage = Color(0xFFEBF4EC); // Soft Sage Background for Pills & Badges
  static const Color sageText = Color(0xFF1B4D29); // Dark Sage Text
  static const Color trailAmber = Color(0xFFD97706); // Warm Trail Gold for Ratings & Urgency
}

class BhojanaTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Segoe UI',
      scaffoldBackgroundColor: BhojanaColors.cream,
      primaryColor: BhojanaColors.terracotta,
      colorScheme: const ColorScheme.light(
        primary: BhojanaColors.terracotta,
        secondary: BhojanaColors.elayilaGreen,
        surface: BhojanaColors.cardWhite,
        onPrimary: Colors.white,
        onSurface: BhojanaColors.charcoal,
      ),
      cardTheme: CardThemeData(
        color: BhojanaColors.cardWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: BhojanaColors.sand, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: BhojanaColors.terracotta,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24), // AllTrails Stadium Pill CTA
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 0.2,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: BhojanaColors.terracotta,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}

// ==========================================
// ROOT APP WIDGET
// ==========================================
class BhojanaApp extends StatefulWidget {
  const BhojanaApp({super.key});

  @override
  State<BhojanaApp> createState() => _BhojanaAppState();
}

class _BhojanaAppState extends State<BhojanaApp> {
  bool _isMalayalam = false;
  String _activeRole = 'Donor'; // Default to Commercial Donor (Priority)

  final List<DonationListing> _listings = [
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
      quantityDetails: 'Fresh chicken dum biryani prepared at 1:00 PM, stored in thermal insulated carriers. Zero contamination.',
      prepTime: 'Today, 1:15 PM',
      pickupDeadline: 'Today, 6:45 PM',
      pickupInstructions: 'Direct pickup at service bay rear entrance. Please bring vessel carriers for quick exchange.',
      status: DonationStatus.claimed,
      recipientNgoName: 'Aashraya Care Shelter & Orphanage',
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
      status: DonationStatus.completed,
      recipientNgoName: 'St. Joseph Community Kitchen',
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

  late DonationListing _selectedListing;

  @override
  void initState() {
    super.initState();
    _activeRole = DonationRepository.instance.activeRoleNotifier.value;
    _isMalayalam = DonationRepository.instance.isMalayalamNotifier.value;
    _selectedListing = _listings.first;
  }

  void _addListing(DonationListing item) {
    setState(() {
      _listings.insert(0, item);
      _selectedListing = item;
    });
  }

  void _claimListing(String id, String ngoName, String contactPerson, String phone, String? volunteer) {
    setState(() {
      final index = _listings.indexWhere((l) => l.id == id);
      if (index != -1) {
        _listings[index].status = DonationStatus.claimed;
        _listings[index].recipientNgoName = ngoName;
        _listings[index].recipientContactPerson = contactPerson;
        _listings[index].recipientPhone = phone;
        _listings[index].assignedVolunteerOrDriver = volunteer ?? 'Assigned Volunteer';
        _listings[index].countdownMinutesRemaining = 45;
        _listings[index].coordinationSteps = [
          _listings[index].coordinationSteps[0],
          CoordinationStep(
            title: 'Claimed by $ngoName',
            description: '45-Minute Transit Timer started. Direct communication unlocked.',
            timestamp: 'Just now',
            isCompleted: true,
          ),
          CoordinationStep(
            title: 'Volunteer / Transport En Route',
            description: 'Assigned: ${_listings[index].assignedVolunteerOrDriver}',
            timestamp: 'Active',
            isCompleted: true,
            isCurrent: true,
          ),
          CoordinationStep(
            title: 'Dual Verification PIN Handshake',
            description: 'Sensory check on-site and input donor\'s 4-digit handover PIN',
            timestamp: 'Pending handoff',
            isCompleted: false,
          ),
        ];
        _selectedListing = _listings[index];
      }
    });
  }

  void _completeHandover(String id) {
    setState(() {
      final index = _listings.indexWhere((l) => l.id == id);
      if (index != -1) {
        _listings[index].status = DonationStatus.completed;
        _listings[index].sensoryInspected = true;
        _listings[index].karmaPoints += 50;
        _listings[index].coordinationSteps = [
          ..._listings[index].coordinationSteps.take(2).map((s) => CoordinationStep(
                title: s.title,
                description: s.description,
                timestamp: s.timestamp,
                isCompleted: true,
                isCurrent: false,
              )),
          CoordinationStep(
            title: 'Sensory Quality Inspection Passed',
            description: 'Smell, texture & temperature validated prior to physical receipt',
            timestamp: 'Just now',
            isCompleted: true,
            isCurrent: false,
          ),
          CoordinationStep(
            title: 'Dual PIN Handshake Authenticated',
            description: 'Direct exchange completed successfully. Logged to India National Impact Ledger.',
            timestamp: 'Just now',
            isCompleted: true,
            isCurrent: true,
          ),
        ];
        _selectedListing = _listings[index];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bhojana (ഭോജന)',
      theme: BhojanaTheme.lightTheme,
      home: BhojanaDashboardScreen(
        isMalayalam: _isMalayalam,
        activeRole: _activeRole,
        listings: _listings,
        selectedListing: _selectedListing,
        onSelectListing: (item) => setState(() => _selectedListing = item),
        onAddListing: _addListing,
        onClaimListing: _claimListing,
        onCompleteHandover: _completeHandover,
        onToggleLanguage: () {
          setState(() => _isMalayalam = !_isMalayalam);
          DonationRepository.instance.toggleLanguage();
        },
        onToggleRole: (r) {
          setState(() => _activeRole = r);
          DonationRepository.instance.setActiveRole(r);
        },
      ),
    );
  }
}

// ==========================================
// BHOJANA DASHBOARD SCREEN
// ==========================================
class BhojanaDashboardScreen extends StatefulWidget {
  final bool isMalayalam;
  final String activeRole;
  final List<DonationListing> listings;
  final DonationListing selectedListing;
  final ValueChanged<DonationListing> onSelectListing;
  final ValueChanged<DonationListing> onAddListing;
  final Function(String, String, String, String, String?) onClaimListing;
  final ValueChanged<String> onCompleteHandover;
  final VoidCallback onToggleLanguage;
  final ValueChanged<String> onToggleRole;

  const BhojanaDashboardScreen({
    super.key,
    required this.isMalayalam,
    required this.activeRole,
    required this.listings,
    required this.selectedListing,
    required this.onSelectListing,
    required this.onAddListing,
    required this.onClaimListing,
    required this.onCompleteHandover,
    required this.onToggleLanguage,
    required this.onToggleRole,
  });

  @override
  State<BhojanaDashboardScreen> createState() => _BhojanaDashboardScreenState();
}

class _BhojanaDashboardScreenState extends State<BhojanaDashboardScreen> {
  bool _showWebsiteLanding = true; // Default to public website view so visitors see the landing page first
  late String _currentRole;
  int _activeNav = 0; // 0: Live Feed / Radar, 1: Active Handoffs, 2: Leaderboard & Rewards, 3: Impact Ledger, 4: Verified Receivers, 5: Trust & Safety
  int _leaderboardTabIndex = 0; // 0: Top Donors, 1: Top Receivers & Citizens
  int _userKarmaBalance = 1240; // Bhojana Karma Credits Balance
  String _filterStatus = 'All';
  String _selectedDistrict = 'All India';
  double _maxDistanceFilter = 10.0; // Proximity Radar: 3km, 5km, 10km, 25km (All)
  String _searchQuery = '';
  final ValueNotifier<int> _inspectionVersion = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _currentRole = widget.activeRole;
  }

  @override
  void didUpdateWidget(covariant BhojanaDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeRole != widget.activeRole) {
      _currentRole = widget.activeRole;
    }
  }

  void _switchRole(String newRole) {
    setState(() {
      _currentRole = newRole;
    });
    widget.onToggleRole(newRole);
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              newRole == 'Donor' ? Icons.restaurant : Icons.groups,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                newRole == 'Donor'
                    ? 'Switched to Commercial Donor Portal (Kitchen Lead)'
                    : 'Switched to Community Receiver Portal (Citizen & Volunteer)',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: newRole == 'Donor' ? BhojanaColors.terracotta : BhojanaColors.elayilaGreen,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openDonationForm({required bool isEvent}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BhojanaDonationFormScreen(
          isEvent: isEvent,
          onAddListing: (listing) {
            widget.onAddListing(listing);
            setState(() {
              _activeNav = 0;
            });
          },
        ),
      ),
    );
  }

  void _openProfile() {
    setState(() {
      _activeNav = 5;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1100;

    if (_showWebsiteLanding) {
      return Scaffold(
        backgroundColor: BhojanaColors.cream,
        body: _buildPublicWebsiteLandingView(context, isDesktop),
      );
    }

    // Developer fallback to legacy unified console if explicitly triggered
    if (_activeNav == 99) {
      return _buildLegacyConsole(context, screenWidth >= 850, isDesktop);
    }

    if (_currentRole == 'Donor') {
      return DonorPortal(
        initialTab: _activeNav,
        onSwitchToReceiver: () => _switchRole('Community Receiver'),
        onOpenWebsite: () => setState(() => _showWebsiteLanding = true),
      );
    }

    return ReceiverPortal(
      initialTab: _activeNav,
      onSwitchToDonor: () => _switchRole('Donor'),
      onOpenWebsite: () => setState(() => _showWebsiteLanding = true),
    );
  }

  Widget _buildLegacyConsole(BuildContext context, bool showSidebar, bool isDesktop) {

    final filteredListings = widget.listings.where((d) {
      if (_filterStatus == 'Available' && d.status != DonationStatus.available) return false;
      if (_filterStatus == 'Claimed' && d.status != DonationStatus.claimed) return false;
      if (_filterStatus == 'Completed' && d.status != DonationStatus.completed) return false;
      if (_selectedDistrict != 'All India' && d.district != _selectedDistrict) return false;
      if (_maxDistanceFilter < 900.0 && d.distanceKm > _maxDistanceFilter) return false;
      if (_searchQuery.trim().isNotEmpty) {
        final query = _searchQuery.trim().toLowerCase();
        final matches = d.listingCode.toLowerCase().contains(query) ||
            d.title.toLowerCase().contains(query) ||
            d.donorOrgName.toLowerCase().contains(query) ||
            d.donorAddress.toLowerCase().contains(query) ||
            d.quantityDetails.toLowerCase().contains(query) ||
            (d.recipientNgoName?.toLowerCase().contains(query) ?? false) ||
            d.district.toLowerCase().contains(query) ||
            d.foodCategory.toLowerCase().contains(query) ||
            d.donorType.toLowerCase().contains(query);
        if (!matches) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      drawer: showSidebar ? null : Drawer(child: _buildSidebar(context)),
      body: Row(
        children: [
          if (showSidebar) _buildSidebar(context),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(context, !showSidebar),
                Expanded(
                  child: _buildActivePageContent(isDesktop, filteredListings),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivePageContent(bool isDesktop, List<DonationListing> filteredListings) {
    switch (_activeNav) {
      case 1:
        return _buildActiveConnectionsView();
      case 2:
        return _buildLeaderboardAndRewardsView();
      case 3:
        return _buildImpactLedgerView();
      case 4:
        return _buildVerifiedReceiversRegistryView();
      case 5:
        return _buildTrustAndSafetyView();
      case 0:
      default:
        return isDesktop
            ? _buildDesktopSplitView(filteredListings)
            : _buildMobileTabletView(filteredListings);
    }
  }

  // ------------------------------------------
  // SIDEBAR (Bhojana Design System)
  // ------------------------------------------
  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: 255,
      color: BhojanaColors.darkSidebar,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
          // Bhojana Logo Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: BhojanaColors.terracotta,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: BhojanaColors.terracotta.withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.volunteer_activism, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 5,
                        children: [
                          Text(
                            'Bhojana',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          ),
                          Text(
                            'ഭോജന',
                            style: TextStyle(
                              color: Color(0xFFD1D5DB),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        widget.isMalayalam ? 'സമൃദ്ധി പങ്കുവെക്കാം' : 'Bridging Abundance',
                        style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 11),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3A2418),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: BhojanaColors.terracotta.withValues(alpha: 0.55)),
                        ),
                        child: const Text(
                          'PROTOTYPE · SAMPLE DATA',
                          style: TextStyle(
                            color: Color(0xFFFCA5A5),
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(color: Color(0xFF262C26), height: 1),
          const SizedBox(height: 16),

          // Menu Navigation
          _sidebarItem(0, Icons.radar_outlined, Icons.radar, 'Surplus Radar', '${widget.listings.length}'),
          _sidebarItem(1, Icons.timer_outlined, Icons.timer, 'Active Handoffs', '${widget.listings.where((l) => l.status == DonationStatus.claimed).length}'),
          _sidebarItem(2, Icons.emoji_events_outlined, Icons.emoji_events, 'Leaderboard & Rewards', 'Karma'),
          _sidebarItem(3, Icons.balance_outlined, Icons.balance, 'Impact Ledger', 'India'),
          _sidebarItem(4, Icons.people_outline, Icons.people, 'Verified Receivers', 'Citizens'),
          _sidebarItem(5, Icons.health_and_safety_outlined, Icons.health_and_safety, 'Trust & Safety', 'FSSAI'),

          const SizedBox(height: 12),
          // Switch to Public Website
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: InkWell(
              onTap: () => setState(() => _showWebsiteLanding = true),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: BhojanaColors.elayilaGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: BhojanaColors.elayilaGreen.withValues(alpha: 0.5)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.public, color: Color(0xFF86EFAC), size: 16),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Public Website View',
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 11),
                  ],
                ),
              ),
            ),
          ),

                ],
              ),
            ),
          ),

          // Quick Surplus Post CTA
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: InkWell(
              onTap: () => _openDonationForm(isEvent: false),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: BhojanaColors.terracotta,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: BhojanaColors.terracotta.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Icon(Icons.add_circle_outline, color: Colors.white, size: 18),
                    Text(
                      'Post Surplus (30s)',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Active Role Indicator Footer (Whole tile clickable with clear switch affordance)
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _switchRole(_currentRole == 'Donor' ? 'Community Receiver' : 'Donor'),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E241E),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _currentRole == 'Donor'
                        ? BhojanaColors.terracotta.withValues(alpha: 0.6)
                        : BhojanaColors.elayilaGreen.withValues(alpha: 0.6),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: _currentRole == 'Donor' ? BhojanaColors.terracotta : BhojanaColors.elayilaGreen,
                      child: Icon(
                        _currentRole == 'Donor' ? Icons.restaurant : Icons.groups,
                        size: 17,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 5,
                            runSpacing: 2,
                            children: [
                              Text(
                                _currentRole == 'Donor' ? 'DONOR PORTAL' : 'RECEIVER PORTAL',
                                style: TextStyle(
                                  color: _currentRole == 'Donor' ? const Color(0xFFFCA5A5) : const Color(0xFF86EFAC),
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                decoration: BoxDecoration(
                                  color: Colors.white12,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'TAP TO SWITCH',
                                  style: TextStyle(color: Colors.white70, fontSize: 7, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _currentRole == 'Donor' ? 'Commercial Kitchen Lead' : 'Citizen & Community Receiver',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.swap_horiz, color: Colors.white70, size: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sidebarItem(int index, IconData icon, IconData activeIcon, String title, String? badge) {
    final isSelected = _activeNav == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: InkWell(
        onTap: () {
          setState(() => _activeNav = index);
          final scaffold = Scaffold.maybeOf(context);
          if (scaffold?.isDrawerOpen ?? false) {
            Navigator.of(context).pop();
          }
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF232A23) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: isSelected ? Border.all(color: BhojanaColors.elayilaGreen.withValues(alpha: 0.6)) : null,
          ),
          child: Row(
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                color: isSelected ? BhojanaColors.terracotta : const Color(0xFF9CA3AF),
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFFD1D5DB),
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected ? BhojanaColors.terracotta : const Color(0xFF2E382E),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------
  // TOP BAR
  // ------------------------------------------
  Widget _buildTopBar(BuildContext context, bool showMenuButton) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: BhojanaColors.sand)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 1150;
          final iconOnly = constraints.maxWidth < 720;
          final hideViewSwitcher = constraints.maxWidth < 480;
          return Row(
            children: [
          if (showMenuButton) ...[
            Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.menu, color: BhojanaColors.charcoal),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            const SizedBox(width: 8),
          ],
          // Search Box
          Expanded(
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: BhojanaColors.cream,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: BhojanaColors.sand),
              ),
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: widget.isMalayalam
                      ? 'ലിസ്റ്റിംഗ് കോഡ്, ഭക്ഷണം, ദാതാവ്, വാർഡ് തിരയുക...'
                      : 'Search batch ID, food items, hotel, LSG ward...',
                  hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF94A3B8), size: 18),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // View Switcher Pill: [Website | App Portal]
          if (!hideViewSwitcher) ...[
            Tooltip(
              message: 'Switch between public website and app portal',
              child: Container(
                decoration: BoxDecoration(
                  color: BhojanaColors.cream,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: BhojanaColors.sand),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => setState(() => _showWebsiteLanding = true),
                      borderRadius: BorderRadius.circular(9),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _showWebsiteLanding ? BhojanaColors.terracotta : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.public, size: 14, color: _showWebsiteLanding ? Colors.white : BhojanaColors.charcoal),
                            if (!iconOnly) ...[
                              const SizedBox(width: 5),
                              Text(
                                'Website',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _showWebsiteLanding ? Colors.white : BhojanaColors.charcoal,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => setState(() => _showWebsiteLanding = false),
                      borderRadius: BorderRadius.circular(9),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: !_showWebsiteLanding ? BhojanaColors.elayilaGreen : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.dashboard_customize, size: 14, color: !_showWebsiteLanding ? Colors.white : BhojanaColors.charcoal),
                            if (!iconOnly) ...[
                              const SizedBox(width: 5),
                              Text(
                                'App Portal',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: !_showWebsiteLanding ? Colors.white : BhojanaColors.charcoal,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],

          // Role Switcher Pill: [ 👨‍🍳 Donor | 🤝 Receiver ]
          Container(
            decoration: BoxDecoration(
              color: BhojanaColors.cream,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: BhojanaColors.sand),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () => _switchRole('Donor'),
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _currentRole == 'Donor' ? BhojanaColors.terracotta : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.restaurant,
                          size: 14,
                          color: _currentRole == 'Donor' ? Colors.white : BhojanaColors.charcoal,
                        ),
                        if (!iconOnly) ...[
                          const SizedBox(width: 5),
                          Text(
                            'Donor',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _currentRole == 'Donor' ? Colors.white : BhojanaColors.charcoal,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => _switchRole('Community Receiver'),
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: _currentRole == 'Community Receiver' ? BhojanaColors.elayilaGreen : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.groups,
                          size: 14,
                          color: _currentRole == 'Community Receiver' ? Colors.white : BhojanaColors.charcoal,
                        ),
                        if (!iconOnly) ...[
                          const SizedBox(width: 5),
                          Text(
                            'Receiver',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _currentRole == 'Community Receiver' ? Colors.white : BhojanaColors.charcoal,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // LSG & FSSAI Direct Self-Pickup Trust Pill
          if (!compact) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: BhojanaColors.elayilaGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: BhojanaColors.elayilaGreen.withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.no_crash_outlined, color: BhojanaColors.elayilaGreen, size: 14),
                  SizedBox(width: 6),
                  Text(
                    '🚫 Direct Loading-Bay Pickup Only • Zero Waste',
                    style: TextStyle(color: BhojanaColors.elayilaGreen, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
          ],

          // Bilingual Toggle
          if (iconOnly)
            IconButton(
              tooltip: 'Toggle language (partial demo translation)',
              icon: const Icon(Icons.translate, size: 18, color: BhojanaColors.charcoal),
              onPressed: widget.onToggleLanguage,
            )
          else
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BhojanaColors.sand),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
              icon: const Icon(Icons.translate, size: 15, color: BhojanaColors.charcoal),
              label: Text(
                widget.isMalayalam ? 'Eng' : 'മലയാളം',
                style: const TextStyle(color: BhojanaColors.charcoal, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              onPressed: widget.onToggleLanguage,
            ),
          const SizedBox(width: 10),

          // Profile Avatar Icon
          IconButton(
            tooltip: 'Decentralized KYC & Trust Profile',
            icon: CircleAvatar(
              radius: 18,
              backgroundColor: _activeNav == 5 ? BhojanaColors.terracotta : BhojanaColors.sand,
              child: Icon(
                Icons.account_circle,
                color: _activeNav == 5 ? Colors.white : BhojanaColors.charcoal,
                size: 22,
              ),
            ),
            onPressed: _openProfile,
          ),
            ],
          );
        },
      ),
    );
  }

  // ------------------------------------------
  // DESKTOP SPLIT VIEW (Tab 0)
  // ------------------------------------------
  Widget _buildDesktopSplitView(List<DonationListing> listings) {
    return Row(
      children: [
        // Left Column: Feed & Radar
        SizedBox(
          width: 530,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 20),
            children: [
              _buildModernFeedHeader(),
              const SizedBox(height: 12),
              _buildModernFilterToolbar(listings.length),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Active Surplus Radar',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                  ),
                  Text(
                    '${listings.length} batches nearby',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280), fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (listings.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: BhojanaColors.sand),
                  ),
                  child: const Center(
                    child: Text('No food batches match your geofenced radar filter.', style: TextStyle(color: Colors.grey)),
                  ),
                )
              else
                ...listings.map((item) {
                  final isSelected = item.id == widget.selectedListing.id;
                  return _buildBhojanaListingCard(item, isSelected);
                }),
            ],
          ),
        ),

        const VerticalDivider(width: 1, color: BhojanaColors.sand),

        // Right Column: Direct Coordination & Verification Inspector
        Expanded(
          child: listings.isEmpty
              ? Center(
                  child: Container(
                    margin: const EdgeInsets.all(32),
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: BhojanaColors.sand),
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.filter_alt_off_outlined, size: 48, color: Colors.grey),
                        SizedBox(height: 12),
                        Text('No Batches Match Active Filter', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        SizedBox(height: 6),
                        Text('Adjust search keywords, radius, or dietary filters to inspect listings.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                )
              : _buildBhojanaCoordinationInspector(
                  listings.any((item) => item.id == widget.selectedListing.id)
                      ? widget.selectedListing
                      : listings.first,
                ),
        ),
      ],
    );
  }

  // ------------------------------------------
  // MOBILE / TABLET VIEW (Tab 0)
  // ------------------------------------------
  Widget _buildMobileTabletView(List<DonationListing> listings) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildModernFeedHeader(),
        const SizedBox(height: 12),
        _buildModernFilterToolbar(listings.length),
        const SizedBox(height: 12),
        const Text(
          'Active Surplus Radar',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
        ),
        const SizedBox(height: 8),
        if (listings.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: Text('No active food listings available.')),
          )
        else
          ...listings.map((item) {
            final isSelected = item.id == widget.selectedListing.id;
            return _buildBhojanaListingCard(item, isSelected);
          }),
      ],
    );
  }

  // ------------------------------------------
  // MODERN BHOJANA FEED HEADER
  // ------------------------------------------
  Widget _buildModernFeedHeader() {
    final isDonor = _currentRole == 'Donor';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDonor ? BhojanaColors.terracotta.withValues(alpha: 0.4) : BhojanaColors.sand,
          width: isDonor ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Anti-Delivery / Zero-Waste Protocol Warning Pill
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: const Row(
              children: [
                Icon(Icons.no_crash_outlined, size: 16, color: Color(0xFFDC2626)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '🚫 ZERO-WASTE PROTOCOL: Direct Loading-Bay Self-Pickup Only • Not a food delivery app (No Swiggy/Zomato riders)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF991B1B),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                isDonor ? '👨‍🍳 Donor Kitchen Dispatch' : '🤝 Citizen Surplus Radar',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: BhojanaColors.charcoal,
                  letterSpacing: -0.3,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: isDonor
                      ? BhojanaColors.terracotta.withValues(alpha: 0.12)
                      : const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isDonor
                        ? BhojanaColors.terracotta.withValues(alpha: 0.3)
                        : const Color(0xFFA7F3D0),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      color: isDonor ? BhojanaColors.terracotta : BhojanaColors.elayilaGreen,
                      size: 7,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isDonor ? 'Commercial Donor Station (Priority)' : 'Live Community Radar',
                      style: TextStyle(
                        color: isDonor ? BhojanaColors.terracotta : BhojanaColors.elayilaGreen,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            isDonor
                ? (widget.isMalayalam
                    ? 'ഭക്ഷണ പാഴാക്കൽ തടയാം • അടുക്കളയിൽ നിന്നുള്ള മിച്ച ഭക്ഷണം ലിസ്റ്റ് ചെയ്യൂ'
                    : 'Zero Food Waste Dispatch • Verify Arriving Receivers with Handover PIN')
                : (widget.isMalayalam
                    ? 'സമൃദ്ധി പങ്കുവെക്കാം, വിശപ്പകറ്റാം • നേരിട്ടുള്ള ഭക്ഷണ ഏകോപനം'
                    : 'Decentralized Coordination • Direct Peer Self-Pickup • 1,240 Karma Credits Available'),
            style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 12),
          if (isDonor) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildMiniPill('⚡ 30s Dispatch', BhojanaColors.terracotta),
                _buildMiniPill('📜 80G Tax Deductions', const Color(0xFF0284C7)),
                _buildMiniPill('🏅 FSSAI Green Seal', BhojanaColors.elayilaGreen),
                _buildMiniPill('🛡️ Good Samaritan Immunity', const Color(0xFF7C3AED)),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: BhojanaColors.terracotta,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.flash_on, size: 15),
                  label: const Text('+ Post Surplus Batch (30s)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                  onPressed: () => _openDonationForm(isEvent: false),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: BhojanaColors.charcoal,
                    side: const BorderSide(color: BhojanaColors.sand),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.event_available, size: 15, color: BhojanaColors.elayilaGreen),
                  label: const Text('Event Booking', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                  onPressed: () => _openDonationForm(isEvent: true),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: BhojanaColors.charcoal,
                    side: const BorderSide(color: BhojanaColors.sand),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.receipt_long, size: 15, color: Color(0xFF0284C7)),
                  label: const Text('80G Tax Ledger', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                  onPressed: () {
                    setState(() {
                      _activeNav = 3;
                    });
                  },
                ),
              ],
            ),
          ] else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.stars, size: 16, color: Color(0xFFD97706)),
                  SizedBox(width: 6),
                  Text('1,240 Karma', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF92400E))),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMiniPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  // ------------------------------------------
  // MODERN FILTER & RADAR TOOLBAR
  // ------------------------------------------
  Widget _buildModernFilterToolbar(int listingsCount) {
    final available = widget.listings.where((d) => d.status == DonationStatus.available).length;
    final totalServings = widget.listings.fold<int>(0, (s, i) => s + i.servings);
    final statusTabs = ['All', 'Available', 'Claimed', 'Completed'];
    final distances = [3.0, 5.0, 10.0, 25.0, 999.0];
    final districts = ['All India', 'Delhi NCR', 'Mumbai', 'Bengaluru', 'Kochi', 'Thiruvananthapuram', 'Thrissur', 'Kozhikode'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BhojanaColors.sand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: statusTabs.map((t) {
                      final isSelected = _filterStatus == t;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          onTap: () => setState(() => _filterStatus = t),
                          borderRadius: BorderRadius.circular(8),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: isSelected ? BhojanaColors.charcoal : BhojanaColors.cream,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              t,
                              style: TextStyle(
                                color: isSelected ? Colors.white : const Color(0xFF4B5563),
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$available ready • $totalServings meals',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: BhojanaColors.elayilaGreen,
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: 1, color: BhojanaColors.sand),
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 2,
            runSpacing: 4,
            children: [
              const Icon(Icons.near_me_outlined, size: 14, color: BhojanaColors.terracotta),
              const SizedBox(width: 4),
              const Text('Radius:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal)),
              const SizedBox(width: 6),
              ...distances.map((dist) {
                final isSel = _maxDistanceFilter == dist;
                final label = dist >= 900 ? 'All' : '${dist.toInt()}km';
                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: InkWell(
                    onTap: () => setState(() => _maxDistanceFilter = dist),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: isSel ? BhojanaColors.terracotta.withValues(alpha: 0.12) : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isSel ? BhojanaColors.terracotta : BhojanaColors.sand,
                          width: isSel ? 1.2 : 0.8,
                        ),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                          color: isSel ? BhojanaColors.terracotta : const Color(0xFF4B5563),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: BhojanaColors.cream,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: BhojanaColors.sand),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedDistrict,
                    isDense: true,
                    icon: const Icon(Icons.arrow_drop_down, size: 14, color: BhojanaColors.charcoal),
                    style: const TextStyle(fontSize: 10, color: BhojanaColors.charcoal, fontWeight: FontWeight.bold),
                    items: districts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedDistrict = val);
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------
  // BHOJANA SURPLUS LISTING CARD
  // ------------------------------------------
  Widget _buildBhojanaListingCard(DonationListing item, bool isSelected) {
    Color statusBg;
    Color statusColor;
    String statusLabel;

    switch (item.status) {
      case DonationStatus.available:
        statusBg = const Color(0xFFECFDF5);
        statusColor = BhojanaColors.elayilaGreen;
        statusLabel = 'Radar Active / Unclaimed';
        break;
      case DonationStatus.claimed:
        statusBg = const Color(0xFFFEF3C7);
        statusColor = const Color(0xFFB45309);
        statusLabel = 'Claimed (Transit Timer Active)';
        break;
      case DonationStatus.completed:
        statusBg = const Color(0xFFF1F5F9);
        statusColor = const Color(0xFF64748B);
        statusLabel = 'PIN Authenticated';
        break;
      case DonationStatus.cancelled:
        statusBg = const Color(0xFFFEE2E2);
        statusColor = const Color(0xFFDC2626);
        statusLabel = 'Cancelled / Released';
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          widget.onSelectListing(item);
          final screenWidth = MediaQuery.of(context).size.width;
          if (screenWidth < 1100) {
            _showMobileInspectorModal(context, item);
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? BhojanaColors.terracotta : BhojanaColors.sand,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: BhojanaColors.terracotta.withValues(alpha: 0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Code + Proximity Distance + Status Pill
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        item.listingCode,
                        style: const TextStyle(
                          fontFamily: 'Courier',
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: BhojanaColors.cream,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: BhojanaColors.sand),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.near_me, size: 10, color: BhojanaColors.terracotta),
                            const SizedBox(width: 3),
                            Text(
                              '${item.distanceKm} km away',
                              style: const TextStyle(color: BhojanaColors.charcoal, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Title and Category Tag
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: item.dietaryType == DietaryType.veg
                          ? const Color(0xFFE8F5E9)
                          : item.dietaryType == DietaryType.nonVeg
                              ? const Color(0xFFFFEBEE)
                              : const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: item.dietaryType == DietaryType.veg
                            ? Colors.green
                            : item.dietaryType == DietaryType.nonVeg
                                ? Colors.red
                                : Colors.orange,
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      item.foodCategory.toUpperCase(),
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: item.dietaryType == DietaryType.veg
                            ? Colors.green.shade800
                            : item.dietaryType == DietaryType.nonVeg
                                ? Colors.red.shade800
                                : Colors.orange.shade900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: BhojanaColors.charcoal),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Donor & Ward Area
              Row(
                children: [
                  const Icon(Icons.storefront_outlined, size: 15, color: BhojanaColors.terracotta),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${item.donorOrgName} • ${item.donorAddress}',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF4B5563)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Footer: Servings & Transit Timer Countdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: BhojanaColors.cream,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 5,
                      runSpacing: 2,
                      children: [
                        const Icon(Icons.alarm, size: 13, color: Color(0xFFD97706)),
                        Text(
                          item.status == DonationStatus.claimed
                          ? 'Transit Grace: ${item.countdownMinutesRemaining} mins (sample)'
                              : 'Collect by: ${item.pickupDeadline}',
                          style: TextStyle(
                            fontSize: 11,
                            color: item.status == DonationStatus.claimed ? const Color(0xFFD97706) : const Color(0xFF78350F),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${item.servings} Portions',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMobileInspectorModal(BuildContext context, DonationListing item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: BhojanaColors.cream,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => FractionallySizedBox(
        heightFactor: 0.9,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Bhojana Coordination & PIN Exchange', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: _inspectionVersion,
                builder: (modalCtx, version, _) {
                  final liveItem = widget.listings.firstWhere(
                    (l) => l.id == item.id,
                    orElse: () => item,
                  );
                  return _buildBhojanaCoordinationInspector(liveItem);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------
  // RIGHT PANEL: BHOJANA COORDINATION INSPECTOR
  // ------------------------------------------
  Widget _buildBhojanaCoordinationInspector(DonationListing item) {
    final isAvailable = item.status == DonationStatus.available;
    final isClaimed = item.status == DonationStatus.claimed;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // 1. Batch Details & Quality Seal Card
        _buildInspectorBatchOverviewCard(item),
        const SizedBox(height: 14),

        // 2. Direct Peer Coordination & Self-Pickup Card
        _buildInspectorContactBridgeCard(item),
        const SizedBox(height: 14),

        // 3. Handover Stepper, Transit Countdown & Actions
        _buildInspectorExecutionCard(item, isAvailable, isClaimed),
      ],
    );
  }

  Widget _buildInspectorBatchOverviewCard(DonationListing item) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BhojanaColors.sand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: BhojanaColors.cream,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: BhojanaColors.sand),
                    ),
                    child: Text(
                      item.listingCode,
                      style: const TextStyle(
                        fontFamily: 'Courier',
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: BhojanaColors.charcoal,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: item.dietaryType == DietaryType.veg
                          ? const Color(0xFFE8F5E9)
                          : item.dietaryType == DietaryType.nonVeg
                              ? const Color(0xFFFFEBEE)
                              : const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      item.foodCategory.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: item.dietaryType == DietaryType.veg
                            ? Colors.green.shade800
                            : item.dietaryType == DietaryType.nonVeg
                                ? Colors.red.shade800
                                : Colors.orange.shade900,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified, size: 12, color: BhojanaColors.elayilaGreen),
                    SizedBox(width: 4),
                    Text(
                      'Quality Pact Signed',
                      style: TextStyle(color: BhojanaColors.elayilaGreen, fontWeight: FontWeight.bold, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
          ),
          const SizedBox(height: 4),
          Text(
            '${item.servings} Portions • Prep: ${item.prepTime} • Cutoff: ${item.pickupDeadline}',
            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 10),
          Text(
            item.quantityDetails,
            style: const TextStyle(fontSize: 12, color: Color(0xFF374151), height: 1.35),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: BhojanaColors.cream,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Icon(Icons.handshake_outlined, size: 15, color: BhojanaColors.elayilaGreen),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Decentralized Protocol: Direct self-pickup & 4-digit PIN verification between local peers.',
                    style: TextStyle(fontSize: 11, color: BhojanaColors.charcoal),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInspectorContactBridgeCard(DonationListing item) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BhojanaColors.sand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              const Text(
                'Direct Coordination Bridge',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: BhojanaColors.charcoal),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: BhojanaColors.cream,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: BhojanaColors.sand),
                ),
                child: Text(
                  item.donorType,
                  style: const TextStyle(fontSize: 10, color: BhojanaColors.charcoal, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: BhojanaColors.terracotta.withValues(alpha: 0.12),
                child: const Icon(Icons.person, color: BhojanaColors.terracotta, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.donorContactPerson,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: BhojanaColors.charcoal),
                    ),
                    Text(
                      item.donorOrgName,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: BhojanaColors.terracotta,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.phone_in_talk, size: 14),
                  label: Text(
                    'Call (${item.donorPhone})',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Demo only: would call ${item.donorContactPerson} at ${item.donorPhone} (no call placed).'),
                        backgroundColor: BhojanaColors.terracotta,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: BhojanaColors.elayilaGreen,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline, size: 14),
                  label: const Text('WhatsApp', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Demo only: would open WhatsApp with ${item.donorOrgName} (no chat opened).'),
                        backgroundColor: BhojanaColors.elayilaGreen,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: BhojanaColors.sand),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on, size: 16, color: BhojanaColors.terracotta),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Self-Pickup Location (${item.distanceKm} km away):',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: BhojanaColors.charcoal),
                    ),
                    const SizedBox(height: 2),
                    Text(item.donorAddress, style: const TextStyle(fontSize: 11, color: Color(0xFF4B5563))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: BhojanaColors.cream,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: BhojanaColors.sand),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.inventory_2_outlined, size: 15, color: BhojanaColors.terracotta),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Packaging & Vessel Guidelines:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: BhojanaColors.charcoal)),
                      const SizedBox(height: 1),
                      Text(item.pickupInstructions, style: const TextStyle(fontSize: 11, color: Color(0xFF4B5563))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: const Row(
              children: [
                Icon(Icons.no_crash_outlined, size: 14, color: Color(0xFFDC2626)),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Direct loading-bay self-pickup only • Not a delivery app (No Swiggy/Zomato riders)',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF991B1B)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInspectorExecutionCard(DonationListing item, bool isAvailable, bool isClaimed) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BhojanaColors.sand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isClaimed) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.timer, color: Color(0xFFD97706), size: 16),
                          SizedBox(width: 6),
                          Text(
                            'Strict 45-Min Transit Countdown',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF92400E)),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD97706),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${item.countdownMinutesRemaining} min snapshot',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const LinearProgressIndicator(
                    value: 0.75,
                    backgroundColor: Color(0xFFFDE68A),
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFD97706)),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Dual Verification PIN:', style: TextStyle(fontSize: 10, color: Color(0xFF78350F), fontWeight: FontWeight.w600)),
                          Text(
                            _currentRole == 'Donor' ? 'PIN: #${item.verificationPin}' : 'PIN: Shown upon physical arrival',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: BhojanaColors.charcoal, letterSpacing: 1.5),
                          ),
                        ],
                      ),
                      if (_currentRole != 'Donor')
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: BhojanaColors.terracotta,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          icon: const Icon(Icons.key, size: 13),
                          label: const Text('Input PIN', style: TextStyle(fontSize: 10)),
                          onPressed: () => _showPinVerificationDialog(context, item),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (item.recipientNgoName != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: BhojanaColors.elayilaGreen.withValues(alpha: 0.12),
                    child: const Icon(Icons.shield, color: BhojanaColors.elayilaGreen, size: 16),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.recipientNgoName!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: BhojanaColors.charcoal)),
                        Text('Lead: ${item.recipientContactPerson ?? "Staff"} • ${item.ngoDarpanId != null && item.ngoDarpanId!.isNotEmpty ? "Darpan: ${item.ngoDarpanId}" : "Citizen / Independent Receiver"}', style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280))),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text('Driver', style: TextStyle(fontSize: 10)),
                    onPressed: () => _showAssignDriverDialog(context, item),
                  ),
                ],
              ),
            ],
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(height: 1, color: BhojanaColors.sand),
            ),
          ],
          const Text(
            'Dual Verification Operational Flow',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: BhojanaColors.charcoal),
          ),
          const SizedBox(height: 12),
          ...item.coordinationSteps.map((step) => _buildCoordinationStepItem(step)),
          const SizedBox(height: 14),
          if (isAvailable) ...[
            if (_currentRole == 'Donor') ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline, color: BhojanaColors.elayilaGreen, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your Surplus Batch is Live on Radar',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: BhojanaColors.elayilaGreen),
                          ),
                          Text(
                            'Verification PIN #${item.verificationPin} will activate once a nearby receiver locks in.',
                            style: const TextStyle(fontSize: 10, color: Color(0xFF4B5563)),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: BhojanaColors.terracotta,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(Icons.add, size: 14),
                      label: const Text('Post Another', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      onPressed: () => _openDonationForm(isEvent: false),
                    ),
                  ],
                ),
              ),
            ] else ...[
              BhojanaHoldToConfirmButton(
                label: 'Hold to Claim (Lock for 45 Mins)',
                onConfirmed: () => _showClaimDialog(context, item),
              ),
            ],
          ] else if (isClaimed) ...[
            if (_currentRole == 'Donor') ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified_user, color: Color(0xFFD97706), size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Release Token: PIN #${item.verificationPin}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF92400E)),
                              ),
                              const Text(
                                'Give this 4-digit PIN to the receiver after sensory inspection to confirm handover.',
                                style: TextStyle(fontSize: 10.5, color: Color(0xFF78350F)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: BhojanaColors.elayilaGreen.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: BhojanaColors.elayilaGreen.withValues(alpha: 0.3)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.hourglass_top, size: 16, color: BhojanaColors.elayilaGreen),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Awaiting Receiver Verification: Hand over food only after receiver completes sensory check and enters your PIN.',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: BhojanaColors.charcoal),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: BhojanaColors.elayilaGreen,
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.key, size: 18),
                label: const Text('Sensory Inspection & Enter PIN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                onPressed: () => _showPinVerificationDialog(context, item),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildCoordinationStepItem(CoordinationStep step) {
    Color iconColor;
    Color iconBg;
    IconData iconData;

    if (step.isCompleted) {
      iconColor = BhojanaColors.elayilaGreen;
      iconBg = const Color(0xFFECFDF5);
      iconData = Icons.check;
    } else if (step.isCurrent) {
      iconColor = BhojanaColors.terracotta;
      iconBg = BhojanaColors.terracotta.withValues(alpha: 0.12);
      iconData = Icons.arrow_forward;
    } else {
      iconColor = const Color(0xFF9CA3AF);
      iconBg = BhojanaColors.cream;
      iconData = Icons.circle_outlined;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: iconBg,
            child: Icon(iconData, size: 13, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: TextStyle(
                    fontWeight: step.isCurrent || step.isCompleted ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                    color: BhojanaColors.charcoal,
                  ),
                ),
                Text(
                  step.description,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                ),
              ],
            ),
          ),
          Text(
            step.timestamp,
            style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
          ),
        ],
      ),
    );
  }

  void _showClaimDialog(BuildContext context, DonationListing item) {
    final recipientNameCtrl = TextEditingController(text: 'Anish Kumar (Community Volunteer)');
    final contactPersonCtrl = TextEditingController(text: 'Anish Kumar');
    final phoneCtrl = TextEditingController(text: '+91 98461 44552');
    final driverCtrl = TextEditingController(text: 'Auto Carrier #KL-07-BW-2144');
    String? claimError;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Lock Claim: ${item.listingCode}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('You are claiming ${item.title} (${item.servings} Portions).'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.timer, color: Color(0xFFD97706), size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Claim triggers a strict 45-minute departure countdown. If transit is not confirmed, batch auto-releases to nearby peers.',
                          style: TextStyle(fontSize: 11, color: Color(0xFF92400E)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Recipient / Citizen / Shelter / Volunteer Name:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 6),
                TextField(
                  controller: recipientNameCtrl,
                  decoration: InputDecoration(
                    hintText: 'e.g. Family Name, Citizen Name, Volunteer, or Shelter',
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),
                const Text('Coordinator / Receiver Phone:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: contactPersonCtrl,
                        decoration: InputDecoration(
                          hintText: 'Contact Name',
                          isDense: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: phoneCtrl,
                        decoration: InputDecoration(
                          hintText: '10-digit Phone',
                          isDense: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text('Optional Vehicle / Self-Pickup Note:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 6),
                TextField(
                  controller: driverCtrl,
                  decoration: InputDecoration(
                    hintText: 'e.g. Scooter / Auto #KL-07-BW-2144 / Foot Walking',
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                if (claimError != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.error_outline, size: 15, color: Color(0xFFB91C1C)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          claimError!,
                          style: const TextStyle(fontSize: 11.5, color: Color(0xFFB91C1C), fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: BhojanaColors.terracotta),
              onPressed: () {
                final rName = recipientNameCtrl.text.trim();
                final cPerson = contactPersonCtrl.text.trim();
                final phone = phoneCtrl.text.trim();
                if (rName.isEmpty) {
                  setDialogState(() => claimError = 'Recipient / Organization name is required.');
                  return;
                }
                if (cPerson.isEmpty) {
                  setDialogState(() => claimError = 'Contact person name is required.');
                  return;
                }
                if (phone.length < 10) {
                  setDialogState(() => claimError = 'Please enter a valid 10-digit phone number.');
                  return;
                }
                widget.onClaimListing(
                  item.id,
                  rName,
                  cPerson,
                  phone,
                  driverCtrl.text.trim().isEmpty ? null : driverCtrl.text.trim(),
                );
                _inspectionVersion.value++;
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: BhojanaColors.elayilaGreen,
                    content: Text('Claim locked with 45-min timer. +50 Karma credits pending handover.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Lock Claim & Start Timer'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPinVerificationDialog(BuildContext context, DonationListing item) {
    final pinCtrl = TextEditingController();
    bool smellChecked = false;
    bool textureChecked = false;
    bool tempChecked = false;
    String? pinError;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Dual PIN Exchange: ${item.listingCode}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Step 1: As-Is Sensory Quality Inspection', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: BhojanaColors.charcoal)),
                const SizedBox(height: 6),
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: smellChecked,
                  title: const Text('Aroma / Smell check passed (fresh, no sourness)', style: TextStyle(fontSize: 12)),
                  onChanged: (v) => setDialogState(() => smellChecked = v ?? false),
                ),
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: textureChecked,
                  title: const Text('Visual / Texture inspection verified safe', style: TextStyle(fontSize: 12)),
                  onChanged: (v) => setDialogState(() => textureChecked = v ?? false),
                ),
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: tempChecked,
                  title: const Text('Temperature within safe thermal range', style: TextStyle(fontSize: 12)),
                  onChanged: (v) => setDialogState(() => tempChecked = v ?? false),
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                const Text('Step 2: Input 4-Digit Handover Token', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: BhojanaColors.charcoal)),
                const SizedBox(height: 6),
                const Text(
                  'Ask the donor for their 4-digit Handover PIN once physical sensory inspection is complete.',
                  style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: pinCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  onChanged: (_) {
                    if (pinError != null) {
                      setDialogState(() => pinError = null);
                    }
                  },
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 8),
                  decoration: InputDecoration(
                    hintText: 'PIN',
                    counterText: '',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                if (pinError != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.error_outline, size: 15, color: Color(0xFFB91C1C)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          pinError!,
                          style: const TextStyle(fontSize: 11.5, color: Color(0xFFB91C1C), fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: BhojanaColors.elayilaGreen),
              onPressed: () {
                if (!smellChecked || !textureChecked || !tempChecked) {
                  setDialogState(() => pinError = 'All 3 sensory quality checks (Aroma, Texture, Temperature) must pass before PIN authentication.');
                  return;
                }
                final enteredPin = pinCtrl.text.trim();
                if (!RegExp(r'^\d{4}$').hasMatch(enteredPin)) {
                  setDialogState(() => pinError = 'Enter the 4-digit handover token.');
                  return;
                }
                if (enteredPin != item.verificationPin) {
                  setDialogState(() => pinError = 'That token does not match this batch. Check with the donor and try again.');
                  return;
                }
                widget.onCompleteHandover(item.id);
                _inspectionVersion.value++;
                setState(() {
                  _userKarmaBalance += 50;
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: BhojanaColors.elayilaGreen,
                    content: Text('PIN handshake authenticated! +50 Karma credits earned.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('Authenticate Handover'),
            ),
          ],
        ),
      ),
    ).whenComplete(pinCtrl.dispose);
  }

  void _showAssignDriverDialog(BuildContext context, DonationListing item) {
    final driverCtrl = TextEditingController(text: item.assignedVolunteerOrDriver ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delegate Volunteer or Auto Driver'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Assign a trusted volunteer or local auto-rickshaw driver to collect this batch. Temporary contact access will be granted to this delegate.', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 12),
            TextField(
              controller: driverCtrl,
              decoration: InputDecoration(
                labelText: 'Driver / Volunteer Name & Vehicle No.',
                hintText: 'e.g. Manoj Kumar (Auto #KL-07-BW-2144)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: BhojanaColors.terracotta),
            onPressed: () {
              setState(() {
                item.assignedVolunteerOrDriver = driverCtrl.text.trim();
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Delegate updated to ${driverCtrl.text.trim()}')),
              );
            },
            child: const Text('Save Delegate'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 1: ACTIVE CONNECTIONS & TRANSIT TIMERS
  // ==========================================
  Widget _buildActiveConnectionsView() {
    final activeListings = widget.listings.where((l) => l.status == DonationStatus.claimed).toList();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          children: [
            const Text(
              'Active Handoffs & Transit Timers',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: BhojanaColors.charcoal),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: BhojanaColors.terracotta.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${activeListings.length} In Transit',
                style: const TextStyle(color: BhojanaColors.terracotta, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Batches currently locked for pickup under the strict 45-minute departure countdown.',
          style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 20),
        if (activeListings.isEmpty)
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: BhojanaColors.sand),
            ),
            child: const Center(
              child: Text('No active transit handoffs. Claim an available batch from the Radar feed to begin.'),
            ),
          )
        else
          ...activeListings.map((item) => Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: BhojanaColors.terracotta.withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(item.listingCode, style: const TextStyle(fontFamily: 'Courier', fontWeight: FontWeight.bold, color: BhojanaColors.terracotta)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('Timer: ${item.countdownMinutesRemaining} min snapshot', style: const TextStyle(color: Color(0xFFD97706), fontWeight: FontWeight.bold, fontSize: 11)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: BhojanaColors.charcoal)),
                    const SizedBox(height: 4),
                    Text('Donor: ${item.donorOrgName} (${item.donorContactPerson}) • ${item.servings} Portions', style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                    Text('Claimed By: ${item.recipientNgoName ?? "Shelter"} • Delegate: ${item.assignedVolunteerOrDriver ?? "Direct Pickup"}', style: const TextStyle(fontSize: 12, color: BhojanaColors.elayilaGreen, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: BhojanaColors.terracotta),
                          icon: const Icon(Icons.phone, size: 14),
                          label: Text('Call (${item.donorPhone})'),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Demo only: would call ${item.donorPhone} (no call placed).')));
                          },
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.key, size: 14),
                          label: const Text('Input 4-Digit PIN Handshake'),
                          onPressed: () => _showPinVerificationDialog(context, item),
                        ),
                      ],
                    ),
                  ],
                ),
              )),
      ],
    );
  }

  // ==========================================
  // TAB 2: LEADERBOARD & REWARDS CATALOG
  // ==========================================
  Widget _buildLeaderboardAndRewardsView() {
    final topDonors = [
      LeaderboardEntry(
        rank: 1,
        name: 'Grand Hyatt Kochi Bolgatty',
        role: 'Hotel / Convention Anchor',
        location: 'Bolgatty Island, Ernakulam',
        mealsSalvaged: 1420,
        karmaScore: 4850,
        badge: 'സ്വർണ്ണ ദാതാവ് (Gold Hero)',
        verifiedStatus: 'FSSAI Zero-Waste Green Seal',
      ),
      LeaderboardEntry(
        rank: 2,
        name: 'Paragon Restaurant Kozhikode',
        role: 'Heritage Dining Lead',
        location: 'Mavoor Road, Kozhikode',
        mealsSalvaged: 1180,
        karmaScore: 3920,
        badge: 'രജത ദാതാവ് (Silver Hero)',
        verifiedStatus: 'KHRA Quality Anchor',
      ),
      LeaderboardEntry(
        rank: 3,
        name: 'Malabar Palace Dining',
        role: 'Commercial Kitchen',
        location: 'Swaraj Round South, Thrissur',
        mealsSalvaged: 940,
        karmaScore: 3100,
        badge: 'വെങ്കല ദാതാവ് (Bronze Hero)',
        verifiedStatus: 'LSG Municipal Certified',
      ),
      LeaderboardEntry(
        rank: 4,
        name: 'Gokulam Convention Center',
        role: 'Wedding & Event Caterer',
        location: 'Aluva, Ernakulam',
        mealsSalvaged: 820,
        karmaScore: 2750,
        badge: 'ഹരിത പങ്കാളി (Green Partner)',
        verifiedStatus: 'Pre-Listing Verified',
      ),
      LeaderboardEntry(
        rank: 5,
        name: 'Lulu Hypermarket Fresh Deli',
        role: 'Retail Food Bank',
        location: 'Edappally, Kochi',
        mealsSalvaged: 760,
        karmaScore: 2400,
        badge: 'ഹരിത പങ്കാളി (Green Partner)',
        verifiedStatus: 'Daily Audit Passed',
      ),
    ];

    final topReceivers = [
      LeaderboardEntry(
        rank: 1,
        name: 'Anish Kumar & Auto Drivers Union',
        role: 'Community Volunteer Transport',
        location: 'Kakkanad Ward #32, Ernakulam',
        mealsSalvaged: 34,
        karmaScore: 3450,
        badge: 'ഹരിത കർമ്മനായകൻ (Gold Salvager)',
        verifiedStatus: 'LSG Disaster Volunteer ID',
      ),
      LeaderboardEntry(
        rank: 2,
        name: 'Aashraya Care Shelter & Orphanage',
        role: 'Destitute Shelter & Kitchen',
        location: 'Thrikkakara Ward #18, Kochi',
        mealsSalvaged: 28,
        karmaScore: 2980,
        badge: 'രജത സേവകൻ (Silver Caregiver)',
        verifiedStatus: 'NGO Darpan #KL-EKM-2023-8821',
      ),
      LeaderboardEntry(
        rank: 3,
        name: 'Priya Nair & Ward #12 Citizen Squad',
        role: 'Kudumbashree Family Network',
        location: 'Kaloor, Ernakulam',
        mealsSalvaged: 24,
        karmaScore: 2520,
        badge: 'വെങ്കല വീരൻ (Bronze Squad)',
        verifiedStatus: 'Kudumbashree CDS Verified',
      ),
      LeaderboardEntry(
        rank: 4,
        name: 'St. Joseph Community Kitchen',
        role: 'Registered Hunger Relief',
        location: 'Swaraj Round North, Thrissur',
        mealsSalvaged: 21,
        karmaScore: 2210,
        badge: 'സജീവ സേവകൻ (Community Hero)',
        verifiedStatus: 'NGO Darpan #KL-TSR-2021-4401',
      ),
      LeaderboardEntry(
        rank: 5,
        name: 'Cochin Univ Students Relief Cell',
        role: 'Student Volunteers & Youth Relief',
        location: 'Kalamassery Ward #21, Kochi',
        mealsSalvaged: 19,
        karmaScore: 1950,
        badge: 'സജീവ സേവകൻ (Youth Force)',
        verifiedStatus: 'CUSAT Student Welfare Cell',
      ),
    ];

    final rewards = [
      KarmaReward(
        id: 'r1',
        title: '15% Partner Dining & Bakery Voucher',
        provider: 'Federation of Hotel & Restaurant Associations of India (FHRAI)',
        description: 'Redeemable across partner restaurants, bakeries, and cafes in major Indian cities.',
        pointsCost: 300,
        iconName: 'restaurant',
        category: 'Dining Discount',
      ),
      KarmaReward(
        id: 'r2',
        title: 'FSSAI Zero-Waste Green Seal (Storefront)',
        provider: 'Food Safety and Standards Authority of India (FSSAI)',
        description: 'Official digital verified badge for app profiles and physical window decal certifying zero-waste surplus diversion.',
        pointsCost: 1000,
        iconName: 'verified',
        category: 'FSSAI Seal',
      ),
      KarmaReward(
        id: 'r3',
        title: '80G Tax Exemption Impact Statement',
        provider: 'Bhojana Decentralized Relief Trust (India)',
        description: 'Digitally signed tax impact certificate declaring market valuation of meals donated for financial audit & 80G benefit.',
        pointsCost: 500,
        iconName: 'description',
        category: 'Tax Benefit',
      ),
      KarmaReward(
        id: 'r4',
        title: 'India Civic Ward Hero Commendation',
        provider: 'Ministry of Housing and Urban Affairs & Municipal Corporations',
        description: 'Official civic honor certificate signed by Municipal Ward Councillor recognizing active surplus food salvaging.',
        pointsCost: 400,
        iconName: 'military_tech',
        category: 'Ward Recognition',
      ),
      KarmaReward(
        id: 'r5',
        title: '5kg Organic Soil & Bio-Compost Bag',
        provider: 'Swachh Bharat Clean India Mission & Composting Hubs',
        description: 'Collect a complimentary 5kg nutrient-rich bio-compost bag from your local ward agricultural center for home gardens.',
        pointsCost: 200,
        iconName: 'eco',
        category: 'Eco Compost',
      ),
      KarmaReward(
        id: 'r6',
        title: 'Community Grocery Mart Coupon (₹250)',
        provider: 'National Cooperative Consumers Federation (NCCF)',
        description: 'Direct discount on rice, lentils, and daily groceries at authorized government fair-price stores across all Indian districts.',
        pointsCost: 600,
        iconName: 'shopping_bag',
        category: 'Grocery Voucher',
      ),
    ];

    IconData getRewardIcon(String iconName) {
      switch (iconName) {
        case 'restaurant':
          return Icons.restaurant;
        case 'verified':
          return Icons.verified;
        case 'description':
          return Icons.description;
        case 'military_tech':
          return Icons.military_tech;
        case 'eco':
          return Icons.eco;
        case 'shopping_bag':
        default:
          return Icons.shopping_bag;
      }
    }

    final activeLeaderboard = _leaderboardTabIndex == 0 ? topDonors : topReceivers;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        // 1. Header
        const Text(
          'Bhojana Karma Credits & Community Leaderboard',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: BhojanaColors.charcoal),
        ),
        const SizedBox(height: 6),
        const Text(
          'Earn Karma credits for punctual pickups, verified handoffs, and zero food waste. Redeem for dining discounts, tax impact certificates, and LSG honors.',
          style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 20),

        // 2. Karma Credits Wallet Card
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF141814), Color(0xFF1E281E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: BhojanaColors.elayilaGreen.withValues(alpha: 0.5)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.workspace_premium, color: Color(0xFFFBBF24), size: 20),
                      SizedBox(width: 8),
                      Text(
                        'YOUR BHOJANA KARMA BALANCE',
                        style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.8),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: BhojanaColors.elayilaGreen.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF34D399)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.eco, color: Color(0xFF34D399), size: 12),
                        SizedBox(width: 4),
                        Text(
                          'Level 4: ഹരിത കർമ്മവീരൻ (Green Hero)',
                          style: TextStyle(color: Color(0xFF34D399), fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$_userKarmaBalance',
                    style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Karma Credits',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFFD1D5DB)),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: BhojanaColors.terracotta,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.redeem, size: 14),
                    label: const Text('Redeem Rewards', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Scroll below to browse and claim eligible partner dining discounts, tax statements, and green certificates.'),
                          backgroundColor: BhojanaColors.elayilaGreen,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: Color(0xFF2E382E), height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  _karmaMiniStat('+240', 'Earned this Month', Icons.arrow_upward, const Color(0xFF34D399)),
                  const SizedBox(width: 14),
                  _karmaMiniStat('18 Batches', 'Salvaged & Handed Over', Icons.restaurant, const Color(0xFFFBBF24)),
                  const SizedBox(width: 14),
                  _karmaMiniStat('100%', '45-Min Punctuality', Icons.timer, const Color(0xFF60A5FA)),
                  const SizedBox(width: 14),
                  _karmaMiniStat('Zero Waste', 'Penalty Ratio', Icons.shield, const Color(0xFFA78BFA)),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E241E),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF2E382E)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Color(0xFF9CA3AF), size: 14),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Rules: +100 Karma per surplus batch donated • +50 Karma per punctual claim & PIN handshake • +25 Karma for sensory inspection confirmation.',
                        style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 10.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        // 3. Leaderboard Controls & Toggle
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'India Municipal Leaderboard',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                ),
                Text(
                  _leaderboardTabIndex == 0 ? 'Monthly rankings of top commercial surplus donors' : 'Monthly rankings of top receivers, citizen squads & volunteers',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                ),
              ],
            ),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(
                  value: 0,
                  icon: Icon(Icons.storefront, size: 14),
                  label: Text('Top Donors (ദാതാക്കൾ)'),
                ),
                ButtonSegment(
                  value: 1,
                  icon: Icon(Icons.volunteer_activism, size: 14),
                  label: Text('Top Receivers (സ്വീകർത്താക്കൾ)'),
                ),
              ],
              selected: {_leaderboardTabIndex},
              onSelectionChanged: (val) {
                setState(() => _leaderboardTabIndex = val.first);
              },
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Leaderboard List
        ...activeLeaderboard.map((entry) {
          final isTop1 = entry.rank == 1;
          final isTop2 = entry.rank == 2;
          final isTop3 = entry.rank == 3;

          Color rankBadgeColor = isTop1
              ? const Color(0xFFF59E0B)
              : isTop2
                  ? const Color(0xFF9CA3AF)
                  : isTop3
                      ? const Color(0xFFB45309)
                      : BhojanaColors.charcoal;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isTop1
                    ? const Color(0xFFFDE68A)
                    : isTop2
                        ? const Color(0xFFE5E7EB)
                        : isTop3
                            ? const Color(0xFFFED7AA)
                            : BhojanaColors.sand,
                width: isTop1 ? 1.5 : 1,
              ),
              boxShadow: [
                if (isTop1)
                  BoxShadow(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
              ],
            ),
            child: Row(
              children: [
                // Rank Avatar
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: rankBadgeColor.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '#${entry.rank}',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        color: rankBadgeColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Title and details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              entry.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: BhojanaColors.charcoal),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              entry.verifiedStatus,
                              style: const TextStyle(color: BhojanaColors.elayilaGreen, fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${entry.role} • ${entry.location}',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entry.badge,
                        style: TextStyle(fontSize: 10, color: rankBadgeColor, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                // Meals and Points Column
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${entry.mealsSalvaged} ${entry.role.contains("Transport") || entry.role.contains("Citizen") ? "Pickups" : "Meals"}',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: BhojanaColors.charcoal),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, color: Color(0xFFD97706), size: 11),
                          const SizedBox(width: 4),
                          Text(
                            '${entry.karmaScore} Karma',
                            style: const TextStyle(color: Color(0xFFB45309), fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),

        const SizedBox(height: 32),

        // 4. Karma Rewards & Partner Incentives Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Karma Rewards & Partner Incentives',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                ),
                Text(
                  'Redeem verified credits for partner dining discounts, FSSAI Zero-Waste seals, and civic awards',
                  style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: BhojanaColors.cream,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: BhojanaColors.sand),
              ),
              child: Text(
                'Balance: $_userKarmaBalance Karma',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Rewards Grid / Cards
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 700;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: rewards.map((reward) {
                final canAfford = _userKarmaBalance >= reward.pointsCost;
                final cardWidth = isWide ? (constraints.maxWidth - 12) / 2 : constraints.maxWidth;

                return SizedBox(
                  width: cardWidth,
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: BhojanaColors.sand),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: BhojanaColors.elayilaGreen.withValues(alpha: 0.12),
                              child: Icon(getRewardIcon(reward.iconName), color: BhojanaColors.elayilaGreen, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: BhojanaColors.cream,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          reward.category.toUpperCase(),
                                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF6B7280)),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFFBEB),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: const Color(0xFFFDE68A)),
                                        ),
                                        child: Text(
                                          '${reward.pointsCost} Karma',
                                          style: const TextStyle(color: Color(0xFFB45309), fontSize: 10, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    reward.title,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: BhojanaColors.charcoal),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Provider: ${reward.provider}',
                                    style: const TextStyle(fontSize: 11, color: BhojanaColors.terracotta, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          reward.description,
                          style: const TextStyle(fontSize: 11.5, color: Color(0xFF4B5563), height: 1.35),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: canAfford ? BhojanaColors.terracotta : const Color(0xFF9CA3AF),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: Icon(canAfford ? Icons.check_circle_outline : Icons.lock, size: 14),
                            label: Text(
                              canAfford ? 'Redeem for ${reward.pointsCost} Credits' : 'Need ${reward.pointsCost - _userKarmaBalance} More Karma',
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () {
                              if (canAfford) {
                                final voucherCode = 'BH-REWARD-${1000 + math.Random().nextInt(9000)}';
                                setState(() {
                                  _userKarmaBalance -= reward.pointsCost;
                                });
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    title: const Row(
                                      children: [
                                        Icon(Icons.celebration, color: BhojanaColors.terracotta, size: 24),
                                        SizedBox(width: 8),
                                        Text('Reward Claimed!'),
                                      ],
                                    ),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'You successfully redeemed "${reward.title}".',
                                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                        ),
                                        const SizedBox(height: 12),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                            color: BhojanaColors.cream,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: BhojanaColors.sand),
                                          ),
                                          child: Column(
                                            children: [
                                              const Text('YOUR REDEMPTION VOUCHER CODE', style: TextStyle(fontSize: 9, color: Color(0xFF6B7280), letterSpacing: 0.5)),
                                              const SizedBox(height: 4),
                                              Text(
                                                voucherCode,
                                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2, color: BhojanaColors.charcoal),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Present at ${reward.provider}',
                                                style: const TextStyle(fontSize: 10, color: BhojanaColors.terracotta, fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          'Remaining balance: $_userKarmaBalance Karma credits.',
                                          style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                                        ),
                                      ],
                                    ),
                                    actions: [
                                      FilledButton(
                                        style: FilledButton.styleFrom(backgroundColor: BhojanaColors.terracotta),
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text('Done'),
                                      ),
                                    ],
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('You need ${reward.pointsCost - _userKarmaBalance} more Karma credits to redeem ${reward.title}.'),
                                    backgroundColor: const Color(0xFFB45309),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _karmaMiniStat(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Text(value, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 1),
          Text(label, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 9.5)),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 3: IMPACT LEDGER
  // ==========================================
  Widget _buildImpactLedgerView() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Bhojana India Impact Ledger',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: BhojanaColors.charcoal),
        ),
        const SizedBox(height: 6),
        const Text(
          'Immutable record of surplus food salvaged and directly transferred across India municipal wards.',
          style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 20),

        // 4 KPI Summary Boxes
        Builder(
          builder: (context) {
            final completed = widget.listings.where((l) => l.status == DonationStatus.completed).toList();
            final completedServings = completed.fold<int>(0, (sum, l) => sum + l.servings);
            final totalMeals = 5420 + completedServings;
            final totalKg = 2480 + (completedServings * 0.45).round();
            final totalReceivers = 156 + completed.length;
            final totalDonors = 18 + completed.map((l) => l.donorOrgName).toSet().length;

            return Row(
              children: [
                _impactStatBox('$totalMeals+', 'Meals Salvaged', BhojanaColors.terracotta, Icons.restaurant),
                const SizedBox(width: 12),
                _impactStatBox('$totalKg kg', 'Food Waste Avoided', BhojanaColors.elayilaGreen, Icons.eco),
                const SizedBox(width: 12),
                _impactStatBox('$totalReceivers', 'Verified Receivers & Citizens', const Color(0xFFD97706), Icons.groups),
                const SizedBox(width: 12),
                _impactStatBox('$totalDonors', 'KHRA Anchor Hotels', const Color(0xFF8B5CF6), Icons.storefront),
              ],
            );
          },
        ),
        const SizedBox(height: 24),

        const Text(
          'Immutable Handshake Ledger (PIN Authenticated)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
        ),
        const SizedBox(height: 12),
        ...widget.listings.where((l) => l.status == DonationStatus.completed).map((item) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: BhojanaColors.sand),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFFECFDF5),
                    child: const Icon(Icons.check_circle, color: BhojanaColors.elayilaGreen, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('${item.servings} Portions transferred from ${item.donorOrgName} to ${item.recipientNgoName ?? "Community Receiver"} • PIN Token #${item.verificationPin}', style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280))),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: BhojanaColors.cream,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: BhojanaColors.sand),
                    ),
                    child: Text(item.district, style: const TextStyle(fontSize: 11, color: BhojanaColors.charcoal, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _impactStatBox(String number, String label, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: BhojanaColors.sand),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 12),
            Text(number, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: color)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11)),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAB 4: VERIFIED RECEIVERS & CITIZENS
  // ==========================================
  Widget _buildVerifiedReceiversRegistryView() {
    final receivers = [
      {
        'name': 'K. Narayanan & Family',
        'type': 'Citizen Household (4 Members)',
        'area': 'Palarivattom, Kochi, Ernakulam (Ward #12)',
        'coordinator': 'K. Narayanan',
        'phone': '+91 94472 88192',
        'capacity': '4 Family Meals',
        'darpan': 'Kudumbashree Family Card #KL-EKM-F124',
        'lsg': 'Ward Councillor Endorsed Citizen',
        'badge': 'CITIZEN RECEIVER',
      },
      {
        'name': 'Anish V. & Auto Drivers Rescue Union',
        'type': 'Volunteer Transport & Rapid Relay',
        'area': 'Infopark / Kakkanad Auto Stand (Ward #32)',
        'coordinator': 'Anish V.',
        'phone': '+91 98461 44552',
        'capacity': '40-60 Portions (Auto Carrier)',
        'darpan': 'KVD-LSG Volunteer ID #KL-VOL-2023-11',
        'lsg': 'Thrikkakara LSG Disaster Response Volunteer',
        'badge': 'VOLUNTEER RELAY',
      },
      {
        'name': 'Aashraya Care Shelter & Orphanage',
        'type': 'Orphanage & Destitute Home',
        'area': 'Kakkanad, Kochi, Ernakulam (Ward #32)',
        'coordinator': 'Sister Reena Varghese',
        'phone': '+91 94471 22334',
        'capacity': '120 residents',
        'darpan': 'NGO Darpan #KL-EKM-2023-8821',
        'lsg': 'Endorsed by Thrikkakara Municipality',
        'badge': 'COMMUNITY SHELTER',
      },
      {
        'name': 'St. Joseph Community Kitchen',
        'type': 'Registered Hunger Relief Center',
        'area': 'Swaraj Round North, Thrissur (Ward #14)',
        'coordinator': 'Father George',
        'phone': '+91 94950 11223',
        'capacity': '85 daily meals',
        'darpan': 'NGO Darpan #KL-TSR-2021-4401',
        'lsg': 'Kudumbashree CDS Ward Sync Active',
        'badge': 'COMMUNITY KITCHEN',
      },
      {
        'name': 'Cochin Univ Students Night Relief Cell',
        'type': 'Hostel Students & Evening Mess Coordination',
        'area': 'South Kalamassery, Ernakulam (Ward #21)',
        'coordinator': 'Rahul M. (Student Union Sec)',
        'phone': '+91 97441 55667',
        'capacity': '50 Students / Daily Laborers',
        'darpan': 'Student Welfare Cell #CUSAT-SWC-89',
        'lsg': 'Kalamassery Municipality Health Dept Verified',
        'badge': 'STUDENT INITIATIVE',
      },
    ];

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Verified Community Receivers & Citizen Registry',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: BhojanaColors.charcoal),
        ),
        const SizedBox(height: 6),
        const Text(
          'Common citizens, volunteer transport drivers, community kitchens, and shelters verified via LSG Ward Councillor, Kudumbashree Family ID, or NGO Darpan.',
          style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 20),
        ...receivers.map((receiver) => Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: BhojanaColors.sand),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: BhojanaColors.elayilaGreen.withValues(alpha: 0.12),
                    child: const Icon(Icons.verified, color: BhojanaColors.elayilaGreen, size: 26),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(receiver['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: BhojanaColors.charcoal)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(receiver['badge']!, style: const TextStyle(color: BhojanaColors.elayilaGreen, fontSize: 9, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${receiver['type']} • Capacity: ${receiver['capacity']}', style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                        Text('Location: ${receiver['area']}', style: const TextStyle(fontSize: 12, color: BhojanaColors.charcoal)),
                        const SizedBox(height: 4),
                        Text('Lead: ${receiver['coordinator']} (${receiver['phone']})', style: const TextStyle(fontSize: 11, color: BhojanaColors.terracotta, fontWeight: FontWeight.bold)),
                        Text('${receiver['darpan']} • ${receiver['lsg']}', style: const TextStyle(fontSize: 10, color: Color(0xFF9CA3AF))),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: BhojanaColors.terracotta,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                        icon: const Icon(Icons.phone, size: 14),
                        label: const Text('Call', style: TextStyle(fontSize: 11)),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Demo only: would call ${receiver['coordinator']} (no call placed).')));
                        },
                      ),
                      const SizedBox(height: 6),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                        icon: const Icon(Icons.chat, size: 14, color: BhojanaColors.elayilaGreen),
                        label: const Text('WhatsApp', style: TextStyle(fontSize: 11, color: BhojanaColors.elayilaGreen)),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Demo only: would open WhatsApp with ${receiver['name']} (no chat opened).')));
                        },
                      ),
                    ],
                  ),
                ],
              ),
            )),
      ],
    );
  }

  // ==========================================
  // TAB 5: TRUST & SAFETY / LSG COMPLIANCE
  // ==========================================
  Widget _buildTrustAndSafetyView() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Institutional Verification & Food Safety Layer',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: BhojanaColors.charcoal),
        ),
        const SizedBox(height: 6),
        const Text(
          'Bhojana architectural compliance guidelines, digital quality pacts, and LSG municipal alignments.',
          style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 20),

        // Institutional Profile Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _currentRole == 'Donor'
                  ? BhojanaColors.terracotta.withValues(alpha: 0.4)
                  : BhojanaColors.sand,
              width: _currentRole == 'Donor' ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: _currentRole == 'Donor' ? BhojanaColors.terracotta : BhojanaColors.elayilaGreen,
                    child: Icon(
                      _currentRole == 'Donor' ? Icons.restaurant : Icons.shield,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentRole == 'Donor'
                              ? 'Grand Hyatt Kitchens & Banquets'
                              : 'Aashraya Care Shelter & Orphanage',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _currentRole == 'Donor'
                              ? 'Commercial Kitchen Lead • Bolgatty Island, Ernakulam'
                              : 'Verified Grassroots Institution • Kakkanad, Ernakulam',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _currentRole == 'Donor'
                                ? BhojanaColors.terracotta.withValues(alpha: 0.12)
                                : const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _currentRole == 'Donor'
                                ? 'FSSAI Central Lic #11322007000142 • FSSAI Green Seal Certified'
                                : 'NGO Darpan #KL-EKM-2023-8821 • Ward Endorsed',
                            style: TextStyle(
                              color: _currentRole == 'Donor' ? BhojanaColors.terracotta : BhojanaColors.elayilaGreen,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(color: BhojanaColors.sand),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Active Portal View:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'Donor', label: Text('Donor Portal')),
                      ButtonSegment(value: 'Community Receiver', label: Text('Community Receiver')),
                    ],
                    selected: {_currentRole},
                    onSelectionChanged: (val) => _switchRole(val.first),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Digital Food Quality Pact Card
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.assignment_turned_in, color: Color(0xFFD97706), size: 24),
                  SizedBox(width: 10),
                  Text(
                    'Bhojana Digital Food Quality Pact',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Text(
                '1. Mandatory Community Verification: Receivers include citizens, families, volunteers, and shelters verified via LSG Ward Councillor, Kudumbashree Family ID, or NGO Darpan.\n'
                '2. Digital Food Quality Pact: Donors attest digitally on submission that food was prepared hygienically and held within safe thermal limits.\n'
                '3. As-Is Quality Inspection: Recipient representatives perform sensory quality checks (smell, texture, temperature) prior to presenting exchange PIN.\n'
                '4. Dual Verification PIN Exchange: Physical handoff is secured by a dynamic 4-digit token authenticating the transfer.\n'
                '5. Strict 45-Minute Transit Timer: Claiming locks the batch for 45 minutes; if transit is not confirmed, batch auto-releases.',
                style: TextStyle(fontSize: 12.5, color: Color(0xFF78350F), height: 1.5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // PUBLIC WEBSITE LANDING VIEW
  // (Full-fledged consumer-facing India website)
  // ==========================================
  Widget _buildPublicWebsiteLandingView(BuildContext context, bool isDesktop) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildWebsiteNavbar(context, isDesktop),
          _buildWebsiteHero(context, isDesktop),
          _buildWebsiteKpiBar(context, isDesktop),
          _buildWebsiteLiveRadarSection(context, isDesktop),
          _buildWebsiteHowItWorks(context, isDesktop),
          _buildWebsiteDualValue(context, isDesktop),
          _buildWebsiteKarmaPreview(context, isDesktop),
          _buildWebsiteTestimonials(context, isDesktop),
          _buildWebsiteTrustSection(context, isDesktop),
          _buildWebsiteCtaBanner(context, isDesktop),
          _buildWebsiteFooter(context, isDesktop),
        ],
      ),
    );
  }

  Widget _buildWebsiteNavbar(BuildContext context, bool isDesktop) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 48 : 16,
        vertical: 14,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: BhojanaColors.sand)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          // Bhojana Logo & Tag
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: BhojanaColors.terracotta,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: BhojanaColors.terracotta.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(Icons.volunteer_activism, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Bhojana',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: BhojanaColors.charcoal,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: BhojanaColors.elayilaGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'ഭോജന',
                          style: TextStyle(
                            color: BhojanaColors.elayilaGreen,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'India Zero-Waste Food Rescue',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 11),
                  ),
                ],
              ),
            ],
          ),

          // Actions & Switcher
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.45)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.science_outlined, size: 13, color: Color(0xFFB45309)),
                    SizedBox(width: 5),
                    Text(
                      'Prototype demo · sample data',
                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
                    ),
                  ],
                ),
              ),
              if (isDesktop) ...[
                _websiteNavLink('Live Radar', () {
                  _switchRole('Community Receiver');
                  setState(() {
                    _showWebsiteLanding = false;
                    _activeNav = 0;
                  });
                }),
                _websiteNavLink('Leaderboard & Karma', () {
                  setState(() {
                    _showWebsiteLanding = false;
                    _activeNav = 4;
                  });
                }),
                _websiteNavLink('Impact Ledger', () {
                  setState(() {
                    _showWebsiteLanding = false;
                    _activeNav = _currentRole == 'Donor' ? 4 : 5;
                  });
                }),
                _websiteNavLink('Trust & FSSAI', () {
                  setState(() {
                    _showWebsiteLanding = false;
                    _activeNav = 6;
                  });
                }),
              ],

              // View Mode Switcher Pill
              Container(
                decoration: BoxDecoration(
                  color: BhojanaColors.cream,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: BhojanaColors.sand),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: BhojanaColors.terracotta,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.public, size: 14, color: Colors.white),
                          SizedBox(width: 5),
                          Text(
                            'Website',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => setState(() => _showWebsiteLanding = false),
                      borderRadius: BorderRadius.circular(9),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        child: const Row(
                          children: [
                            Icon(Icons.dashboard_customize, size: 14, color: BhojanaColors.charcoal),
                            SizedBox(width: 5),
                            Text(
                              'App Portal',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Role Switcher Pill [ 👨‍🍳 Donor | 🤝 Receiver ]
              Container(
                decoration: BoxDecoration(
                  color: BhojanaColors.cream,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: BhojanaColors.sand),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => _switchRole('Donor'),
                      borderRadius: BorderRadius.circular(9),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _currentRole == 'Donor' ? BhojanaColors.terracotta : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('👨‍🍳', style: TextStyle(fontSize: 12)),
                            const SizedBox(width: 4),
                            Text(
                              'Donor',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: _currentRole == 'Donor' ? FontWeight.bold : FontWeight.w500,
                                color: _currentRole == 'Donor' ? Colors.white : BhojanaColors.charcoal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => _switchRole('Community Receiver'),
                      borderRadius: BorderRadius.circular(9),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _currentRole == 'Community Receiver' ? BhojanaColors.elayilaGreen : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🤝', style: TextStyle(fontSize: 12)),
                            const SizedBox(width: 4),
                            Text(
                              'Receiver',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: _currentRole == 'Community Receiver' ? FontWeight.bold : FontWeight.w500,
                                color: _currentRole == 'Community Receiver' ? Colors.white : BhojanaColors.charcoal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Bilingual Toggle
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: BhojanaColors.sand),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                ),
                onPressed: widget.onToggleLanguage,
                child: Text(
                  widget.isMalayalam ? 'Eng' : 'മലയാളം',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                ),
              ),

              // Primary Launch App Portal CTA
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BhojanaColors.elayilaGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.rocket_launch, size: 15),
                label: const Text(
                  'Open App Portal',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                ),
                onPressed: () => setState(() => _showWebsiteLanding = false),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _websiteNavLink(String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: BhojanaColors.charcoal,
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        child: Text(label),
      ),
    );
  }

  // ------------------------------------------
  // HERO SECTION
  // ------------------------------------------
  Widget _buildWebsiteHero(BuildContext context, bool isDesktop) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white,
            Color(0xFFF7F3EC),
          ],
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: isDesktop ? 64 : 36,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              // Anti-Delivery / Zero-Waste Protocol Warning & Clarification Banner
              Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFCA5A5), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFDC2626).withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.no_crash_outlined, size: 20, color: Color(0xFFB91C1C)),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        widget.isMalayalam
                            ? '🚫 സ്വിഗ്ഗി/സൊമാറ്റോ പോലെയുള്ള ഫുഡ് ഡെലിവറി ആപ്പ് അല്ല · വാതിൽപ്പടി ഡെലിവറി ഇല്ല · കിച്ചൺ ലോഡിംഗ് ബേയിൽ നിന്ന് നേരിട്ടുള്ള സെൽഫ്-പിക്കപ്പ് മാത്രം'
                            : '🚫 NOT A FOOD DELIVERY APP (No Swiggy/Zomato Model) · NO DOORSTEP DELIVERY · DIRECT KITCHEN LOADING-BAY SELF-PICKUP ONLY',
                        style: const TextStyle(
                          color: Color(0xFF991B1B),
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),

              // Mission Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: BhojanaColors.elayilaGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: BhojanaColors.elayilaGreen.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.eco, size: 16, color: BhojanaColors.elayilaGreen),
                    const SizedBox(width: 8),
                    Text(
                      widget.isMalayalam
                          ? 'ഇന്ത്യയിലെ വാണിജ്യ ഭക്ഷ്യ പാഴാക്കൽ വിരുദ്ധ ശൃംഖല'
                          : "INDIA'S COMMERCIAL ZERO-FOOD-WASTE RESCUE PROTOCOL",
                      style: const TextStyle(
                        color: BhojanaColors.elayilaGreen,
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Headline
              Text(
                widget.isMalayalam
                    ? 'ഹോട്ടലുകളിലെയും കാറ്ററിംഗിലെയും മിച്ചഭക്ഷണം പാഴാകില്ല,\n30 സെക്കൻഡിൽ കമ്മ്യൂണിറ്റിയിലേക്ക്.'
                    : "Zero Commercial Kitchen Waste.\nTurn Surplus into Community Blessings in 30s.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isDesktop ? 44 : 28,
                  fontWeight: FontWeight.w900,
                  color: BhojanaColors.charcoal,
                  height: 1.15,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 18),

              // Sub-headline
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: Text(
                  widget.isMalayalam
                      ? 'ഇന്ത്യയിലെ ഹോട്ടലുകൾ, കാറ്ററർമാർ, കൺവെൻഷൻ സെന്ററുകൾ എന്നിവയിൽ നിന്നുള്ള അധിക ഭക്ഷണം തദ്ദേശീയ പൗരന്മാരിലേക്കും വിതരണ കേന്ദ്രങ്ങളിലേക്കും എത്തിക്കുന്നു. 30 സെക്കൻഡ് സർപ്ലസ് ലിസ്റ്റിംഗ്, 80G ടാക്സ് സർട്ടിഫിക്കറ്റ്, കിച്ചൺ ലോഡിംഗ് ബേയിലെ നേരിട്ടുള്ള സെൽഫ്-പിക്കപ്പ്.'
                      : "India's dedicated anti-waste protocol built for Hotels, Banquets, Caterers, and Restaurant Kitchen Leads. Prevent edible food from reaching landfills with 30-second surplus declaration, Section 80G tax deductions, and verified community self-pickup at your loading bay.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isDesktop ? 16 : 14,
                    color: const Color(0xFF4B5563),
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7).withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.45)),
                ),
                child: const Text(
                  'Interactive prototype — all listings, timers, calls, verification tokens, and handovers are simulated with local sample data.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF92400E)),
                ),
              ),
              const SizedBox(height: 32),

              // Dual Action CTAs (Donors Prioritized)
              Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BhojanaColors.terracotta,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 4,
                      shadowColor: BhojanaColors.terracotta.withValues(alpha: 0.4),
                    ),
                    icon: const Icon(Icons.add_circle, size: 20),
                    label: const Text(
                      '👨‍🍳 Commercial Donors: Post Surplus (30s)',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      _switchRole('Donor');
                      setState(() {
                        _showWebsiteLanding = false;
                        _activeNav = 1;
                      });
                    },
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: BhojanaColors.elayilaGreen, width: 1.8),
                      backgroundColor: Colors.white,
                      foregroundColor: BhojanaColors.elayilaGreen,
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.radar, size: 20),
                    label: const Text(
                      '🤝 Community Receivers: Self-Pickup Radar',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      _switchRole('Community Receiver');
                      setState(() {
                        _showWebsiteLanding = false;
                        _activeNav = 0;
                      });
                    },
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: BhojanaColors.sand),
                      backgroundColor: Colors.white,
                      foregroundColor: BhojanaColors.charcoal,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.emoji_events_outlined, size: 19, color: Color(0xFFD97706)),
                    label: const Text(
                      '🏆 Donor ESG & Karma Leaderboard',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      setState(() {
                        _showWebsiteLanding = false;
                        _activeNav = 4;
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------
  // KPI STATS BAR
  // ------------------------------------------
  Widget _buildWebsiteKpiBar(BuildContext context, bool isDesktop) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 48 : 16,
        vertical: 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Wrap(
            spacing: 24,
            runSpacing: 16,
            alignment: WrapAlignment.spaceAround,
            children: [
              _buildKpiStatItem('38,450+', 'Meals Salvaged', Icons.restaurant, BhojanaColors.terracotta),
              _buildKpiStatItem('14.2 Tons', 'Food Waste Avoided', Icons.delete_outline, BhojanaColors.elayilaGreen),
              _buildKpiStatItem('32.4 Min', 'Avg Transit Time', Icons.timer, const Color(0xFF0284C7)),
              _buildKpiStatItem('100%', 'FSSAI Safe & Inspected', Icons.verified, const Color(0xFFD97706)),
              _buildKpiStatItem('14 Districts', 'Active LSG Ward Sync', Icons.location_on, const Color(0xFF7C3AED)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKpiStatItem(String value, String label, IconData icon, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: BhojanaColors.charcoal,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      ],
    );
  }

  // ------------------------------------------
  // LIVE RADAR SHOWCASE SECTION
  // ------------------------------------------
  Widget _buildWebsiteLiveRadarSection(BuildContext context, bool isDesktop) {
    final availableListings = widget.listings.where((l) => l.status == DonationStatus.available).toList();
    final displayBatches = availableListings.isNotEmpty ? availableListings.take(4).toList() : widget.listings.take(4).toList();

    return Container(
      color: BhojanaColors.cream,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 54,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              // Section Header
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 16,
                runSpacing: 12,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFF22C55E),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'LIVE SURPLUS RADAR',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: BhojanaColors.elayilaGreen,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Fresh Cooked Batches Ready for Direct Pickup',
                        style: TextStyle(
                          fontSize: isDesktop ? 26 : 20,
                          fontWeight: FontWeight.w900,
                          color: BhojanaColors.charcoal,
                        ),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () {
                      _switchRole('Community Receiver');
                      setState(() {
                        _showWebsiteLanding = false;
                        _activeNav = 0;
                      });
                    },
                    icon: const Text(
                      'Explore Full Radar',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: BhojanaColors.terracotta),
                    ),
                    label: const Icon(Icons.arrow_forward, size: 16, color: BhojanaColors.terracotta),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Batches Grid
              LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = isDesktop ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth > 600 ? (constraints.maxWidth - 16) / 2 : constraints.maxWidth);
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: displayBatches.map((listing) => _buildWebsiteRadarCard(listing, cardWidth)).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getListingImageUrl(DonationListing item) {
    if (item.imageUrl != null && item.imageUrl!.isNotEmpty) {
      return item.imageUrl!;
    }
    if (item.dietaryType == DietaryType.nonVeg) {
      return 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=800&auto=format&fit=crop&q=80';
    } else if (item.dietaryType == DietaryType.bakeryDry) {
      return 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=800&auto=format&fit=crop&q=80';
    } else if (item.dietaryType == DietaryType.rawProduce) {
      return 'https://images.unsplash.com/photo-1610348725531-843dff563e2c?w=800&auto=format&fit=crop&q=80';
    }
    return 'https://images.unsplash.com/photo-1610057099443-fde8c4d50f91?w=800&auto=format&fit=crop&q=80';
  }

  Widget _buildWebsiteRadarCard(DonationListing listing, double width) {
    final imageUrl = _getListingImageUrl(listing);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          _switchRole('Community Receiver');
          setState(() {
            _showWebsiteLanding = false;
            _activeNav = 0;
          });
          widget.onSelectListing(listing);
        },
        child: Container(
          width: width,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: BhojanaColors.sand),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          // Photography Header
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: SizedBox(
              height: 140,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, st) => Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [BhojanaColors.darkSidebar, BhojanaColors.terracotta],
                        ),
                      ),
                      child: const Center(
                        child: Icon(Icons.restaurant_menu, color: Colors.white38, size: 36),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: listing.dietaryType == DietaryType.veg
                            ? const Color(0xFFDCFCE7)
                            : const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        listing.dietaryType.name.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: listing.dietaryType == DietaryType.veg
                              ? const Color(0xFF15803D)
                              : const Color(0xFFB91C1C),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.people_outline, size: 12, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            '${listing.servings} Pax',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  listing.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                ),
                const SizedBox(height: 6),

                // Location & Donor
                Row(
                  children: [
                    const Icon(Icons.business, size: 13, color: Color(0xFF9CA3AF)),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        listing.donorOrgName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11.5, color: Color(0xFF6B7280)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.place_outlined, size: 13, color: BhojanaColors.elayilaGreen),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '${listing.district} • ${listing.distanceKm} km',
                        style: const TextStyle(fontSize: 11.5, color: Color(0xFF6B7280)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Action Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: listing.status == DonationStatus.available ? BhojanaColors.terracotta : const Color(0xFF9CA3AF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                      elevation: 0,
                    ),
                    onPressed: () {
                      _switchRole('Community Receiver');
                      setState(() {
                        _showWebsiteLanding = false;
                        _activeNav = 0;
                      });
                      widget.onSelectListing(listing);
                    },
                    child: Text(
                      listing.status == DonationStatus.available ? 'Claim in App (45m)' : 'View Handoff',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  ),
);
}

  // ------------------------------------------
  // HOW IT WORKS - 3-STEP PROTOCOL
  // ------------------------------------------
  Widget _buildWebsiteHowItWorks(BuildContext context, bool isDesktop) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 60,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: BhojanaColors.terracotta.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'THE 45-MINUTE LIFELINE',
                  style: TextStyle(
                    color: BhojanaColors.terracotta,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'How Bhojana Rescues Fresh Food',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isDesktop ? 32 : 24,
                  fontWeight: FontWeight.w900,
                  color: BhojanaColors.charcoal,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Built for rapid turnaround before hot food cools down or spoils.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 40),

              // 3 Steps
              LayoutBuilder(
                builder: (context, constraints) {
                  final stepWidth = isDesktop ? (constraints.maxWidth - 48) / 3 : constraints.maxWidth;
                  return Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    children: [
                      _buildHowItWorksCard(
                        '01',
                        'Declare in 30 Seconds',
                        'Chefs and banquet hosts log surplus food in 3 taps. Specify portions, cooking temperature (>65°C), and hygienic pack containers.',
                        Icons.touch_app,
                        BhojanaColors.terracotta,
                        stepWidth,
                      ),
                      _buildHowItWorksCard(
                        '02',
                        'Direct Loading-Bay Self-Pickup',
                        'Verified receivers and youth volunteers travel directly to the venue loading bay within 45 minutes. Strictly no doorstep delivery couriers.',
                        Icons.timer_outlined,
                        const Color(0xFF0284C7),
                        stepWidth,
                      ),
                      _buildHowItWorksCard(
                        '03',
                        'Sensory Check & Handover PIN',
                        'On-site 3-point sensory inspection (smell, heat, texture) followed by dynamic 4-digit PIN exchange before physical handoff into insulated vessels.',
                        Icons.verified_user,
                        BhojanaColors.elayilaGreen,
                        stepWidth,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHowItWorksCard(
    String stepNum,
    String title,
    String desc,
    IconData icon,
    Color accentColor,
    double width,
  ) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: BhojanaColors.cream,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BhojanaColors.sand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accentColor, size: 24),
              ),
              Text(
                stepNum,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: accentColor.withValues(alpha: 0.35),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
          ),
          const SizedBox(height: 8),
          Text(
            desc,
            style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563), height: 1.5),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------
  // DUAL VALUE SHOWCASE (DONORS VS RECEIVERS)
  // ------------------------------------------
  Widget _buildWebsiteDualValue(BuildContext context, bool isDesktop) {
    return Container(
      color: BhojanaColors.cream,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 60,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              Text(
                'Prioritizing Commercial Donors • Direct Community Rescue',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isDesktop ? 32 : 24,
                  fontWeight: FontWeight.w900,
                  color: BhojanaColors.charcoal,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Bhojana is built for commercial food donors—eliminating kitchen disposal costs with 80G tax deductions and Good Samaritan immunity, while receivers perform direct loading-bay self-pickup.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 36),

              LayoutBuilder(
                builder: (context, constraints) {
                  final colWidth = isDesktop ? (constraints.maxWidth - 24) / 2 : constraints.maxWidth;
                  return Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    children: [
                      // Donors Card (Priority Commercial Partner)
                      Container(
                        width: colWidth,
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: BhojanaColors.terracotta.withValues(alpha: 0.6), width: 1.8),
                          boxShadow: [
                            BoxShadow(
                              color: BhojanaColors.terracotta.withValues(alpha: 0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: BhojanaColors.terracotta.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.restaurant, color: BhojanaColors.terracotta, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: BhojanaColors.terracotta.withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          '⭐ PRIORITY COMMERCIAL PARTNER TIER',
                                          style: TextStyle(
                                            color: BhojanaColors.terracotta,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'For Commercial Kitchen Donors',
                                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _buildFeatureBullet('30-second rapid dispatch for bulk banquet, hotel or restaurant surplus'),
                            _buildFeatureBullet('Section 80G digital tax deduction certificates with automated audit trail'),
                            _buildFeatureBullet('Official FSSAI Zero-Waste Green Seal for your establishment'),
                            _buildFeatureBullet('Full legal immunity under Indian Good Samaritan and FSSAI food sharing regulations'),
                            _buildFeatureBullet('Zero organic waste disposal tipping fees & corporate ESG rating boost'),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: BhojanaColors.terracotta,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  elevation: 2,
                                ),
                                icon: const Icon(Icons.add_business, size: 18),
                                label: const Text('👨‍🍳 Launch Donor Dispatch Terminal (Kitchen Lead) ➔', style: TextStyle(fontWeight: FontWeight.bold)),
                                onPressed: () {
                                  _switchRole('Donor');
                                  setState(() {
                                    _showWebsiteLanding = false;
                                    _activeNav = 0;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Receivers / Citizens Card
                      Container(
                        width: colWidth,
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: BhojanaColors.sand),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: BhojanaColors.elayilaGreen.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.groups, color: BhojanaColors.elayilaGreen, size: 22),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'For Citizens & Receivers',
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _buildFeatureBullet('Direct self-pickup at loading bays (strictly no delivery drivers or doorstep delivery)'),
                            _buildFeatureBullet('Earn Bhojana Karma Credits for every verified food salvage run'),
                            _buildFeatureBullet('Redeem credits at partner bakeries, Milma booths & cafe network'),
                            _buildFeatureBullet('Geofenced radar alerts when hot meals become available within 5km'),
                            _buildFeatureBullet('Community volunteer certificates endorsed by LSG Ward Councillors'),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: BhojanaColors.elayilaGreen),
                                  foregroundColor: BhojanaColors.elayilaGreen,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                icon: const Icon(Icons.radar, size: 18),
                                label: const Text('🤝 Launch Receiver Portal (Claim Batches) ➔', style: TextStyle(fontWeight: FontWeight.bold)),
                                onPressed: () {
                                  _switchRole('Community Receiver');
                                  setState(() {
                                    _showWebsiteLanding = false;
                                    _activeNav = 0;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, size: 17, color: BhojanaColors.elayilaGreen),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: Color(0xFF374151), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------
  // KARMA & REWARDS SHOWCASE
  // ------------------------------------------
  Widget _buildWebsiteKarmaPreview(BuildContext context, bool isDesktop) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 60,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.stars, color: Color(0xFFD97706), size: 15),
                    SizedBox(width: 6),
                    Text(
                      'BHOJANA KARMA ECONOMY',
                      style: TextStyle(
                        color: Color(0xFFB45309),
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Good Deeds Turn Into Real Rewards',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isDesktop ? 30 : 22,
                  fontWeight: FontWeight.w900,
                  color: BhojanaColors.charcoal,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Every kilogram of surplus rescued earns Karma credits redeemable across India.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 32),

              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildRewardPreviewCard('Dairy & Snack Voucher', '150 Karma', Icons.local_cafe, const Color(0xFF0284C7)),
                  _buildRewardPreviewCard('Indian Coffee House 25% Off', '300 Karma', Icons.restaurant_menu, BhojanaColors.terracotta),
                  _buildRewardPreviewCard('Indian Organic Farm Basket', '500 Karma', Icons.shopping_basket, BhojanaColors.elayilaGreen),
                  _buildRewardPreviewCard('Civic Ward Hero Certificate', '800 Karma', Icons.workspace_premium, const Color(0xFF7C3AED)),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E241E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.emoji_events, size: 18, color: Color(0xFFFBBF24)),
                label: const Text('View Full Leaderboard & Redeem Rewards ➔', style: TextStyle(fontWeight: FontWeight.bold)),
                onPressed: () {
                  setState(() {
                    _showWebsiteLanding = false;
                    _activeNav = 2;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRewardPreviewCard(String title, String cost, IconData icon, Color color) {
    return Container(
      width: 245,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BhojanaColors.cream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BhojanaColors.sand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: BhojanaColors.sand),
                ),
                child: Text(
                  cost,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: BhojanaColors.charcoal),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------
  // TESTIMONIALS
  // ------------------------------------------
  Widget _buildWebsiteTestimonials(BuildContext context, bool isDesktop) {
    return Container(
      color: BhojanaColors.cream,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 60,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              Text(
                'Voices from Across India',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isDesktop ? 30 : 22,
                  fontWeight: FontWeight.w900,
                  color: BhojanaColors.charcoal,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Real stories from chefs, Kudumbashree units, and auto drivers rescuing food daily.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 36),

              LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = isDesktop ? (constraints.maxWidth - 32) / 3 : constraints.maxWidth;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      _buildTestimonialCard(
                        'Chef Radhakrishnan',
                        'Executive Chef • Kochi',
                        '"We used to discard 40-50 banquet meals after wedding dinners with heavy hearts. With Bhojana, local youth clubs claim the batch within 12 minutes."',
                        cardWidth,
                      ),
                      _buildTestimonialCard(
                        'Fathima Beevi',
                        'Kudumbashree CDS • Thrissur',
                        '"Every evening, our women volunteers coordinate with local bakery kitchens to distribute warm, nutritious food to elderly citizens living alone."',
                        cardWidth,
                      ),
                      _buildTestimonialCard(
                        'Sreejith M.',
                        'Auto Drivers Union • Kozhikode',
                        '"Between passenger trips, my auto union brothers pick up tiffin containers and drop them at the public shelter. We earn Karma credits too!"',
                        cardWidth,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTestimonialCard(String author, String role, String quote, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BhojanaColors.sand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.format_quote, color: BhojanaColors.terracotta, size: 28),
          const SizedBox(height: 8),
          Text(
            quote,
            style: const TextStyle(fontSize: 13, color: Color(0xFF374151), height: 1.5, fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 16),
          Text(
            author,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: BhojanaColors.charcoal),
          ),
          Text(
            role,
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------
  // TRUST & GOVERNANCE BADGES
  // ------------------------------------------
  Widget _buildWebsiteTrustSection(BuildContext context, bool isDesktop) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 48,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              const Text(
                'OFFICIAL PROTOCOLS & RECOGNITION',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF9CA3AF),
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 24,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: [
                  _buildTrustBadge('FSSAI Compliant', 'Safe Food Share Norms', Icons.health_and_safety),
                  _buildTrustBadge('Kudumbashree CDS', 'Grassroots Network Sync', Icons.diversity_1),
                  _buildTrustBadge('FHRAI Endorsement', 'National Hotel Association', Icons.verified),
                  _buildTrustBadge('Civic Bodies of India', 'Ward Committee Aligned', Icons.account_balance),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrustBadge(String title, String subtitle, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: BhojanaColors.cream,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: BhojanaColors.sand),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: BhojanaColors.elayilaGreen, size: 20),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: BhojanaColors.charcoal),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 10.5, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------
  // CTA BANNER
  // ------------------------------------------
  Widget _buildWebsiteCtaBanner(BuildContext context, bool isDesktop) {
    return Container(
      color: BhojanaColors.darkSidebar,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 54,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              const Text(
                'Ready to Transform India’s Food Surplus?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Join thousands of donors, citizens, and receivers building a zero-hunger, zero-waste India.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFFD1D5DB)),
              ),
              const SizedBox(height: 28),
              Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BhojanaColors.terracotta,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.rocket_launch, size: 18),
                    label: const Text('Open App Portal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    onPressed: () => setState(() => _showWebsiteLanding = false),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF4B5563)),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.add_circle_outline, size: 18),
                    label: const Text('Declare Food Batch Now (30s)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    onPressed: () {
                      _switchRole('Donor');
                      setState(() {
                        _showWebsiteLanding = false;
                        _activeNav = 1;
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------
  // WEBSITE FOOTER
  // ------------------------------------------
  Widget _buildWebsiteFooter(BuildContext context, bool isDesktop) {
    return Container(
      color: const Color(0xFF0F130F),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 32,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 10,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: BhojanaColors.terracotta,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.volunteer_activism, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Bhojana India • ഭോജന',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                  const Text(
                    'Helpline: 1800-BHOJANA (Toll-Free)',
                    style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: Color(0xFF1F2937)),
              const SizedBox(height: 12),
              const Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [
                  Text(
                    '© 2026 Bhojana Decentralized Food Rescue Network. Compliant with FSSAI & Municipal Authorities across India.',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 11),
                  ),
                  Text(
                    'Suchitwa Mission Zero-Waste Partner',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// BHOJANA DONATION FORM SCREEN
// (Quick Surplus Post vs Scheduled Event Notices)
// ==========================================
class BhojanaDonationFormScreen extends StatefulWidget {
  final bool isEvent;
  final ValueChanged<DonationListing> onAddListing;

  const BhojanaDonationFormScreen({
    super.key,
    required this.isEvent,
    required this.onAddListing,
  });

  @override
  State<BhojanaDonationFormScreen> createState() => _BhojanaDonationFormScreenState();
}

class _BhojanaDonationFormScreenState extends State<BhojanaDonationFormScreen> {
  final _foodController = TextEditingController();
  final _quantityController = TextEditingController();
  final _locationController = TextEditingController();
  final _deadlineController = TextEditingController();
  final _donorOrgController = TextEditingController();
  final _contactController = TextEditingController();
  final _phoneController = TextEditingController();
  final _instructionsController = TextEditingController();

  DietaryType _dietaryType = DietaryType.veg;
  String _selectedDistrict = 'Ernakulam';
  bool _pactConfirmed = true;

  @override
  void initState() {
    super.initState();
    if (widget.isEvent) {
      _selectedDistrict = 'Thiruvananthapuram';
      _foodController.text = 'Convention Banquet Sadya (Rice, Curries, Payasam)';
      _quantityController.text = '80 portions';
      _locationController.text = 'Kowdiar Palace Road, Thiruvananthapuram';
      _deadlineController.text = 'Today, 8:30 PM';
      _donorOrgController.text = 'Ananthapuri Royal Banquets';
      _contactController.text = 'Sujith Nair';
      _phoneController.text = '+91 94470 55667';
      _instructionsController.text = 'High volume. Transport van or auto-rickshaw needed. Large loading dock.';
    } else {
      _foodController.text = 'Cooked Vegetarian Rice, Sambar & Poriyal';
      _quantityController.text = '30 portions';
      _locationController.text = 'MG Road, Kochi (Ward #24)';
      _deadlineController.text = 'Today, 7:00 PM';
      _donorOrgController.text = 'Aryaas Heritage Kitchen';
      _contactController.text = 'Ramesh Shenoy';
      _phoneController.text = '+91 94470 33221';
      _instructionsController.text = 'Please bring clean stainless steel vessel containers for vessel exchange.';
    }
  }

  @override
  void dispose() {
    _foodController.dispose();
    _quantityController.dispose();
    _locationController.dispose();
    _deadlineController.dispose();
    _donorOrgController.dispose();
    _contactController.dispose();
    _phoneController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _showFormError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFB91C1C),
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isEvent ? 'Scheduled Event Notice (12-24h Advance)' : 'Quick Surplus Post (30-Sec Camera Flow)';

    return Scaffold(
      backgroundColor: BhojanaColors.cream,
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: BhojanaColors.charcoal)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: BhojanaColors.charcoal),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                widget.isEvent
                    ? 'Pre-list upcoming large gatherings (weddings, conferences) 12-24 hours in advance to alert recipient peers.'
                    : 'Camera-first rapid flow requiring category, approximate portion count, prep time and shelf life cutoff.',
                style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 20),

              // Form Surface
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: BhojanaColors.sand),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _field(_foodController, 'Food Category & Items', 'e.g. Cooked rice, bread, sadya, snacks'),
                    Row(
                      children: [
                        Expanded(
                          child: _field(_quantityController, 'Approximate Portions', 'e.g. 30 portions'),
                        ),
                        const SizedBox(width: 12),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Row(
                            children: [
                              ChoiceChip(
                                label: const Text('Veg'),
                                selected: _dietaryType == DietaryType.veg,
                                onSelected: (_) => setState(() => _dietaryType = DietaryType.veg),
                              ),
                              const SizedBox(width: 5),
                              ChoiceChip(
                                label: const Text('Non-Veg'),
                                selected: _dietaryType == DietaryType.nonVeg,
                                onSelected: (_) => setState(() => _dietaryType = DietaryType.nonVeg),
                              ),
                              const SizedBox(width: 5),
                              ChoiceChip(
                                label: const Text('Bakery/Dry'),
                                selected: _dietaryType == DietaryType.bakeryDry,
                                onSelected: (_) => setState(() => _dietaryType = DietaryType.bakeryDry),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _field(_donorOrgController, 'Donor Commercial Entity', 'e.g. Hotel, Caterer, Banquet'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _field(_contactController, 'Contact Person Lead', 'e.g. Chef / Manager'),
                        ),
                      ],
                    ),
                    _field(_phoneController, 'Direct Phone (Masked Communication Bridge)', 'e.g. +91 98470 12345'),
                    _field(_locationController, 'Self-Pickup Address / Ward Locality', 'e.g. Kakkanad, Kochi (Ward #32)'),
                    Row(
                      children: [
                        Expanded(
                          child: _field(_deadlineController, 'Safe Consumption Cutoff', 'e.g. Today, 7:30 PM'),
                        ),
                        const SizedBox(width: 12),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: DropdownButton<String>(
                            value: _selectedDistrict,
                            items: const [
                              DropdownMenuItem(value: 'Ernakulam', child: Text('Ernakulam')),
                              DropdownMenuItem(value: 'Thiruvananthapuram', child: Text('Thiruvananthapuram')),
                              DropdownMenuItem(value: 'Thrissur', child: Text('Thrissur')),
                              DropdownMenuItem(value: 'Kozhikode', child: Text('Kozhikode')),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedDistrict = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    _field(_instructionsController, 'Packaging & Vessel Instructions', 'e.g. Bring vessel carriers for exchange'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Digital Food Quality Pact Checkbox
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _pactConfirmed,
                      activeColor: BhojanaColors.terracotta,
                      onChanged: (v) => setState(() => _pactConfirmed = v ?? false),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Digital Food Quality Pact: I attest digitally that this food was prepared hygienically, held within safe thermal limits, and packaged under FSSAI surplus food guidelines. A 4-digit PIN will be generated for exchange.',
                        style: TextStyle(fontSize: 12, color: Color(0xFF92400E), height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Submit Button
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: BhojanaColors.terracotta,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  if (!_pactConfirmed) {
                    _showFormError(context, 'You must attest to the Digital Food Quality Pact before declaring surplus.');
                    return;
                  }
                  final foodTitle = _foodController.text.trim();
                  final donorOrg = _donorOrgController.text.trim();
                  final contactPerson = _contactController.text.trim();
                  final phone = _phoneController.text.trim();
                  final location = _locationController.text.trim();
                  final servingsInt = int.tryParse(_quantityController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

                  if (foodTitle.isEmpty) {
                    _showFormError(context, 'Please enter the food name / surplus description.');
                    return;
                  }
                  if (donorOrg.isEmpty) {
                    _showFormError(context, 'Please specify your establishment or donor organization name.');
                    return;
                  }
                  if (contactPerson.isEmpty) {
                    _showFormError(context, 'Please specify the kitchen or donor contact person name.');
                    return;
                  }
                  if (phone.length < 10) {
                    _showFormError(context, 'Please provide a valid 10-digit contact number.');
                    return;
                  }
                  if (location.isEmpty) {
                    _showFormError(context, 'Please enter the pickup address / LSG ward.');
                    return;
                  }
                  if (servingsInt <= 0) {
                    _showFormError(context, 'Please specify a valid number of portions (e.g. 25).');
                    return;
                  }

                  final rand = math.Random().nextInt(9000) + 1000;
                  final pin = (math.Random().nextInt(9000) + 1000).toString();
                  final double computedDistance = (_selectedDistrict == 'Ernakulam')
                      ? (2.0 + (rand % 25) / 10.0)
                      : (_selectedDistrict == 'Thiruvananthapuram')
                          ? (14.0 + (rand % 50) / 10.0)
                          : (24.0 + (rand % 80) / 10.0);

                  final newListing = DonationListing(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    listingCode: 'BH-KL-$rand',
                    title: foodTitle,
                    donorOrgName: donorOrg,
                    donorContactPerson: contactPerson,
                    donorType: widget.isEvent ? 'Wedding Caterer' : 'Hotel / Restaurant',
                    donorPhone: phone,
                    donorAddress: location,
                    district: _selectedDistrict,
                    distanceKm: computedDistance,
                    dietaryType: _dietaryType,
                    foodCategory: _dietaryType == DietaryType.veg ? 'Cooked Veg' : _dietaryType == DietaryType.nonVeg ? 'Cooked Non-Veg' : 'Bakery / Dry',
                    servings: servingsInt,
                    quantityDetails: '$foodTitle packed under Bhojana Quality Pact.',
                    prepTime: 'Just now',
                    pickupDeadline: _deadlineController.text.trim().isEmpty ? 'Today, within 3 hours' : _deadlineController.text.trim(),
                    pickupInstructions: _instructionsController.text.trim().isEmpty ? 'Bring clean vessels.' : _instructionsController.text.trim(),
                    isEvent: widget.isEvent,
                    digitalPactSigned: _pactConfirmed,
                    verificationPin: pin,
                    status: DonationStatus.available,
                    coordinationSteps: [
                      CoordinationStep(
                        title: 'Surplus Declared (Quality Pact Attested)',
                        description: 'Published on Bhojana geofenced radar (PIN secured in Kitchen Station)',
                        timestamp: 'Just now',
                        isCompleted: true,
                        isCurrent: true,
                      ),
                      CoordinationStep(
                        title: 'One-Click Claim by Verified Receiver',
                        description: 'Waiting for nearby citizen, volunteer or shelter claim',
                        timestamp: 'Available Now',
                        isCompleted: false,
                      ),
                      CoordinationStep(
                        title: 'Driver Delegation & Transit Countdown',
                        description: '45-minute grace timer will start upon claim',
                        timestamp: 'Pending claim',
                        isCompleted: false,
                      ),
                      CoordinationStep(
                        title: 'Dual Verification PIN Handshake',
                        description: 'Physical inspection and PIN verification',
                        timestamp: 'Pending',
                        isCompleted: false,
                      ),
                    ],
                  );

                  widget.onAddListing(newListing);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: BhojanaColors.elayilaGreen,
                      content: Text('Published ${newListing.listingCode}! Verification PIN: #${newListing.verificationPin} generated.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: const Text('Publish to Geofenced Radar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: BhojanaColors.cream,
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

// ==========================================
// BHOJANA HOLD-TO-CONFIRM BUTTON (MICRO-INTERACTION)
// ==========================================
class BhojanaHoldToConfirmButton extends StatefulWidget {
  final VoidCallback onConfirmed;
  final String label;
  final IconData icon;
  final Color baseColor;
  final Color fillProgressColor;
  final Duration duration;

  const BhojanaHoldToConfirmButton({
    super.key,
    required this.onConfirmed,
    this.label = 'Hold to Claim (Lock for 45 Mins)',
    this.icon = Icons.lock_clock,
    this.baseColor = BhojanaColors.terracotta,
    this.fillProgressColor = BhojanaColors.elayilaGreen,
    this.duration = const Duration(milliseconds: 1200),
  });

  @override
  State<BhojanaHoldToConfirmButton> createState() => _BhojanaHoldToConfirmButtonState();
}

class _BhojanaHoldToConfirmButtonState extends State<BhojanaHoldToConfirmButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isHolding = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onConfirmed();
        Future.delayed(const Duration(milliseconds: 250), () {
          if (mounted) {
            _controller.reset();
            setState(() {
              _isHolding = false;
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isHolding = true);
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    if (_controller.status != AnimationStatus.completed) {
      _controller.reverse();
    }
    setState(() => _isHolding = false);
  }

  void _onTapCancel() {
    if (_controller.status != AnimationStatus.completed) {
      _controller.reverse();
    }
    setState(() => _isHolding = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              final progress = _animation.value;
              return Container(
                height: 46,
                decoration: BoxDecoration(
                  color: widget.baseColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: (_isHolding ? widget.fillProgressColor : widget.baseColor)
                          .withValues(alpha: 0.35),
                      blurRadius: _isHolding ? 14 : 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    children: [
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: progress,
                        child: Container(
                          color: widget.fillProgressColor,
                        ),
                      ),
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              progress > 0.95 ? Icons.check_circle : widget.icon,
                              size: 18,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isHolding && progress < 0.99
                                  ? 'Holding to Lock... ${(progress * 100).toInt()}%'
                                  : progress >= 0.99
                                      ? 'Claim Confirmed!'
                                      : widget.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.touch_app, size: 12, color: Color(0xFF9CA3AF)),
            SizedBox(width: 4),
            Text(
              'Hold 1.2s to claim • Release early to drain back (prevents accidental food locks)',
              style: TextStyle(fontSize: 10, color: Color(0xFF6B7280), fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ],
    );
  }
}
