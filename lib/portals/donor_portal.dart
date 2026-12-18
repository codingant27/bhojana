import 'package:flutter/material.dart';
import '../models/donation.dart';
import '../services/donation_repository.dart';
import '../theme/bhojana_theme.dart';

class DonorPortal extends StatefulWidget {
  final VoidCallback onSwitchToReceiver;
  final VoidCallback onOpenWebsite;
  final int initialTab;

  const DonorPortal({
    super.key,
    required this.onSwitchToReceiver,
    required this.onOpenWebsite,
    this.initialTab = 0,
  });

  @override
  State<DonorPortal> createState() => _DonorPortalState();
}

class _DonorPortalState extends State<DonorPortal> {
  late int _selectedTab; // 0: Dashboard, 1: Create Surplus, 2: Active Claims, 3: Handover Station, 4: Impact & 80G, 5: Kitchen Profile, 6: FSSAI Safety
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  @override
  void didUpdateWidget(covariant DonorPortal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _selectedTab = widget.initialTab;
    }
  }

  // Create form state
  bool _isScheduledEvent = false;
  final _titleController = TextEditingController();
  final _portionsController = TextEditingController(text: '45');
  final _quantityDetailsController = TextEditingController();
  final _pickupInstructionsController = TextEditingController();
  final _gateInstructionsController = TextEditingController(text: 'Service Bay Gate 2 - Commercial Loading Dock');
  String _selectedCategory = 'Cooked Veg';
  DietaryType _selectedDiet = DietaryType.veg;
  String _storageStatus = 'Hot Insulated (>60°C)';
  String _vesselRequirement = 'Bring stainless-steel containers / urulis';
  bool _qualityPactSigned = true;

  // Sensory checklist in Handover Station
  final Map<String, bool> _sensoryChecks = {
    'smell': true,
    'appearance': true,
    'temperature': true,
    'clean_vessels': true,
  };

  // Staff login mockup
  String _currentStaff = 'Chef Faizal Rahman (Kitchen Lead)';

  @override
  void dispose() {
    _titleController.dispose();
    _portionsController.dispose();
    _quantityDetailsController.dispose();
    _pickupInstructionsController.dispose();
    _gateInstructionsController.dispose();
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
            final availableCount = listings.where((l) => l.status == DonationStatus.available).length;
            final claimedCount = listings.where((l) => l.status == DonationStatus.claimed).length;
            final completedCount = listings.where((l) => l.status == DonationStatus.completed).length;

            return Scaffold(
              backgroundColor: BhojanaColors.cream,
              appBar: _buildDonorAppBar(context, isMalayalam, repo),
              body: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 900;
                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSidebar(isMalayalam, availableCount, claimedCount),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: _buildSelectedTabContent(
                              context,
                              listings,
                              isMalayalam,
                              availableCount,
                              claimedCount,
                              completedCount,
                            ),
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        _buildMobileTabStrip(isMalayalam, availableCount, claimedCount),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: _buildSelectedTabContent(
                              context,
                              listings,
                              isMalayalam,
                              availableCount,
                              claimedCount,
                              completedCount,
                            ),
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

  PreferredSizeWidget _buildDonorAppBar(BuildContext context, bool isMalayalam, DonationRepository repo) {
    return AppBar(
      backgroundColor: BhojanaColors.darkSidebar,
      elevation: 0,
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: BhojanaColors.terracotta,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.restaurant, color: Colors.white, size: 20),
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
                          color: BhojanaColors.terracotta.withValues(alpha: 0.25),
                          border: Border.all(color: BhojanaColors.terracotta),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isMalayalam ? 'ദാതാവ് ടെർമിനൽ' : 'COMMERCIAL DONOR PORTAL',
                          style: const TextStyle(
                            color: BhojanaColors.terracotta,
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
                const Text(
                  'Malabar Spice Convention Hotel • FSSAI #11321008000452',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // Staff Dropdown
        PopupMenuButton<String>(
          tooltip: 'Switch Kitchen Staff',
          initialValue: _currentStaff,
          onSelected: (val) {
            setState(() => _currentStaff = val);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Active Staff Login: $val')),
            );
          },
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.person_pin, color: Colors.white70, size: 16),
                const SizedBox(width: 6),
                Text(
                  _currentStaff.split(' ').first,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.white70, size: 16),
              ],
            ),
          ),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'Chef Faizal Rahman (Kitchen Lead)',
              child: Text('Chef Faizal Rahman (Kitchen Lead)'),
            ),
            const PopupMenuItem(
              value: 'K. Sasi (Sous Chef)',
              child: Text('K. Sasi (Sous Chef)'),
            ),
            const PopupMenuItem(
              value: 'Ajith Nair (Loading Bay Dispatch)',
              child: Text('Ajith Nair (Loading Bay Dispatch)'),
            ),
          ],
        ),

        // Language Toggle
        IconButton(
          icon: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white12,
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

        // Switch to Receiver Portal
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: BhojanaColors.elayilaGreen,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          icon: const Icon(Icons.groups, size: 16),
          label: Text(
            isMalayalam ? 'സ്വീകർത്താവ് പോർട്ടൽ' : 'Receiver Portal',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          onPressed: widget.onSwitchToReceiver,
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

  Widget _buildSidebar(bool isMalayalam, int availableCount, int claimedCount) {
    final navItems = [
      {'icon': Icons.dashboard, 'label': isMalayalam ? 'ഡാഷ്‌ബോർഡ്' : 'Dashboard', 'badge': null},
      {'icon': Icons.add_circle, 'label': isMalayalam ? 'പുതിയ ബാച്ച് പോസ്റ്റ്' : 'Post Surplus Batch', 'badge': 'NEW'},
      {'icon': Icons.local_shipping, 'label': isMalayalam ? 'സജീവ ക്ലെയിമുകൾ' : 'Claims & Transit', 'badge': claimedCount > 0 ? '$claimedCount' : null},
      {'icon': Icons.verified_user, 'label': isMalayalam ? 'കൈമാറ്റ സ്റ്റേഷൻ' : 'Handover Station', 'badge': null},
      {'icon': Icons.receipt_long, 'label': isMalayalam ? 'ഇംപാക്റ്റും 80G ടാക്സും' : 'Impact & 80G Tax', 'badge': null},
      {'icon': Icons.store, 'label': isMalayalam ? 'സ്ഥാപന പ്രൊഫൈൽ' : 'Kitchen Profile', 'badge': 'FSSAI'},
      {'icon': Icons.health_and_safety, 'label': isMalayalam ? 'സുരക്ഷാ മാർഗ്ഗരേഖകൾ' : 'FSSAI Food Safety', 'badge': null},
    ];

    return Container(
      width: 250,
      color: BhojanaColors.darkSidebar,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified, color: Colors.greenAccent, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isMalayalam ? 'പരിശോധിച്ചുറപ്പിച്ച അടുക്കള' : 'Verified Kitchen',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        const Text(
                          'Class A • Star Catering',
                          style: TextStyle(color: Colors.white60, fontSize: 11),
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
                    selectedTileColor: BhojanaColors.terracotta.withValues(alpha: 0.15),
                    leading: Icon(
                      item['icon'] as IconData,
                      color: isSelected ? BhojanaColors.terracotta : Colors.white70,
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
                              color: badge == 'NEW' ? BhojanaColors.terracotta : BhojanaColors.elayilaGreen,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              badge,
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          )
                        : null,
                    onTap: () {
                      setState(() => _selectedTab = index);
                    },
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: BhojanaColors.terracotta.withValues(alpha: 0.1),
                border: Border.all(color: BhojanaColors.terracotta.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.shield_outlined, color: BhojanaColors.terracotta, size: 16),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Legal Immunity Shield',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Protected under Indian Good Samaritan & FSSAI Food Donation Guidelines.',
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

  Widget _buildMobileTabStrip(bool isMalayalam, int availableCount, int claimedCount) {
    return Container(
      color: BhojanaColors.darkSidebar,
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          _buildMobileTabChip(0, isMalayalam ? 'ഡാഷ്‌ബോർഡ്' : 'Dashboard', Icons.dashboard),
          _buildMobileTabChip(1, isMalayalam ? 'പുതിയ പോസ്റ്റ്' : 'Post Surplus', Icons.add_circle),
          _buildMobileTabChip(2, isMalayalam ? 'ക്ലെയിമുകൾ ($claimedCount)' : 'Claims ($claimedCount)', Icons.local_shipping),
          _buildMobileTabChip(3, isMalayalam ? 'കൈമാറ്റം' : 'Handover', Icons.verified_user),
          _buildMobileTabChip(4, isMalayalam ? '80G സർട്ടിഫിക്കറ്റ്' : 'Impact & 80G', Icons.receipt_long),
          _buildMobileTabChip(5, isMalayalam ? 'പ്രൊഫൈൽ' : 'Kitchen Profile', Icons.store),
          _buildMobileTabChip(6, isMalayalam ? 'സുരക്ഷ' : 'Safety Rules', Icons.health_and_safety),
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
        selectedColor: BhojanaColors.terracotta,
        backgroundColor: Colors.white12,
        onSelected: (_) => setState(() => _selectedTab = index),
      ),
    );
  }

  Widget _buildSelectedTabContent(
    BuildContext context,
    List<DonationListing> listings,
    bool isMalayalam,
    int availableCount,
    int claimedCount,
    int completedCount,
  ) {
    switch (_selectedTab) {
      case 0:
        return _buildDashboardModule(context, listings, isMalayalam, availableCount, claimedCount, completedCount);
      case 1:
        return _buildCreateSurplusModule(context, isMalayalam);
      case 2:
        return _buildActiveClaimsModule(context, listings, isMalayalam);
      case 3:
        return _buildHandoverStationModule(context, listings, isMalayalam);
      case 4:
        return _buildImpactModule(context, listings, isMalayalam);
      case 5:
        return _buildKitchenProfileModule(context, isMalayalam);
      case 6:
        return _buildSafetyModule(context, isMalayalam);
      default:
        return const SizedBox.shrink();
    }
  }

  // =========================================================
  // MODULE 1: DONOR DASHBOARD
  // =========================================================
  Widget _buildDashboardModule(
    BuildContext context,
    List<DonationListing> listings,
    bool isMalayalam,
    int availableCount,
    int claimedCount,
    int completedCount,
  ) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Banner with Quick Action
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMalayalam ? 'വാണിജ്യ അടുക്കള മാനേജ്‌മെന്റ്' : 'Commercial Donor Kitchen Dispatch Terminal',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isMalayalam
                        ? 'വേസ്റ്റ്-സീറോ മിഷൻ • ഭക്ഷണ നഷ്ടം തടയുന്നതിനുള്ള പ്രോട്ടോക്കോൾ'
                        : 'Zero-Waste Kitchen Protocol • Verified Loading Dock Operations',
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: BhojanaColors.terracotta,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: Text(
                isMalayalam ? 'പുതിയ ബാച്ച് പോസ്റ്റ്' : 'Post Surplus Batch',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: () => setState(() => _selectedTab = 1),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 4 KPI Cards
        Row(
          children: [
            _buildKpiCard(
              title: isMalayalam ? 'ലഭ്യമായ ബാച്ചുകൾ' : 'Available Batches',
              count: '$availableCount',
              subtitle: isMalayalam ? 'ക്ലെയിം ചെയ്യാൻ തയ്യാറാണ്' : 'Ready for pickup claim',
              color: BhojanaColors.elayilaGreen,
              icon: Icons.inventory_2,
            ),
            const SizedBox(width: 14),
            _buildKpiCard(
              title: isMalayalam ? 'സജീവ ക്ലെയിമുകൾ' : 'Claims in Transit',
              count: '$claimedCount',
              subtitle: isMalayalam ? 'വാഹനം എത്തിക്കൊണ്ടിരിക്കുന്നു' : '45-min transit timer locked',
              color: BhojanaColors.terracotta,
              icon: Icons.timelapse,
            ),
            const SizedBox(width: 14),
            _buildKpiCard(
              title: isMalayalam ? 'ഇന്ന് പൂർത്തിയാക്കിയത്' : 'Completed Today',
              count: '$completedCount',
              subtitle: isMalayalam ? 'ഭക്ഷണം സുരക്ഷിതമായി കൈമാറി' : 'Diverted from waste',
              color: Colors.blueGrey,
              icon: Icons.check_circle,
            ),
            const SizedBox(width: 14),
            _buildKpiCard(
              title: isMalayalam ? 'സേവ് ചെയ്ത ഭക്ഷണം' : 'Total Meals Saved',
              count: '${listings.fold<int>(0, (sum, l) => sum + (l.status == DonationStatus.completed ? l.servings : 0)) + 450}',
              subtitle: isMalayalam ? 'വ്യക്തികൾക്ക് ലഭിച്ചു' : 'Portions distributed',
              color: const Color(0xFF2E7D32),
              icon: Icons.soup_kitchen,
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Live Alerts Strip
        if (claimedCount > 0)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              border: Border.all(color: Colors.amber.shade400),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isMalayalam
                            ? 'സജീവ പിക്കപ്പ് അലർട്ട്: $claimedCount വാഹനം റൂട്ടിലാണ്'
                            : 'Active Transit Alert: $claimedCount Receiver En Route to Service Bay',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isMalayalam
                            ? 'കൈമാറ്റത്തിനായി ഭക്ഷണം പാക്ക് ചെയ്തു വെക്കുക. പരിശോധനയ്ക്ക് ശേഷം PIN നൽകുക.'
                            : 'Keep containers staged at Loading Gate #2. Handover PIN is visible only after sensory checklist.',
                        style: const TextStyle(fontSize: 12, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _selectedTab = 2),
                  child: Text(
                    isMalayalam ? 'ക്ലെയിം കാണുക' : 'View Claim',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.brown),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 24),

        // Active Listings Monitor
        Text(
          isMalayalam ? 'നിങ്ങളുടെ അടുക്കളയിലെ ബാച്ചുകൾ' : 'Active Kitchen Surplus Batches',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
        ),
        const SizedBox(height: 12),
        ...listings.map((listing) => _buildListingRowCard(context, listing, isMalayalam)),
      ],
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String count,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              count,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: color, letterSpacing: -0.5),
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 11.5, color: Colors.black45)),
          ],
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

  String _getCategoryDefaultImageUrl(String category, DietaryType diet) {
    if (diet == DietaryType.nonVeg) {
      return 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=800&auto=format&fit=crop&q=80';
    } else if (diet == DietaryType.bakeryDry) {
      return 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=800&auto=format&fit=crop&q=80';
    } else if (diet == DietaryType.rawProduce) {
      return 'https://images.unsplash.com/photo-1610348725531-843dff563e2c?w=800&auto=format&fit=crop&q=80';
    }
    return 'https://images.unsplash.com/photo-1610057099443-fde8c4d50f91?w=800&auto=format&fit=crop&q=80';
  }

  Widget _buildListingRowCard(BuildContext context, DonationListing item, bool isMalayalam) {
    Color statusColor;
    String statusLabel;
    switch (item.status) {
      case DonationStatus.available:
        statusColor = BhojanaColors.elayilaGreen;
        statusLabel = isMalayalam ? 'ലഭ്യമാണ്' : 'AVAILABLE';
        break;
      case DonationStatus.claimed:
        statusColor = BhojanaColors.terracotta;
        statusLabel = isMalayalam ? 'ക്ലെയിം ചെയ്തു (ഇൻ ട്രാൻസിറ്റ്)' : 'CLAIMED (IN TRANSIT)';
        break;
      case DonationStatus.completed:
        statusColor = Colors.grey;
        statusLabel = isMalayalam ? 'പൂർത്തിയായി' : 'HANDED OVER';
        break;
      case DonationStatus.cancelled:
        statusColor = Colors.red;
        statusLabel = isMalayalam ? 'റദ്ദാക്കി' : 'CANCELLED';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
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
      child: Row(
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
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  item.isEvent ? Icons.celebration : Icons.lunch_dining,
                  color: statusColor,
                  size: 28,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        statusLabel,
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.listingCode,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black54),
                    ),
                    if (item.isEvent) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          border: Border.all(color: Colors.purple.shade200),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          isMalayalam ? 'വിവാഹം / ഇവന്റ് നോട്ടീസ്' : 'Scheduled Event Notice',
                          style: TextStyle(color: Colors.purple.shade800, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.servings} portions • ${item.storageStatus} • Deadline: ${item.pickupDeadline}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 4),
                Text(
                  'Loading instructions: ${item.gateInstructions}',
                  style: const TextStyle(fontSize: 11, color: Colors.black45, fontStyle: FontStyle.italic),
                ),
                if (item.status == DonationStatus.claimed && item.recipientNgoName != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: BhojanaColors.cream,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: BhojanaColors.sand),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.person, size: 14, color: BhojanaColors.terracotta),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Claimed by: ${item.recipientNgoName} (${item.recipientType}) • Driver: ${item.assignedVolunteerOrDriver ?? "Self-pickup"}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                          ),
                        ),
                        Text(
                          '${item.countdownMinutesRemaining} mins remaining',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            children: [
              if (item.status == DonationStatus.claimed)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BhojanaColors.terracotta,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.verified, size: 16),
                  label: Text(isMalayalam ? 'കൈമാറ്റ പരിശോധന' : 'Handover Check'),
                  onPressed: () => setState(() => _selectedTab = 3),
                )
              else if (item.status == DonationStatus.available)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: BhojanaColors.terracotta,
                    side: const BorderSide(color: BhojanaColors.terracotta),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.cancel_outlined, size: 14),
                  label: Text(isMalayalam ? 'പിൻവലിക്കുക' : 'Withdraw'),
                  onPressed: () async {
                    await DonationRepository.instance.cancelClaim(item.id, 'Withdrawn by donor');
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Listing withdrawn successfully.')),
                    );
                  },
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.check, color: Colors.green, size: 14),
                      SizedBox(width: 4),
                      Text('Diverted', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================
  // MODULE 2: CREATE SURPLUS LISTING
  // =========================================================
  Widget _buildCreateSurplusModule(BuildContext context, bool isMalayalam) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 800),
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Form(
            key: _formKey,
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
                          isMalayalam ? 'പുതിയ മിച്ച ഭക്ഷണം ലിസ്റ്റ് ചെയ്യുക' : 'Post Surplus Batch / Event Notice',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Direct commercial kitchen loading-bay self-pickup protocol.',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ],
                    ),
                    // Quick Post vs Scheduled Event Notice toggle
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(
                          value: false,
                          label: Text(isMalayalam ? 'ദിവസേനയുള്ള മിച്ചം' : 'Quick Surplus'),
                          icon: const Icon(Icons.flash_on, size: 16),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text(isMalayalam ? 'ഇവന്റ് നോട്ടീസ് (12-24h)' : 'Event Notice (12-24h)'),
                          icon: const Icon(Icons.event, size: 16),
                        ),
                      ],
                      selected: {_isScheduledEvent},
                      onSelectionChanged: (set) => setState(() => _isScheduledEvent = set.first),
                    ),
                  ],
                ),
                const Divider(height: 32),

                // Food Name
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: isMalayalam ? 'ഭക്ഷണത്തിന്റെ പേര് (വിഭവങ്ങൾ)' : 'Food Item Name / Feast Description',
                    hintText: 'e.g., Steamed Matta Rice, Sambar, Chicken Dum Biryani',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Please enter food name' : null,
                ),
                const SizedBox(height: 16),

                // Category and Portions Row
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        decoration: InputDecoration(
                          labelText: isMalayalam ? 'വിഭാഗം' : 'Category',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Cooked Veg', child: Text('Cooked Veg')),
                          DropdownMenuItem(value: 'Cooked Non-Veg', child: Text('Cooked Non-Veg')),
                          DropdownMenuItem(value: 'Bakery / Dry', child: Text('Bakery / Dry Packaged')),
                          DropdownMenuItem(value: 'Raw Produce', child: Text('Raw Produce / Fruits')),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setState(() {
                              _selectedCategory = v;
                              if (v == 'Cooked Veg') _selectedDiet = DietaryType.veg;
                              if (v == 'Cooked Non-Veg') _selectedDiet = DietaryType.nonVeg;
                              if (v == 'Bakery / Dry') _selectedDiet = DietaryType.bakeryDry;
                              if (v == 'Raw Produce') _selectedDiet = DietaryType.rawProduce;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _portionsController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: isMalayalam ? 'ഭക്ഷണ അളവ് (ഭാഗങ്ങൾ / ആളുകൾ)' : 'Portions / Servings Count',
                          suffixText: 'servings',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        validator: (v) => v == null || int.tryParse(v) == null ? 'Enter valid number' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Storage Temperature & Vessel Requirement Row
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _storageStatus,
                        decoration: InputDecoration(
                          labelText: isMalayalam ? 'സംഭരണ താപനില' : 'Holding Temperature / Status',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Hot Insulated (>60°C)', child: Text('Hot Insulated (>60°C)')),
                          DropdownMenuItem(value: 'Chilled Cold-Chain (<5°C)', child: Text('Chilled Cold-Chain (<5°C)')),
                          DropdownMenuItem(value: 'Ambient Room Temp (<24°C)', child: Text('Ambient Room Temp (<24°C)')),
                        ],
                        onChanged: (v) => setState(() => _storageStatus = v!),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        initialValue: _vesselRequirement,
                        onChanged: (v) => _vesselRequirement = v,
                        decoration: InputDecoration(
                          labelText: isMalayalam ? 'പാത്ര നിർദ്ദേശങ്ങൾ' : 'Vessel & Container Requirement',
                          hintText: 'e.g., Bring clean stainless-steel urulis',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Quantity & Quality Notes
                TextFormField(
                  controller: _quantityDetailsController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: isMalayalam ? 'വിശദാംശങ്ങളും ചേരുവകളും' : 'Preparation & Quality Details',
                    hintText: 'e.g., Freshly prepared 1 hour ago for banquet. Untouched, maintained at high temp in closed containers.',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 16),

                // Gate & Loading Bay Directions
                TextFormField(
                  controller: _gateInstructionsController,
                  decoration: InputDecoration(
                    labelText: isMalayalam ? 'ലോഡിംഗ് ബേ / ഗേറ്റ് നിർദ്ദേശം' : 'Loading Bay / Gate Instructions',
                    hintText: 'e.g., Service Bay Rear Gate #2, Kakkanad. Ramp direct to kitchen loading dock.',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 20),

                // Digital Food Quality Pact
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: BhojanaColors.cream,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: BhojanaColors.sand),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        activeColor: BhojanaColors.terracotta,
                        value: _qualityPactSigned,
                        onChanged: (v) => setState(() => _qualityPactSigned = v ?? false),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isMalayalam ? 'ഡിജിറ്റൽ ഭക്ഷണ ഗുണനിലവാര പ്രതിജ്ഞ' : 'Digital Food Quality Pact & Declaration',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: BhojanaColors.charcoal),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isMalayalam
                                  ? 'ഭക്ഷണം ശുചിത്വ മാനദണ്ഡങ്ങൾ പാലിച്ചു തയ്യാറാക്കിയതാണെന്നും ഉപഭോഗത്തിന് സുരക്ഷിതമാണെന്നും സാക്ഷ്യപ്പെടുത്തുന്നു (FSSAI). ഇന്ത്യൻ ഗുഡ് സമരിറ്റൻ സംരക്ഷണം ബാധകം.'
                                  : 'I declare under FSSAI surplus food regulations that this food is hygienic, uncontaminated, and fit for human consumption. Protected under Indian Good Samaritan Law & FSSAI Regulations.',
                              style: const TextStyle(fontSize: 11, color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Actions: Publish vs Draft
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Surplus listing saved to drafts.')),
                        );
                      },
                      child: Text(isMalayalam ? 'ഡ്രാഫ്റ്റായി സൂക്ഷിക്കുക' : 'Save as Draft'),
                    ),
                    const SizedBox(width: 14),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BhojanaColors.terracotta,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.publish, size: 18),
                      label: Text(
                        isMalayalam ? 'ബാച്ച് പ്രസിദ്ധീകരിക്കുക' : 'Publish to Receiver Radar',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () async {
                        if (!_formKey.currentState!.validate()) return;
                        if (!_qualityPactSigned) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please accept the Digital Food Quality Pact to proceed.')),
                          );
                          return;
                        }

                        final randomPin = '${1000 + (DateTime.now().millisecondsSinceEpoch % 9000)}';
                        final code = 'BH-KL-${DateTime.now().millisecondsSinceEpoch % 10000}';
                        final portions = int.tryParse(_portionsController.text) ?? 50;

                        final newListing = DonationListing(
                          id: '${DateTime.now().millisecondsSinceEpoch}',
                          listingCode: code,
                          title: _titleController.text.trim(),
                          donorOrgName: 'Malabar Spice Convention Hotel',
                          donorContactPerson: _currentStaff,
                          donorType: 'Hotel / Restaurant',
                          donorPhone: '+91 98470 12345',
                          donorAddress: 'Civil Station Road, near InfoPark Phase 1, Kakkanad, Kochi',
                          district: 'Ernakulam',
                          distanceKm: 1.8,
                          dietaryType: _selectedDiet,
                          foodCategory: _selectedCategory,
                          imageUrl: _getCategoryDefaultImageUrl(_selectedCategory, _selectedDiet),
                          servings: portions,
                          quantityDetails: _quantityDetailsController.text.isNotEmpty
                              ? _quantityDetailsController.text.trim()
                              : 'Freshly prepared feast surplus. Insulated containers.',
                          prepTime: 'Today, ${TimeOfDay.now().format(context)}',
                          pickupDeadline: 'Today, in 4 hours',
                          pickupInstructions: 'Direct kitchen loading dock pickup.',
                          isEvent: _isScheduledEvent,
                          verificationPin: randomPin,
                          storageStatus: _storageStatus,
                          vesselRequirement: _vesselRequirement,
                          gateInstructions: _gateInstructionsController.text.trim(),
                          status: DonationStatus.available,
                          coordinationSteps: [
                            CoordinationStep(
                              title: 'Surplus Batch Published',
                              description: 'Attested by $_currentStaff',
                              timestamp: 'Just now',
                              isCompleted: true,
                              isCurrent: true,
                            ),
                            CoordinationStep(
                              title: 'Available on Receiver Radar',
                              description: 'Awaiting verified community receiver within radius',
                              timestamp: 'Live now',
                              isCompleted: false,
                            ),
                            CoordinationStep(
                              title: 'Transit Dispatch',
                              description: '45-minute pickup countdown unlocks on claim',
                              timestamp: 'Pending claim',
                              isCompleted: false,
                            ),
                            CoordinationStep(
                              title: 'Dual Handover Handshake',
                              description: 'Joint sensory checklist and PIN #$randomPin verification',
                              timestamp: 'Pending handoff',
                              isCompleted: false,
                            ),
                          ],
                        );

                        await DonationRepository.instance.addListing(newListing);
                        _titleController.clear();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isMalayalam
                                  ? 'ബാച്ച് $code വിജയകരമായി പ്രസിദ്ധീകരിച്ചു! സ്വീകർത്താക്കൾക്ക് ലഭ്യമാണ്.'
                                  : 'Batch $code published to live receiver feed! PIN: $randomPin',
                            ),
                            backgroundColor: BhojanaColors.elayilaGreen,
                          ),
                        );
                        setState(() => _selectedTab = 0);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // MODULE 3: CLAIM & PICKUP COORDINATION
  // =========================================================
  Widget _buildActiveClaimsModule(BuildContext context, List<DonationListing> listings, bool isMalayalam) {
    final claimedBatches = listings.where((l) => l.status == DonationStatus.claimed).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isMalayalam ? 'സജീവ ക്ലെയിമുകളും ട്രാൻസിറ്റ് മോണിറ്ററും' : 'Active Claims & Loading Bay Transit Monitor',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
        ),
        const SizedBox(height: 4),
        const Text(
          'Track incoming verified receivers, masked communications, and strict 45-minute collection deadlines.',
          style: TextStyle(fontSize: 13, color: Colors.black54),
        ),
        const SizedBox(height: 20),

        if (claimedBatches.isEmpty)
          Container(
            padding: const EdgeInsets.all(36),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: BhojanaColors.sand),
            ),
            child: Column(
              children: [
                const Icon(Icons.airport_shuttle_outlined, size: 48, color: Colors.grey),
                const SizedBox(height: 12),
                Text(
                  isMalayalam ? 'നിലവിൽ സജീവ ക്ലെയിമുകളൊന്നുമില്ല' : 'No active transit claims right now.',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
                ),
                const SizedBox(height: 4),
                const Text(
                  'When a verified citizen, volunteer, or shelter claims a batch, their arrival ETA and masked contacts appear here.',
                  style: TextStyle(fontSize: 12, color: Colors.black45),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ...claimedBatches.map((item) => _buildClaimCard(context, item, isMalayalam)),
      ],
    );
  }

  Widget _buildClaimCard(BuildContext context, DonationListing item, bool isMalayalam) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BhojanaColors.terracotta, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: BhojanaColors.terracotta.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Top
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: const BoxDecoration(
              color: BhojanaColors.darkSidebar,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time_filled, color: Colors.orangeAccent, size: 18),
                const SizedBox(width: 8),
                Text(
                  '${item.countdownMinutesRemaining} MINS REMAINING ON 45-MIN PICKUP LOCK',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 0.5),
                ),
                const Spacer(),
                Text(
                  item.listingCode,
                  style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
                ),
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
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Portions: ${item.servings} • Storage: ${item.storageStatus}',
                            style: const TextStyle(fontSize: 13, color: Colors.black87),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Direct Bay: ${item.gateInstructions}',
                            style: const TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Receiver Card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: BhojanaColors.cream,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: BhojanaColors.sand),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.verified, color: BhojanaColors.elayilaGreen, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                item.recipientNgoName ?? 'Community Receiver',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: BhojanaColors.charcoal),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text('Type: ${item.recipientType ?? "Verified Receiver"}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                          Text('Driver/Vehicle: ${item.assignedVolunteerOrDriver ?? "Self-collection"}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                          Text('ID: ${item.ngoDarpanId ?? "KL-LSG-VERIFIED"}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: BhojanaColors.elayilaGreen,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  textStyle: const TextStyle(fontSize: 11),
                                ),
                                icon: const Icon(Icons.call, size: 12),
                                label: const Text('Masked Call'),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Calling masked relay for ${item.recipientPhone ?? "+91 94471 22334"}...')),
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.green.shade800,
                                  side: BorderSide(color: Colors.green.shade400),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  textStyle: const TextStyle(fontSize: 11),
                                ),
                                icon: const Icon(Icons.chat, size: 12),
                                label: const Text('WhatsApp'),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Opening secure WhatsApp coordination window...')),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 28),

                // Coordination Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Release claim if delayed
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                        side: BorderSide(color: Colors.red.shade300),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      icon: const Icon(Icons.cancel_schedule_send, size: 16),
                      label: Text(isMalayalam ? 'ക്ലെയിം റിലീസ് ചെയ്യുക (വൈകിയാൽ)' : 'Release Claim (Receiver Delayed)'),
                      onPressed: () async {
                        await DonationRepository.instance.cancelClaim(item.id, 'Donor auto-released due to delay');
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Claim released. Food returned to available radar.')),
                        );
                      },
                    ),

                    // Proceed to Handover Station
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BhojanaColors.terracotta,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.checklist_rtl, size: 18),
                      label: Text(
                        isMalayalam ? 'കൈമാറ്റ സ്റ്റേഷനിലേക്ക് പോവുക' : 'Proceed to Handover Station',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () => setState(() => _selectedTab = 3),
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
  // MODULE 4: HANDOVER & PIN REVELATION STATION
  // =========================================================
  Widget _buildHandoverStationModule(BuildContext context, List<DonationListing> listings, bool isMalayalam) {
    final claimedBatches = listings.where((l) => l.status == DonationStatus.claimed).toList();
    if (claimedBatches.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: BhojanaColors.sand),
        ),
        child: Column(
          children: [
            const Icon(Icons.verified_outlined, size: 50, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              isMalayalam ? 'കൈമാറ്റത്തിന് തയ്യാറായ ക്ലെയിമുകൾ ഒന്നുമില്ല' : 'No claimed batches pending handover.',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
            ),
            const SizedBox(height: 4),
            const Text(
              'Once a receiver arrives at your kitchen loading dock, conduct the joint sensory checklist here and reveal the 4-digit token.',
              style: TextStyle(fontSize: 12, color: Colors.black45),
            ),
          ],
        ),
      );
    }

    final activeItem = claimedBatches.first;

    return Container(
      constraints: const BoxConstraints(maxWidth: 850),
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
                        isMalayalam ? 'ഭക്ഷണ കൈമാറ്റ സ്റ്റേഷൻ' : 'Loading Bay Handover & Token Station',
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
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: BhojanaColors.terracotta.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: BhojanaColors.terracotta),
                    ),
                    child: Text(
                      'Receiver: ${activeItem.recipientNgoName}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: BhojanaColors.terracotta),
                    ),
                  ),
                ],
              ),
              const Divider(height: 32),

              // Joint Sensory Inspection Checklist
              Text(
                isMalayalam ? 'സംയുക്ത ഗുണനിലവാര പരിശോധന (സെൻസറി ചെക്ക്‌ലിസ്റ്റ്)' : 'Joint Sensory Quality Inspection Checklist',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
              ),
              const SizedBox(height: 6),
              const Text(
                'Both donor kitchen lead and receiver driver must verify the following before physical transfer:',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 14),

              _buildSensoryCheckTile('smell', 'Aroma & Smell Check', 'Fresh scent, zero foul or rancid odor, consistent with fresh cooking.'),
              _buildSensoryCheckTile('appearance', 'Visual & Texture Inspection', 'No discoloration, curdling, slimy texture, or foreign particles.'),
              _buildSensoryCheckTile('temperature', 'Thermal Holding Check', 'Hot items maintained >60°C or chilled items <5°C in clean carriers.'),
              _buildSensoryCheckTile('clean_vessels', 'Vessel & Cleanliness Standards', 'Clean, sanitised food-grade containers brought for transfer.'),
              const SizedBox(height: 24),

              // Handover Token PIN Display
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: BhojanaColors.cream,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: BhojanaColors.sand),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.key, color: BhojanaColors.terracotta, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isMalayalam ? 'ഡോണർ കൈമാറ്റ രഹസ്യ പിൻ (PIN)' : 'Handover Authentication PIN',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: BhojanaColors.charcoal),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Show this 4-digit code to the receiver to type into their terminal to confirm receipt.',
                            style: TextStyle(fontSize: 12, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: BhojanaColors.darkSidebar,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        activeItem.verificationPin,
                        style: const TextStyle(
                          color: Colors.amberAccent,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Actions: Complete or Report Issue
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                      side: BorderSide(color: Colors.red.shade300),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    icon: const Icon(Icons.report_problem, size: 16),
                    label: Text(isMalayalam ? 'പ്രശ്നം റിപ്പോർട്ട് ചെയ്യുക' : 'Report Issue / No-Show'),
                    onPressed: () async {
                      await DonationRepository.instance.reportIncident(
                        id: activeItem.id,
                        notes: 'Receiver delayed / no-show reported by kitchen lead',
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Incident logged with Bhojana Safety desk.')),
                      );
                    },
                  ),

                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BhojanaColors.elayilaGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: Text(
                      isMalayalam ? 'കൈമാറ്റം പൂർത്തിയായി എന്ന് രേഖപ്പെടുത്തുക' : 'Mark Handover Completed',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: () async {
                      final allPassed = _sensoryChecks.values.every((v) => v);
                      if (!allPassed) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('All sensory checks must pass before completing handover.')),
                        );
                        return;
                      }

                      await DonationRepository.instance.verifyAndCompleteHandover(
                        id: activeItem.id,
                        enteredPin: activeItem.verificationPin,
                        sensoryPassed: true,
                      );

                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isMalayalam
                                ? 'കൈമാറ്റം വിജയകരമായി പൂർത്തിയായി! 80G ടാക്സ് രസീത് തയാറായി.'
                                : 'Handover completed! ${activeItem.servings} meals salvaged. 80G Certificate generated.',
                          ),
                          backgroundColor: BhojanaColors.elayilaGreen,
                        ),
                      );
                      setState(() => _selectedTab = 4);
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

  Widget _buildSensoryCheckTile(String key, String title, String subtitle) {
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
        value: _sensoryChecks[key] ?? false,
        onChanged: (v) => setState(() => _sensoryChecks[key] = v ?? false),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ),
    );
  }

  // =========================================================
  // MODULE 5: IMPACT LEDGER & 80G TAX CERTIFICATES
  // =========================================================
  Widget _buildImpactModule(BuildContext context, List<DonationListing> listings, bool isMalayalam) {
    final completed = listings.where((l) => l.status == DonationStatus.completed).toList();
    final totalMeals = completed.fold<int>(0, (sum, l) => sum + l.servings) + 450;
    final totalKg = (totalMeals * 0.42).toStringAsFixed(1);
    final totalCo2e = (double.parse(totalKg) * 2.5).toStringAsFixed(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isMalayalam ? 'സ്ഥാപനത്തിന്റെ സാമൂഹിക പ്രതിബദ്ധതയും ടാക്സ് രസീതുകളും' : 'Corporate Impact Ledger & 80G Tax Certificates',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
        ),
        const SizedBox(height: 4),
        const Text(
          'Official audit records, environmental CO2e diversion metrics, and CSR compliance receipts.',
          style: TextStyle(fontSize: 13, color: Colors.black54),
        ),
        const SizedBox(height: 20),

        // Impact Metrics Trio
        Row(
          children: [
            _buildImpactStatCard(
              title: isMalayalam ? 'രക്ഷിച്ച ഭക്ഷണപ്പൊതികൾ' : 'Meals Salvaged',
              value: totalMeals.toString(),
              unit: 'portions',
              icon: Icons.soup_kitchen,
              color: BhojanaColors.terracotta,
            ),
            const SizedBox(width: 14),
            _buildImpactStatCard(
              title: isMalayalam ? 'ലാൻഡ്ഫില്ലിൽ നിന്ന് മാറ്റിയ ഭാരം' : 'Weight Diverted',
              value: totalKg,
              unit: 'kg',
              icon: Icons.scale,
              color: BhojanaColors.elayilaGreen,
            ),
            const SizedBox(width: 14),
            _buildImpactStatCard(
              title: isMalayalam ? 'തടഞ്ഞ കാർബൺ പുറന്തള്ളൽ' : 'CO₂e Offset',
              value: totalCo2e,
              unit: 'kg CO₂e',
              icon: Icons.eco,
              color: const Color(0xFF1B5E20),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // 80G Certificate Generation Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: BhojanaColors.sand),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.workspace_premium, color: Colors.amber, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Section 80G Tax Exemption & CSR Certificate',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BhojanaColors.darkSidebar,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.download, size: 16),
                    label: const Text('Download Official PDF'),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Downloading certified 80G Tax Audit Certificate...')),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Issued to: Malabar Spice Convention Hotel • PAN: AABCM8821K\n'
                'In-kind valuation: ₹1,42,800 under CSR Food Salvage & Good Samaritan Circular 2024.\n'
                'Recognized by Ministry of Housing & Urban Affairs (MoHUA) & Ministry of Corporate Affairs, Govt. of India.',
                style: TextStyle(fontSize: 12, height: 1.6, color: Colors.black87),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Completed Listings Ledger
        Text(
          isMalayalam ? 'പൂർത്തിയായ കൈമാറ്റ ചരിത്രം' : 'Audit Trail of Completed Handovers',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
        ),
        const SizedBox(height: 12),
        ...completed.map((item) => _buildCompletedLedgerTile(item)),
      ],
    );
  }

  Widget _buildImpactStatCard({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: BhojanaColors.sand),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: color),
                ),
                const SizedBox(width: 6),
                Text(unit, style: const TextStyle(fontSize: 12, color: Colors.black45)),
              ],
            ),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontSize: 12, color: Colors.black87, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedLedgerTile(DonationListing item) {
    return Container(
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
                  'Handed over to: ${item.recipientNgoName ?? "Registered Shelter"} • ${item.servings} portions • Token #${item.verificationPin}',
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ],
            ),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Viewing receipt for ${item.listingCode}')),
              );
            },
            child: const Text('View Slip', style: TextStyle(fontSize: 11)),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // MODULE 6: ORGANISATION PROFILE & FSSAI TRUST
  // =========================================================
  Widget _buildKitchenProfileModule(BuildContext context, bool isMalayalam) {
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
                      color: BhojanaColors.terracotta,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.business, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Malabar Spice Convention Hotel',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Verified Star Category Hotel & Convention Center',
                          style: TextStyle(fontSize: 13, color: Colors.black54),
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
                        Text('FSSAI VERIFIED', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 32),

              _buildProfileRow('FSSAI Central Licence', '11321008000452 (Valid until Nov 2027)'),
              _buildProfileRow('Kitchen Category', 'Hotel & Banquet Facility (Capacity > 1000 meals/day)'),
              _buildProfileRow('Kitchen Address', 'Civil Station Road, near InfoPark Phase 1, Kakkanad, Kochi, India 682030'),
              _buildProfileRow('Loading Bay Instructions', 'Rear Gate #2 - Direct Cargo Ramp to Commercial Kitchen Service Deck'),
              _buildProfileRow('Executive Chef / Lead', 'Chef Faizal Rahman (+91 98470 12345)'),
              _buildProfileRow('Safety Lead', 'Rajan Pillai (Hygiene Officer #HY-992)'),
              _buildProfileRow('Multi-Staff Logins', '3 active terminal seats (Lead Chef, Sous Chef, Dispatch)'),

              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BhojanaColors.terracotta,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Update Loading Bay Coordinates & Contact'),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Kitchen profile update mode.')),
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
  // MODULE 7: FSSAI SAFETY & LEGAL IMMUNITY
  // =========================================================
  Widget _buildSafetyModule(BuildContext context, bool isMalayalam) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 800),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isMalayalam ? 'FSSAI ഭക്ഷ്യ സുരക്ഷാ മാനദണ്ഡങ്ങളും നിയമ സംരക്ഷണവും' : 'FSSAI Food Safety Norms & Legal Immunity Shield',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
          ),
          const SizedBox(height: 4),
          const Text(
            'Official guidelines ensuring zero contamination and total legal protection for bona fide food donors.',
            style: TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 20),

          // Indian Good Samaritan Legal Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.green.shade300),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.gavel, color: BhojanaColors.elayilaGreen, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Indian Good Samaritan Food Donation Legal Immunity',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: BhojanaColors.elayilaGreen),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Under national FSSAI regulations and Indian Food Safety norms, food donors donating surplus in good faith with due care cannot be held civilly or criminally liable for unforeseen incidents. Bhojana\'s digital declaration and PIN handshake serve as statutory proof of clean handover.',
                        style: TextStyle(fontSize: 12, height: 1.5, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // What Can & Cannot be Donated
          Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'What Can & Cannot Be Donated',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                  ),
                  SizedBox(height: 12),
                  Text('• Cooked hot food held above 60°C in food-grade insulated vessels (Approved)', style: TextStyle(fontSize: 12, color: Colors.green)),
                  SizedBox(height: 6),
                  Text('• Bakery bread and dry packaged products within best-before dates (Approved)', style: TextStyle(fontSize: 12, color: Colors.green)),
                  SizedBox(height: 6),
                  Text('• Leftover food from individual customer plates / open buffet tables (Strictly Prohibited)', style: TextStyle(fontSize: 12, color: Colors.red)),
                  SizedBox(height: 6),
                  Text('• Raw seafood or unpasteurized dairy without active cold-chain (Strictly Prohibited)', style: TextStyle(fontSize: 12, color: Colors.red)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
