import 'package:flutter/material.dart';
import '../models/donation.dart';
import '../services/donation_repository.dart';
import '../theme/bhojana_theme.dart';

class ReceiverPortal extends StatefulWidget {
  final VoidCallback onSwitchToDonor;
  final VoidCallback onOpenWebsite;
  final int initialTab;

  const ReceiverPortal({
    super.key,
    required this.onSwitchToDonor,
    required this.onOpenWebsite,
    this.initialTab = 0,
  });

  @override
  State<ReceiverPortal> createState() => _ReceiverPortalState();
}

class _ReceiverPortalState extends State<ReceiverPortal> {
  late int _selectedTab; // 0: Feed, 1: My Claims, 2: PIN Handoff, 3: Profile & LSG, 4: Karma & Rewards, 5: Impact & History, 6: Food Safety

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  @override
  void didUpdateWidget(covariant ReceiverPortal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _selectedTab = widget.initialTab;
    }
  }

  // Filters
  double _radiusFilterKm = 10.0;
  String _selectedDietary = 'All';
  String _searchQuery = '';
  String _selectedDistrict = 'All';

  // Receiver Profile & Capacity State
  final String _receiverName = 'Aashraya Care Shelter & Orphanage';
  final String _receiverType = 'Shelter';
  final String _verificationRoute = 'Kudumbashree CDS / LSG Ward #14 Verified';
  final String _darpanId = 'KL-EKM-2023-8821';
  final int _maxPortionCapacity = 120;
  final String _transportMode = 'Auto-Rickshaw / Mini Van';
  final String _contactPhone = '+91 94471 22334';

  // Handover PIN state
  final TextEditingController _pinController = TextEditingController();
  final Map<String, bool> _receiverSensoryChecks = {
    'smell': true,
    'temperature': true,
    'appearance': true,
    'sanitary_vessels': true,
  };

  // Driver Assignment dialog fields
  final _driverNameController = TextEditingController(text: 'Manoj Kumar');
  final _vehicleNumberController = TextEditingController(text: 'KL-07-BW-2144');

  @override
  void dispose() {
    _pinController.dispose();
    _driverNameController.dispose();
    _vehicleNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = DonationRepository.instance;

    return ValueListenableBuilder<bool>(
      valueListenable: repo.isMalayalamNotifier,
      builder: (context, isMalayalam, _) {
        return ValueListenableBuilder<List<DonationListing>>(
          valueListenable: repo.listingsNotifier,
          builder: (context, listings, _) {
            final activeClaims = listings.where((l) => l.status == DonationStatus.claimed).toList();

            return Scaffold(
              backgroundColor: BhojanaColors.cream,
              appBar: _buildReceiverAppBar(context, isMalayalam, repo),
              body: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 900;
                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSidebar(isMalayalam, listings.where((l) => l.status == DonationStatus.available).length, activeClaims.length),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: _buildSelectedTabContent(context, listings, isMalayalam, activeClaims),
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        _buildMobileTabStrip(isMalayalam, activeClaims.length),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: _buildSelectedTabContent(context, listings, isMalayalam, activeClaims),
                          ),
                        ),
                      ],
                    );
                  }
                },
              ),
            );
          },
        );
      },
    );
  }

  PreferredSizeWidget _buildReceiverAppBar(BuildContext context, bool isMalayalam, DonationRepository repo) {
    return AppBar(
      backgroundColor: BhojanaColors.elayilaGreen,
      elevation: 0,
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.groups, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'BHOJANA',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isMalayalam ? 'സ്വീകർത്താവ് പോർട്ടൽ' : 'COMMUNITY RECEIVER PORTAL',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                            letterSpacing: 0.8,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  '$_receiverName • $_verificationRoute',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // Karma Counter Chip
        ValueListenableBuilder<int>(
          valueListenable: repo.karmaNotifier,
          builder: (context, karma, _) {
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.amber.shade700,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.stars, color: Colors.white, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    '$karma Karma',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ],
              ),
            );
          },
        ),

        // Language Toggle
        IconButton(
          icon: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              isMalayalam ? 'EN' : 'മലയാളം',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
          tooltip: isMalayalam ? 'Switch to English' : 'മലയാളത്തിലേക്ക് മാറ്റുക',
          onPressed: () => repo.toggleLanguage(),
        ),

        // Switch to Donor Portal
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: BhojanaColors.terracotta,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          icon: const Icon(Icons.restaurant, size: 16),
          label: Text(
            isMalayalam ? 'ദാതാവ് പോർട്ടൽ' : 'Donor Portal',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          onPressed: widget.onSwitchToDonor,
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.home, color: Colors.white70),
          tooltip: 'Website Landing Page',
          onPressed: widget.onOpenWebsite,
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSidebar(bool isMalayalam, int availableCount, int activeClaimsCount) {
    final navItems = [
      {'icon': Icons.radar, 'label': isMalayalam ? 'മിച്ചഭക്ഷണ റഡാർ' : 'Surplus Discovery Radar', 'badge': '$availableCount'},
      {'icon': Icons.timer, 'label': isMalayalam ? 'എന്റെ സജീവ ക്ലെയിമുകൾ' : 'My Active Claims', 'badge': activeClaimsCount > 0 ? '$activeClaimsCount' : null},
      {'icon': Icons.pin, 'label': isMalayalam ? 'PIN കൈമാറ്റ ടെർമിനൽ' : 'PIN Handover Terminal', 'badge': null},
      {'icon': Icons.badge, 'label': isMalayalam ? 'പ്രൊഫൈലും LSG രേഖയും' : 'Profile & LSG Verification', 'badge': 'VERIFIED'},
      {'icon': Icons.military_tech, 'label': isMalayalam ? 'കർമ്മ റിവാർഡുകൾ' : 'Karma Rewards Catalog', 'badge': '380 PTS'},
      {'icon': Icons.history, 'label': isMalayalam ? 'ശേഖരണ ചരിത്രവും ഇംപാക്റ്റും' : 'Collection History', 'badge': null},
      {'icon': Icons.security, 'label': isMalayalam ? 'ഭക്ഷ്യ സുരക്ഷാ ഗൈഡ്' : 'Handling & Trust Guide', 'badge': null},
    ];

    return Container(
      width: 250,
      color: const Color(0xFF1B3B26), // Deep Forest Green sidebar
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield, color: Colors.amberAccent, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isMalayalam ? 'പഞ്ചായത്ത് / വാർഡ് സ്ഥിരീകരണം' : 'Ward Verified Receiver',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        Text(
                          'Max $_maxPortionCapacity portions / batch',
                          style: const TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(color: Colors.white12, height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: navItems.length,
              itemBuilder: (context, index) {
                final item = navItems[index];
                final isSelected = _selectedTab == index;
                final badge = item['badge'] as String?;

                return Material(
                  color: Colors.transparent,
                  child: ListTile(
                    dense: true,
                    selected: isSelected,
                    selectedTileColor: Colors.white12,
                    leading: Icon(
                      item['icon'] as IconData,
                      color: isSelected ? Colors.amberAccent : Colors.white70,
                      size: 20,
                    ),
                    title: Text(
                      item['label'] as String,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 13,
                      ),
                    ),
                    trailing: badge != null
                        ? Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.amberAccent : Colors.white24,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              badge,
                              style: TextStyle(
                                color: isSelected ? Colors.black87 : Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        : null,
                    onTap: () => setState(() => _selectedTab = index),
                  ),
                );
              },
            ),
          ),
          // Self pickup notice
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Direct Kitchen Self-Pickup Only',
                    style: TextStyle(color: Colors.amberAccent, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'No doorstep delivery couriers. Bring suitable vessels to the donor loading bay.',
                    style: TextStyle(color: Colors.white60, fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileTabStrip(bool isMalayalam, int activeClaimsCount) {
    return Container(
      color: const Color(0xFF1B3B26),
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          _buildMobileTabChip(0, isMalayalam ? 'റഡാർ' : 'Radar', Icons.radar),
          _buildMobileTabChip(1, isMalayalam ? 'ക്ലെയിമുകൾ ($activeClaimsCount)' : 'Claims ($activeClaimsCount)', Icons.timer),
          _buildMobileTabChip(2, isMalayalam ? 'PIN സ്ഥിരീകരണം' : 'PIN Handshake', Icons.pin),
          _buildMobileTabChip(3, isMalayalam ? 'പ്രൊഫൈൽ' : 'LSG Profile', Icons.badge),
          _buildMobileTabChip(4, isMalayalam ? 'കർമ്മ' : 'Karma', Icons.military_tech),
          _buildMobileTabChip(5, isMalayalam ? 'ചരിത്രം' : 'History', Icons.history),
          _buildMobileTabChip(6, isMalayalam ? 'സുരക്ഷ' : 'Safety', Icons.security),
        ],
      ),
    );
  }

  Widget _buildMobileTabChip(int index, String label, IconData icon) {
    final isSelected = _selectedTab == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: ChoiceChip(
        avatar: Icon(icon, size: 14, color: isSelected ? Colors.white : Colors.white70),
        label: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontSize: 12)),
        selected: isSelected,
        selectedColor: BhojanaColors.elayilaGreen,
        backgroundColor: Colors.white12,
        onSelected: (_) => setState(() => _selectedTab = index),
      ),
    );
  }

  Widget _buildSelectedTabContent(
    BuildContext context,
    List<DonationListing> listings,
    bool isMalayalam,
    List<DonationListing> activeClaims,
  ) {
    switch (_selectedTab) {
      case 0:
        return _buildDiscoveryRadarModule(context, listings, isMalayalam);
      case 1:
        return _buildMyActiveClaimsModule(context, activeClaims, isMalayalam);
      case 2:
        return _buildPinHandoverTerminalModule(context, activeClaims, isMalayalam);
      case 3:
        return _buildProfileAndVerificationModule(context, isMalayalam);
      case 4:
        return _buildKarmaRewardsModule(context, isMalayalam);
      case 5:
        return _buildHistoryModule(context, listings, isMalayalam);
      case 6:
        return _buildFoodSafetyModule(context, isMalayalam);
      default:
        return const SizedBox.shrink();
    }
  }

  // =========================================================
  // MODULE 1: SURPLUS DISCOVERY RADAR FEED
  // =========================================================
  Widget _buildDiscoveryRadarModule(BuildContext context, List<DonationListing> listings, bool isMalayalam) {
    final filtered = listings.where((item) {
      if (item.status != DonationStatus.available) return false;
      if (item.distanceKm > _radiusFilterKm) return false;
      if (_selectedDietary != 'All') {
        if (_selectedDietary == 'Veg' && item.dietaryType != DietaryType.veg) return false;
        if (_selectedDietary == 'Non-Veg' && item.dietaryType != DietaryType.nonVeg) return false;
        if (_selectedDietary == 'Bakery' && item.dietaryType != DietaryType.bakeryDry) return false;
      }
      if (_selectedDistrict != 'All' && item.district != _selectedDistrict) return false;
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matches = item.title.toLowerCase().contains(query) ||
            item.donorOrgName.toLowerCase().contains(query) ||
            item.listingCode.toLowerCase().contains(query);
        if (!matches) return false;
      }
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMalayalam ? 'തത്സമയ മിച്ചഭക്ഷണ റഡാർ' : 'Surplus Food Discovery Radar',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isMalayalam
                        ? 'അടുക്കളകളിൽ നിന്നുള്ള മിച്ചഭക്ഷണം നേരിട്ട് സ്വീകരിക്കുക • ഇടനിലക്കാരോ ഡെലിവറി നിരക്കുകളോ ഇല്ല'
                        : 'Geofenced surplus batches ready for direct loading-bay pickup. Zero waste protocol.',
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: BhojanaColors.elayilaGreen, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${filtered.length} BATCHES NEARBY',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: BhojanaColors.elayilaGreen),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Filter Bar (AllTrails iOS Search Pill + Quick Horizontal Filter Carousel)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: BhojanaColors.sand),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // AllTrails iOS Floating Search Bar
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: BhojanaColors.terracotta, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: isMalayalam
                                    ? 'വിഭവം, അടുക്കള, വാർഡ് അല്ലെങ്കിൽ കോഡ് തിരയുക...'
                                    : 'Search trails, kitchens, dishes or codes...',
                                hintStyle: const TextStyle(fontSize: 13, color: Colors.black45),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                              onChanged: (val) => setState(() => _searchQuery = val),
                            ),
                          ),
                          if (_searchQuery.isNotEmpty)
                            GestureDetector(
                              onTap: () => setState(() => _searchQuery = ''),
                              child: const Icon(Icons.clear, size: 16, color: Colors.black45),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // District Pill Dropdown
                  Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedDistrict,
                        icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: BhojanaColors.terracotta),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BhojanaColors.charcoal),
                        items: const [
                          DropdownMenuItem(value: 'All', child: Text('All India')),
                          DropdownMenuItem(value: 'Ernakulam', child: Text('Ernakulam')),
                          DropdownMenuItem(value: 'Thiruvananthapuram', child: Text('Trivandrum')),
                          DropdownMenuItem(value: 'Thrissur', child: Text('Thrissur')),
                        ],
                        onChanged: (v) => setState(() => _selectedDistrict = v!),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // AllTrails Horizontal Pill Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Distance Radius Chips
                    ...[3.0, 5.0, 10.0, 25.0].map((r) {
                      final isSelected = _radiusFilterKm == r;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text('${r.toInt()} km', style: TextStyle(fontSize: 11.5, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isSelected ? Colors.white : BhojanaColors.charcoal)),
                          selected: isSelected,
                          selectedColor: BhojanaColors.terracotta,
                          backgroundColor: Colors.white,
                          side: BorderSide(color: isSelected ? BhojanaColors.terracotta : const Color(0xFFE5E7EB)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _radiusFilterKm = r),
                        ),
                      );
                    }),
                    const SizedBox(width: 6),
                    Container(width: 1, height: 22, color: const Color(0xFFE5E7EB)),
                    const SizedBox(width: 12),

                    // Dietary Chips
                    ...['All', 'Veg', 'Non-Veg', 'Bakery'].map((d) {
                      final isSelected = _selectedDietary == d;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(d == 'All' ? 'All Dietary' : d, style: TextStyle(fontSize: 11.5, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isSelected ? Colors.white : BhojanaColors.charcoal)),
                          selected: isSelected,
                          selectedColor: BhojanaColors.terracotta,
                          backgroundColor: Colors.white,
                          side: BorderSide(color: isSelected ? BhojanaColors.terracotta : const Color(0xFFE5E7EB)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _selectedDietary = d),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // List of Available Batches
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(40),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: BhojanaColors.sand),
            ),
            child: Column(
              children: [
                const Icon(Icons.radar_outlined, size: 48, color: Colors.grey),
                const SizedBox(height: 12),
                Text(
                  isMalayalam ? 'തിരഞ്ഞെടുത്ത പരിധിയിൽ മിച്ചഭക്ഷണം ലഭ്യമല്ല' : 'No available surplus batches match your filters.',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
                ),
                const SizedBox(height: 4),
                const Text('Try increasing the radius to 25 km or clearing the dietary filters.', style: TextStyle(fontSize: 12, color: Colors.black45)),
              ],
            ),
          )
        else
          ...filtered.map((item) => _buildRadarSurplusCard(context, item, isMalayalam)),
      ],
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

  Widget _buildCardImageBanner(DonationListing item) {
    final imageUrl = _getListingImageUrl(item);
    final bool isVeg = item.dietaryType == DietaryType.veg;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
      child: SizedBox(
        height: 180,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Photography
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: BhojanaColors.sage,
                  child: const Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: BhojanaColors.terracotta),
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [BhojanaColors.darkSidebar, BhojanaColors.terracotta],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.dietaryType == DietaryType.bakeryDry
                              ? Icons.bakery_dining
                              : item.dietaryType == DietaryType.nonVeg
                                  ? Icons.kebab_dining
                                  : Icons.restaurant_menu,
                          color: Colors.white.withValues(alpha: 0.6),
                          size: 42,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.foodCategory.toUpperCase(),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            // Subtle Gradient Scrim at bottom for contrast
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 70,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.65),
                    ],
                  ),
                ),
              ),
            ),

            // Top Floating Badges: Star Rating, Category, and Quick Save
            Positioned(
              top: 12,
              left: 14,
              right: 14,
              child: Row(
                children: [
                  // Star Rating Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star, color: Color(0xFFD97706), size: 13),
                        SizedBox(width: 4),
                        Text(
                          '4.9 (120+)',
                          style: TextStyle(
                            color: Color(0xFF92400E),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Dietary Badge Pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                    decoration: BoxDecoration(
                      color: isVeg ? const Color(0xFFE8F5E9) : const Color(0xFFFFEDD5),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      item.foodCategory.toUpperCase(),
                      style: TextStyle(
                        color: isVeg ? const Color(0xFF1B5E20) : const Color(0xFF9A3412),
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const Spacer(),

                  // Save Bookmark Icon Button Pill
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Saved "${item.title}" to offline saved list'),
                            duration: const Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.bookmark_border, size: 17, color: BhojanaColors.charcoal),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Overlay Badges (Distance & Safe Deadline)
            Positioned(
              left: 14,
              right: 14,
              bottom: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Distance Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.near_me, color: Colors.white, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          '${item.distanceKm} km away',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Safe Consumption Deadline
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.schedule, color: Color(0xFFFDE68A), size: 12),
                        const SizedBox(width: 4),
                        Text(
                          'Safe till ${item.pickupDeadline}',
                          style: const TextStyle(
                            color: Color(0xFFFDE68A),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadarSurplusCard(BuildContext context, DonationListing item, bool isMalayalam) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showClaimDialog(context, item, isMalayalam),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          margin: const EdgeInsets.only(bottom: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: BhojanaColors.sand),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // AllTrails Hero Photography Banner with Overlay Badges
              _buildCardImageBanner(item),
              const SizedBox(height: 14),

          // AllTrails Trail Title & Location
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BhojanaColors.charcoal,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14, color: Colors.black45),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${item.donorOrgName} (${item.donorType}) • ${item.donorAddress}',
                        style: const TextStyle(fontSize: 12.5, color: Colors.black54),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // AllTrails Spec Box (Length • Elevation • Time Layout)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAF8),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.restaurant_menu, size: 13, color: Colors.black45),
                                    SizedBox(width: 4),
                                    Text('Portions', style: TextStyle(fontSize: 11, color: Colors.black54)),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${item.servings} Servings',
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: BhojanaColors.charcoal),
                                ),
                              ],
                            ),
                          ),
                          Container(width: 1, height: 28, color: const Color(0xFFE5E7EB)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.schedule, size: 13, color: Colors.black45),
                                    SizedBox(width: 4),
                                    Text('Safe Deadline', style: TextStyle(fontSize: 11, color: Colors.black54)),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.pickupDeadline,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFFD97706)),
                                ),
                              ],
                            ),
                          ),
                          Container(width: 1, height: 28, color: const Color(0xFFE5E7EB)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.thermostat, size: 13, color: Colors.black45),
                                    SizedBox(width: 4),
                                    Text('Holding Temp', style: TextStyle(fontSize: 11, color: Colors.black54)),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.storageStatus,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: BhojanaColors.charcoal),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.takeout_dining, size: 14, color: BhojanaColors.terracotta),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Vessel requirement: ${item.vesselRequirement}',
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Gate & Loading Instructions
                Row(
                  children: [
                    const Icon(Icons.info_outline, size: 13, color: Colors.black45),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Dock instructions: ${item.gateInstructions}',
                        style: const TextStyle(fontSize: 11, color: Colors.black54),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),

          // Bottom Bar: AllTrails Stadium Action Button + Karma Reward Tag
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.military_tech, color: Color(0xFFD97706), size: 15),
                      SizedBox(width: 4),
                      Text(
                        '+50 Karma Points',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 11.5,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BhojanaColors.terracotta,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.touch_app, size: 16),
                  label: Text(
                    isMalayalam ? 'ക്ലെയിം ചെയ്യുക (45-മിനിറ്റ് ലോക്ക്)' : 'Hold to Claim (45-Min Lock)',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  onPressed: () => _showClaimDialog(context, item, isMalayalam),
                  onLongPress: () => _showClaimDialog(context, item, isMalayalam),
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

  void _showClaimDialog(BuildContext context, DonationListing item, bool isMalayalam) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.timer, color: BhojanaColors.elayilaGreen),
              const SizedBox(width: 8),
              Text(
                isMalayalam ? 'ക്ലെയിം സ്ഥിരീകരിക്കുക' : 'Confirm Self-Pickup Claim',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'You are claiming ${item.servings} portions of "${item.title}".',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  '⚠️ STRICT ANTI-DELIVERY PROTOCOL:\n'
                  '1. You or your designated driver must physically reach the donor\'s loading bay within 45 minutes.\n'
                  '2. Bring appropriate sanitised vessels as indicated: "${item.vesselRequirement}".\n'
                  '3. Perform joint sensory inspection on arrival and enter the donor\'s secret PIN.',
                  style: const TextStyle(fontSize: 12, height: 1.5, color: Colors.black87),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _driverNameController,
                  decoration: const InputDecoration(
                    labelText: 'Designated Driver / Volunteer Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _vehicleNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Vehicle Reg. Number (Auto / Van / Two-Wheeler)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: BhojanaColors.elayilaGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final driverDesc = '${_driverNameController.text.trim()} (${_vehicleNumberController.text.trim()})';
                await DonationRepository.instance.claimListing(
                  id: item.id,
                  recipientName: _receiverName,
                  recipientType: _receiverType,
                  recipientPhone: _contactPhone,
                  assignedDriver: driverDesc,
                  darpanId: _darpanId,
                );
                if (!context.mounted) return;
                Navigator.of(dialogCtx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isMalayalam
                          ? 'ബാച്ച് വിജയകരമായി ക്ലെയിം ചെയ്തു! 45-മിനിറ്റ് ട്രാൻസിറ്റ് ടൈമർ സജീവമായി.'
                          : 'Claim confirmed! 45-Minute collection window locked. Safe transit.',
                    ),
                    backgroundColor: BhojanaColors.elayilaGreen,
                  ),
                );
                setState(() => _selectedTab = 1);
              },
              child: const Text('Lock 45-Min Claim'),
            ),
          ],
        );
      },
    );
  }

  // =========================================================
  // MODULE 2: MY ACTIVE CLAIMS & 45-MIN LIVE TRANSIT LOCK
  // =========================================================
  Widget _buildMyActiveClaimsModule(BuildContext context, List<DonationListing> activeClaims, bool isMalayalam) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isMalayalam ? 'എന്റെ സജീവ ക്ലെയിമുകളും 45-മിനിറ്റ് ടൈമറും' : 'My Active Claims & 45-Minute Transit Lock',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
        ),
        const SizedBox(height: 4),
        const Text(
          'Live countdown timer to reach donor loading dock. Masked communications bridge unlocked.',
          style: TextStyle(fontSize: 13, color: Colors.black54),
        ),
        const SizedBox(height: 20),

        if (activeClaims.isEmpty)
          Container(
            padding: const EdgeInsets.all(40),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: BhojanaColors.sand),
            ),
            child: Column(
              children: [
                const Icon(Icons.timer_off_outlined, size: 48, color: Colors.grey),
                const SizedBox(height: 12),
                Text(
                  isMalayalam ? 'നിലവിൽ ക്ലെയിമുകളൊന്നുമില്ല' : 'No active collection claims in transit.',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
                ),
                const SizedBox(height: 4),
                const Text('Claim batches from the Surplus Discovery Radar to lock in 45-minute self-pickup.', style: TextStyle(fontSize: 12, color: Colors.black45)),
              ],
            ),
          )
        else
          ...activeClaims.map((item) => _buildActiveClaimCard(context, item, isMalayalam)),
      ],
    );
  }

  Widget _buildActiveClaimCard(BuildContext context, DonationListing item, bool isMalayalam) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BhojanaColors.elayilaGreen, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Top
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: const BoxDecoration(
              color: BhojanaColors.elayilaGreen,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.alarm_on, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  '${item.countdownMinutesRemaining} MINUTES LEFT TO COMPLETE LOADING DOCK PICKUP',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 0.5),
                ),
                const Spacer(),
                Text(item.listingCode, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        _getListingImageUrl(item),
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, st) => Container(
                          width: 72,
                          height: 72,
                          color: BhojanaColors.sage,
                          child: const Icon(Icons.restaurant, color: BhojanaColors.terracotta),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Donor: ${item.donorOrgName} (${item.donorType})',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87),
                          ),
                          Text('Address: ${item.donorAddress}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: BhojanaColors.cream,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: BhojanaColors.sand),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.directions, color: BhojanaColors.elayilaGreen, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Loading Bay Directions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            Text(item.gateInstructions, style: const TextStyle(fontSize: 11, color: Colors.black87)),
                            Text('Containers: ${item.vesselRequirement}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: BhojanaColors.elayilaGreen,
                          side: const BorderSide(color: BhojanaColors.elayilaGreen),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          textStyle: const TextStyle(fontSize: 11),
                        ),
                        icon: const Icon(Icons.map, size: 14),
                        label: const Text('Open Map Pin'),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Opening GPS route to donor commercial dock...')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Masked Contact Bar
                Row(
                  children: [
                    Text(
                      'Donor Lead: ${item.donorContactPerson}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        textStyle: const TextStyle(fontSize: 11),
                      ),
                      icon: const Icon(Icons.call, size: 12),
                      label: const Text('Call Masked Bridge'),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Initiating privacy-masked relay to ${item.donorPhone}...')),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        textStyle: const TextStyle(fontSize: 11),
                      ),
                      icon: const Icon(Icons.chat, size: 12),
                      label: const Text('WhatsApp'),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Opening WhatsApp channel with kitchen manager...')),
                        );
                      },
                    ),
                  ],
                ),
                const Divider(height: 28),

                // Actions: Cancel Claim vs Enter PIN Handover
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                        side: BorderSide(color: Colors.red.shade300),
                      ),
                      icon: const Icon(Icons.cancel, size: 16),
                      label: const Text('Cancel Claim (Release Food)'),
                      onPressed: () async {
                        await DonationRepository.instance.cancelClaim(item.id, 'Cancelled by receiver');
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Claim released back to public radar.')),
                        );
                      },
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BhojanaColors.elayilaGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.pin, size: 18),
                      label: const Text(
                        'Input Donor Handover PIN',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () => setState(() => _selectedTab = 2),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // MODULE 3: PIN HANDOVER TERMINAL
  // =========================================================
  Widget _buildPinHandoverTerminalModule(BuildContext context, List<DonationListing> activeClaims, bool isMalayalam) {
    if (activeClaims.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: BhojanaColors.sand),
        ),
        child: Column(
          children: const [
            Icon(Icons.pin_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 12),
            Text(
              'No active batch ready for PIN verification.',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
            ),
            SizedBox(height: 4),
            Text(
              'When you reach the kitchen loading dock, ask the chef for their 4-digit code to complete collection.',
              style: TextStyle(fontSize: 12, color: Colors.black45),
            ),
          ],
        ),
      );
    }

    final activeItem = activeClaims.first;

    return Container(
      constraints: const BoxConstraints(maxWidth: 800),
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isMalayalam ? 'ഓൺ-സൈറ്റ് പരിശോധനയും PIN സ്ഥിരീകരണവും' : 'On-Site Sensory Checklist & PIN Terminal',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Batch: ${activeItem.listingCode} • ${activeItem.title}',
                        style: const TextStyle(fontSize: 13, color: Colors.black54),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: BhojanaColors.elayilaGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Stage: Loading Dock Handshake',
                      style: TextStyle(color: BhojanaColors.elayilaGreen, fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                  ),
                ],
              ),
              const Divider(height: 32),

              Text(
                isMalayalam ? 'സ്വീകരണത്തിനു മുൻപുള്ള പരിശോധന (സെൻസറി ചെക്ക്‌ലിസ്റ്റ്)' : 'Pre-Receipt Sensory Checklist',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: BhojanaColors.charcoal),
              ),
              const SizedBox(height: 6),
              const Text(
                'Verify smell, heat/cooling, and container hygiene before requesting donor PIN.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 12),

              _buildSensoryTile('smell', 'Aroma & Odour', 'Fresh pleasant aroma; zero sour or spoiled smell.'),
              _buildSensoryTile('temperature', 'Thermal Integrity', 'Hot items >60°C or cold items <5°C.'),
              _buildSensoryTile('appearance', 'Visual Check', 'Clean appearance, proper color, zero curdling.'),
              _buildSensoryTile('sanitary_vessels', 'Sanitary Container Sealed', 'Transferred to clean food-grade vessels.'),
              const SizedBox(height: 24),

              // PIN Input Terminal
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: BhojanaColors.cream,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: BhojanaColors.sand),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isMalayalam ? 'ദാതാവിന്റെ 4-അക്ക രഹസ്യ PIN നൽകുക' : 'Enter Donor\'s 4-Digit Handover PIN',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: BhojanaColors.charcoal),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'The kitchen lead will display their PIN on their terminal once sensory checks are satisfied.',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        SizedBox(
                          width: 200,
                          child: TextField(
                            controller: _pinController,
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 8),
                            decoration: InputDecoration(
                              counterText: '',
                              hintText: '••••',
                              contentPadding: const EdgeInsets.symmetric(vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: BhojanaColors.elayilaGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.check, size: 20),
                          label: Text(
                            isMalayalam ? 'കൈമാറ്റം സ്ഥിരീകരിക്കുക' : 'Authenticate Handover',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          onPressed: () async {
                            final pin = _pinController.text.trim();
                            if (pin.length != 4) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please enter a valid 4-digit PIN.')),
                              );
                              return;
                            }

                            final success = await DonationRepository.instance.verifyAndCompleteHandover(
                              id: activeItem.id,
                              enteredPin: pin,
                              sensoryPassed: true,
                            );

                            if (!context.mounted) return;

                            if (success) {
                              _pinController.clear();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isMalayalam
                                        ? 'കൈമാറ്റം സ്ഥിരീകരിച്ചു! +100 കർമ്മ പോയിന്റുകൾ ലഭിച്ചു.'
                                        : 'Handover Authenticated! ${activeItem.servings} meals salvaged. +100 Karma awarded.',
                                  ),
                                  backgroundColor: BhojanaColors.elayilaGreen,
                                ),
                              );
                              setState(() => _selectedTab = 5);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Incorrect PIN! Please ask the donor kitchen lead for their 4-digit token.'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                        ),
                      ],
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

  Widget _buildSensoryTile(String key, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: BhojanaColors.cream.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: BhojanaColors.sand),
      ),
      child: CheckboxListTile(
        dense: true,
        activeColor: BhojanaColors.elayilaGreen,
        value: _receiverSensoryChecks[key] ?? false,
        onChanged: (v) => setState(() => _receiverSensoryChecks[key] = v ?? false),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ),
    );
  }

  // =========================================================
  // MODULE 4: RECEIVER PROFILE & LSG VERIFICATION
  // =========================================================
  Widget _buildProfileAndVerificationModule(BuildContext context, bool isMalayalam) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 800),
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: BhojanaColors.elayilaGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.volunteer_activism, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _receiverName,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Type: $_receiverType • $_verificationRoute',
                          style: const TextStyle(fontSize: 13, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade300),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.verified, color: Colors.green, size: 16),
                        SizedBox(width: 4),
                        Text('LSG VERIFIED', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 32),

              _buildProfileRow('Verification Channel', _verificationRoute),
              _buildProfileRow('NGO Darpan / Ward ID', _darpanId),
              _buildProfileRow('Portion Capacity Limit', 'Up to $_maxPortionCapacity meals per collection batch'),
              _buildProfileRow('Storage & Cold-Chain', 'Stainless steel drums & insulated thermal carrying boxes'),
              _buildProfileRow('Transport Vehicle Mode', _transportMode),
              _buildProfileRow('Operational Ward Area', 'Kakkanad, Edappally, Thrikkakara (Wards 12-22)'),
              _buildProfileRow('Contact Phone', _contactPhone),

              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BhojanaColors.elayilaGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Update Receiver Capacity & Vehicle Details'),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Capacity settings saved.')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 200,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black54)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13, color: BhojanaColors.charcoal, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // MODULE 5: KARMA REWARDS & MILMA BOOTH CATALOG
  // =========================================================
  Widget _buildKarmaRewardsModule(BuildContext context, bool isMalayalam) {
    final repo = DonationRepository.instance;

    final rewards = [
      KarmaReward(
        id: '1',
        title: 'Fresh Milk & Dairy Essentials Voucher',
        provider: 'National Dairy Network / Amul & Regional Co-operatives',
        description: 'Get ₹150 off at any authorized dairy and essentials booth across India.',
        pointsCost: 150,
        iconName: 'store',
        category: 'Dairy Products',
      ),
      KarmaReward(
        id: '2',
        title: 'Local Artisan Bakery Discount Coupon',
        provider: 'Cochin Bakers Association',
        description: '₹200 discount voucher on whole wheat bread and healthy snacks.',
        pointsCost: 200,
        iconName: 'bakery_dining',
        category: 'Bakery',
      ),
      KarmaReward(
        id: '3',
        title: 'Clean India Organic Compost Bag',
        provider: 'Swachh Bharat Clean India Mission',
        description: 'Free 10kg enriched organic compost bag for home or community gardening.',
        pointsCost: 100,
        iconName: 'compost',
        category: 'Eco Green',
      ),
      KarmaReward(
        id: '4',
        title: 'LSG Ward Zero-Waste Champion Badge',
        provider: 'Local Self Government Department',
        description: 'Official digital recognition certificate signed by Ward Councillor.',
        pointsCost: 300,
        iconName: 'military_tech',
        category: 'Civic Award',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMalayalam ? 'കർമ്മ റിവാർഡുകളും മിൽമ കൂപ്പണുകളും' : 'Karma Rewards & Partner Catalog',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Earn points for every meal salvaged from waste. Redeem for local community rewards.',
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ],
            ),
            ValueListenableBuilder<int>(
              valueListenable: repo.karmaNotifier,
              builder: (context, karma, _) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.amber.shade400),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.stars, color: Colors.amber, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        'Available Balance: $karma Karma',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.amber.shade900),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 20),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 400,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.4,
          ),
          itemCount: rewards.length,
          itemBuilder: (context, index) {
            final r = rewards[index];
            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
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
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: BhojanaColors.elayilaGreen.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          r.category,
                          style: const TextStyle(color: BhojanaColors.elayilaGreen, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        '${r.pointsCost} Karma',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: BhojanaColors.terracotta),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    r.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: BhojanaColors.charcoal),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Offered by: ${r.provider}',
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Text(
                      r.description,
                      style: const TextStyle(fontSize: 11, color: Colors.black87),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BhojanaColors.elayilaGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () async {
                        if (repo.karmaNotifier.value < r.pointsCost) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Not enough Karma points. Salvage more meals to earn!')),
                          );
                          return;
                        }

                        await repo.deductKarma(r.pointsCost);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Redeemed "${r.title}"! Voucher code sent to phone.'),
                            backgroundColor: BhojanaColors.elayilaGreen,
                          ),
                        );
                      },
                      child: const Text('Redeem Voucher', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // =========================================================
  // MODULE 6: HISTORY & IMPACT
  // =========================================================
  Widget _buildHistoryModule(BuildContext context, List<DonationListing> listings, bool isMalayalam) {
    final completed = listings.where((l) => l.status == DonationStatus.completed).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isMalayalam ? 'ശേഖരിച്ച ഭക്ഷണ ചരിത്രവും ഇംപാക്റ്റും' : 'Collection History & Community Reliability Score',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
        ),
        const SizedBox(height: 4),
        const Text(
          'Track your punctuality score, completed loading dock handovers, and meals served.',
          style: TextStyle(fontSize: 13, color: Colors.black54),
        ),
        const SizedBox(height: 20),

        Row(
          children: [
            _buildStatCard('Reliability Score', '99.4%', 'Zero no-shows recorded', Icons.thumb_up, BhojanaColors.elayilaGreen),
            const SizedBox(width: 14),
            _buildStatCard('Avg Pickup Time', '22 mins', 'Well inside 45-min lock', Icons.speed, BhojanaColors.terracotta),
            const SizedBox(width: 14),
            _buildStatCard('Salvaged Meals', '${completed.fold<int>(0, (sum, l) => sum + l.servings) + 280}', 'Portions received', Icons.soup_kitchen, Colors.blueGrey),
          ],
        ),
        const SizedBox(height: 24),

        Text(
          isMalayalam ? 'പൂർത്തിയായ പിക്കപ്പുകൾ' : 'Completed Loading Dock Handshakes',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
        ),
        const SizedBox(height: 12),

        ...completed.map((item) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: BhojanaColors.sand),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: BhojanaColors.elayilaGreen, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item.listingCode} • ${item.title}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: BhojanaColors.charcoal),
                        ),
                        Text(
                          'From: ${item.donorOrgName} • ${item.servings} portions • Verified with PIN #${item.verificationPin}',
                          style: const TextStyle(fontSize: 11, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('+100 Karma', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 11)),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildStatCard(String title, String val, String subtitle, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: BhojanaColors.sand),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 10),
            Text(val, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 2),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87)),
            Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black45)),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // MODULE 7: FOOD SAFETY & ZERO-WASTE TRUST GUIDE
  // =========================================================
  Widget _buildFoodSafetyModule(BuildContext context, bool isMalayalam) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 800),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isMalayalam ? 'ഭക്ഷ്യ സുരക്ഷയും കൈകാര്യം ചെയ്യൽ മാർഗ്ഗരേഖകളും' : 'Food Safety & Handling Guidelines for Receivers',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ensure clean transit, temperature maintenance, and prompt distribution to beneficiaries.',
            style: TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 20),

          Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(22.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('1. Vessel Sanitisation Protocol', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  SizedBox(height: 4),
                  Text('Always bring washed, sanitized stainless steel containers. Do not use open tubs or single-use flimsy plastic bags.', style: TextStyle(fontSize: 12, color: Colors.black87)),
                  Divider(height: 24),

                  Text('2. 2-Hour Consumption Window', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  SizedBox(height: 4),
                  Text('Hot cooked food received from commercial kitchens should be distributed and consumed within 2 hours of loading dock handover.', style: TextStyle(fontSize: 12, color: Colors.black87)),
                  Divider(height: 24),

                  Text('3. Reject Unsafe Batches', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  SizedBox(height: 4),
                  Text('If any food exhibits sour odor, curdling, or inadequate temperature, politely decline and report the incident in the app. Your reliability score is protected.', style: TextStyle(fontSize: 12, color: Colors.black87)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
