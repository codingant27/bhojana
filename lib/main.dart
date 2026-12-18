import 'package:flutter/material.dart';
import 'models/donation.dart';
import 'theme/bhojana_theme.dart';
import 'portals/donor_portal.dart';
import 'portals/receiver_portal.dart';
import 'services/donation_repository.dart';
import 'widgets/listing_image.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DonationRepository.instance.init();
  runApp(const BhojanaApp());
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

  @override
  void initState() {
    super.initState();
    _activeRole = DonationRepository.instance.activeRoleNotifier.value;
    _isMalayalam = DonationRepository.instance.isMalayalamNotifier.value;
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
  final VoidCallback onToggleLanguage;
  final ValueChanged<String> onToggleRole;

  const BhojanaDashboardScreen({
    super.key,
    required this.isMalayalam,
    required this.activeRole,
    required this.onToggleLanguage,
    required this.onToggleRole,
  });

  @override
  State<BhojanaDashboardScreen> createState() => _BhojanaDashboardScreenState();
}

class _BhojanaDashboardScreenState extends State<BhojanaDashboardScreen> {
  bool _showWebsiteLanding = true; // Default to public website view so visitors see the landing page first
  late String _currentRole;
  int _activeNav = 0; // Initial tab passed to the active portal
  String _radarCategoryFilter = 'All Batches';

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
      margin: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 12,
        vertical: 12,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 24 : 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(isDesktop ? 32 : 18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2C5E3B).withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 10,
        children: [
          // Brand & Logo
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: BhojanaColors.terracotta,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: BhojanaColors.terracotta.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Icons.volunteer_activism, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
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
                          fontSize: 19,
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
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'India Zero-Waste Food Rescue',
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 10.5),
                  ),
                ],
              ),
            ],
          ),

          // Center Navigation Links (Desktop)
          if (isDesktop)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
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
            ),

          // Right Actions & Role Switcher
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              // Role Switcher Pill [ 👨‍🍳 Donor | 🤝 Receiver ]
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F6F4),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: BhojanaColors.sand),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => _switchRole('Donor'),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _currentRole == 'Donor' ? BhojanaColors.terracotta : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('👨‍🍳', style: TextStyle(fontSize: 11)),
                            const SizedBox(width: 4),
                            Text(
                              'Donor',
                              style: TextStyle(
                                fontSize: 11.5,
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
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: _currentRole == 'Community Receiver' ? BhojanaColors.elayilaGreen : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🤝', style: TextStyle(fontSize: 11)),
                            const SizedBox(width: 4),
                            Text(
                              'Receiver',
                              style: TextStyle(
                                fontSize: 11.5,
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

              // Language Toggle
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: BhojanaColors.sand),
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: widget.onToggleLanguage,
                child: Text(
                  widget.isMalayalam ? 'Eng' : 'മലയാളം',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                ),
              ),

              // Direct Launch App Portal CTA
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: BhojanaColors.elayilaGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.rocket_launch, size: 14),
                label: const Text(
                  'Open App Portal',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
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
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: BhojanaColors.charcoal,
          textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        ),
        child: Text(label),
      ),
    );
  }

  // ------------------------------------------
  // HERO SECTION (PropelBoard-inspired Glass aesthetic)
  // ------------------------------------------
  Widget _buildWebsiteHero(BuildContext context, bool isDesktop) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE8F2E8), // soft pine-sage atmospheric tint
            Color(0xFFF7F4EC), // warm cream
            Color(0xFFFFFFFF),
          ],
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 16,
        vertical: isDesktop ? 48 : 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            children: [
              // Anti-Delivery / Direct Loading-Bay Warning Pill
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFFCA5A5), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFDC2626).withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.no_crash_outlined, size: 16, color: Color(0xFFB91C1C)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.isMalayalam
                            ? '🚫 വാതിൽപ്പടി ഡെലിവറി ഇല്ല · കിച്ചൺ ലോഡിംഗ് ബേയിൽ നിന്ന് നേരിട്ടുള്ള സെൽഫ്-പിക്കപ്പ് മാത്രം'
                            : '🚫 NO DOORSTEP COURIERS · DIRECT KITCHEN LOADING-BAY SELF-PICKUP ONLY',
                        style: const TextStyle(
                          color: Color(0xFF991B1B),
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),

              // Mission Pill Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: BhojanaColors.elayilaGreen.withValues(alpha: 0.35), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: BhojanaColors.elayilaGreen.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.eco, size: 14, color: BhojanaColors.elayilaGreen),
                    const SizedBox(width: 6),
                    Text(
                      widget.isMalayalam
                          ? 'ഇന്ത്യയിലെ വാണിജ്യ ഭക്ഷ്യ പാഴാക്കൽ വിരുദ്ധ ശൃംഖല'
                          : "INDIA'S COMMERCIAL ZERO-FOOD-WASTE PROTOCOL",
                      style: const TextStyle(
                        color: BhojanaColors.elayilaGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Headline (Modern, Clean Typography)
              Text(
                widget.isMalayalam
                    ? 'ഹോട്ടലുകളിലെയും കാറ്ററിംഗിലെയും മിച്ചഭക്ഷണം പാഴാകില്ല,\n30 സെക്കൻഡിൽ കമ്മ്യൂണിറ്റിയിലേക്ക്.'
                    : "Zero Commercial Kitchen Waste.\nDirect Food Rescue for Modern India.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isDesktop ? 44 : 26,
                  fontWeight: FontWeight.w900,
                  color: BhojanaColors.charcoal,
                  height: 1.15,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 14),

              // Sub-headline
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Text(
                  widget.isMalayalam
                      ? 'ഇന്ത്യയിലെ ഹോട്ടലുകൾ, കാറ്ററർമാർ, കൺവെൻഷൻ സെന്ററുകൾ എന്നിവയിൽ നിന്നുള്ള അധിക ഭക്ഷണം തദ്ദേശീയ പൗരന്മാരിലേക്കും വിതരണ കേന്ദ്രങ്ങളിലേക്കും എത്തിക്കുന്നു. 30 സെക്കൻഡ് സർപ്ലസ് ലിസ്റ്റിംഗ്, 80G ടാക്സ് സർട്ടിഫിക്കറ്റ്, കിച്ചൺ ലോഡിംഗ് ബേയിലെ നേരിട്ടുള്ള സെൽഫ്-പിക്കപ്പ്.'
                      : "India's dedicated protocol connecting hotels, banquets, and commercial kitchens directly to verified community receivers in 30 seconds. Section 80G tax deductions, Good Samaritan immunity, and direct loading-bay pickup.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isDesktop ? 15 : 13.5,
                    color: const Color(0xFF4B5563),
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Direct Action CTAs (User requested direct buttons)
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BhojanaColors.terracotta,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 22 : 18, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 3,
                      shadowColor: BhojanaColors.terracotta.withValues(alpha: 0.35),
                    ),
                    icon: const Icon(Icons.add_circle, size: 18),
                    label: const Text(
                      'Post Surplus Food',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      _switchRole('Donor');
                      setState(() {
                        _showWebsiteLanding = false;
                        _activeNav = 1;
                      });
                    },
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BhojanaColors.elayilaGreen,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 22 : 18, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 3,
                      shadowColor: BhojanaColors.elayilaGreen.withValues(alpha: 0.35),
                    ),
                    icon: const Icon(Icons.radar, size: 18),
                    label: const Text(
                      'Find Surplus Food',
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
                      side: const BorderSide(color: BhojanaColors.sand, width: 1.2),
                      backgroundColor: Colors.white.withValues(alpha: 0.85),
                      foregroundColor: BhojanaColors.charcoal,
                      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 18 : 16, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.emoji_events_outlined, size: 18, color: Color(0xFFD97706)),
                    label: const Text(
                      'View Leaderboard',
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
              const SizedBox(height: 36),

              // ==========================================
              // HERO ARCHITECTURAL VISUAL SHOWCASE CARD
              // (Directly matches PropelBoard's elevated framed showcase card)
              // ==========================================
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2C5E3B).withValues(alpha: 0.12),
                      blurRadius: 30,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(21),
                  child: Stack(
                    children: [
                      // High-res Banquet Feast Photography
                      SizedBox(
                        height: isDesktop ? 360 : 230,
                        width: double.infinity,
                        child: Image.network(
                          'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=1200&auto=format&fit=crop&q=80',
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, err, st) => Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [BhojanaColors.darkSidebar, BhojanaColors.elayilaGreen],
                              ),
                            ),
                            child: const Center(
                              child: Icon(Icons.restaurant, color: Colors.white38, size: 48),
                            ),
                          ),
                        ),
                      ),

                      // Gradient Overlay for Text Legibility
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.25),
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.75),
                              ],
                              stops: const [0.0, 0.4, 1.0],
                            ),
                          ),
                        ),
                      ),

                      // Top Badges (Frosted Glass Chips)
                      Positioned(
                        top: 14,
                        left: 14,
                        right: 14,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.bolt, size: 14, color: Color(0xFFFBBF24)),
                                  SizedBox(width: 5),
                                  Text(
                                    '45-Min Lifeline Active',
                                    style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.verified, size: 14, color: BhojanaColors.elayilaGreen),
                                  SizedBox(width: 5),
                                  Text(
                                    'FSSAI Verified · Loading-Bay Self-Pickup',
                                    style: TextStyle(color: BhojanaColors.charcoal, fontSize: 11, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Bottom Floating Glass Bar
                      Positioned(
                        bottom: 14,
                        left: 14,
                        right: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.90),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: BhojanaColors.terracotta.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.restaurant, color: BhojanaColors.terracotta, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Malabar Spice Convention Hotel',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13.5,
                                        color: BhojanaColors.charcoal,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      isDesktop
                                          ? '120 Hot Vegetarian Dum Biryani Meals · Gate #2 Service Bay · 1.8 km'
                                          : '120 Meals · Gate #2 · 1.8 km',
                                      style: const TextStyle(color: Color(0xFF4B5563), fontSize: 11),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: BhojanaColors.terracotta,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                onPressed: () {
                                  _switchRole('Community Receiver');
                                  setState(() {
                                    _showWebsiteLanding = false;
                                    _activeNav = 0;
                                  });
                                },
                                child: const Text(
                                  'Claim Live Batch ➔',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------
  // KPI STATS BAR (Frosted Glass Cards)
  // ------------------------------------------
  Widget _buildWebsiteKpiBar(BuildContext context, bool isDesktop) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 48 : 16,
        vertical: 28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Wrap(
            spacing: 16,
            runSpacing: 12,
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAF9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: BhojanaColors.charcoal,
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 11.5, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------
  // LIVE RADAR SHOWCASE SECTION (With PropelBoard Floating Filter Tab Bar)
  // ------------------------------------------
  Widget _buildWebsiteLiveRadarSection(BuildContext context, bool isDesktop) {
    final allListings = DonationRepository.instance.listingsNotifier.value;

    // Filter listings based on _radarCategoryFilter
    List<DonationListing> filtered = allListings;
    if (_radarCategoryFilter == 'Hot Meals') {
      filtered = allListings.where((l) => l.foodCategory.toLowerCase().contains('cooked')).toList();
    } else if (_radarCategoryFilter == 'Bakery & Snacks') {
      filtered = allListings.where((l) => l.foodCategory.toLowerCase().contains('bakery') || l.foodCategory.toLowerCase().contains('snack')).toList();
    } else if (_radarCategoryFilter == 'Raw Groceries') {
      filtered = allListings.where((l) => l.foodCategory.toLowerCase().contains('raw') || l.foodCategory.toLowerCase().contains('produce') || l.foodCategory.toLowerCase().contains('grocer')).toList();
    } else if (_radarCategoryFilter == 'Vegetarian') {
      filtered = allListings.where((l) => l.dietaryType == DietaryType.veg).toList();
    }

    final available = filtered.where((l) => l.status == DonationStatus.available).toList();
    final displayBatches = available.isNotEmpty ? available.take(4).toList() : filtered.take(4).toList();

    final categories = ['All Batches', 'Hot Meals', 'Bakery & Snacks', 'Raw Groceries', 'Vegetarian'];

    return Container(
      color: BhojanaColors.cream,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 16,
        vertical: isDesktop ? 54 : 32,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            children: [
              // Section Header
              Text(
                'LIVE SURPLUS RADAR',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: BhojanaColors.elayilaGreen,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Accelerate Your Sustainable Impact',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isDesktop ? 32 : 22,
                  fontWeight: FontWeight.w900,
                  color: BhojanaColors.charcoal,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Freshly declared surplus batches ready for direct loading-bay pickup across India.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 22),

              // ==========================================
              // FLOATING FROSTED GLASS FILTER BAR (PropelBoard style)
              // ==========================================
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: categories.map((cat) {
                      final isSelected = _radarCategoryFilter == cat;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: InkWell(
                          onTap: () => setState(() => _radarCategoryFilter = cat),
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFFF59E0B) : Colors.transparent,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Text(
                              cat,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                color: isSelected ? Colors.white : const Color(0xFF4B5563),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Batches Grid
              LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = isDesktop
                      ? (constraints.maxWidth - 48) / 4
                      : (constraints.maxWidth > 650 ? (constraints.maxWidth - 16) / 2 : constraints.maxWidth);
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: displayBatches.map((listing) => _buildWebsiteRadarCard(listing, cardWidth)).toList(),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Full Radar Direct Link
              TextButton.icon(
                onPressed: () {
                  _switchRole('Community Receiver');
                  setState(() {
                    _showWebsiteLanding = false;
                    _activeNav = 0;
                  });
                },
                style: TextButton.styleFrom(
                  foregroundColor: BhojanaColors.terracotta,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                icon: const Text(
                  'Explore All Live Batches on Radar',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                ),
                label: const Icon(Icons.arrow_forward, size: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWebsiteRadarCard(DonationListing listing, double width) {
    final imageUrl = listingImageUrl(listing);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          _switchRole('Community Receiver');
          setState(() {
            _showWebsiteLanding = false;
            _activeNav = 0;
          });
        },
        child: Container(
          width: width,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Header: Donor Org Name & Live Pulse
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        listing.donorOrgName,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: BhojanaColors.charcoal,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: listing.status == DonationStatus.available ? const Color(0xFF22C55E) : const Color(0xFFF59E0B),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),

              // Inset Photography with Rounded Corners (matching PropelBoard card layout)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  height: 145,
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
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: listing.dietaryType == DietaryType.veg ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            listing.dietaryType.name.toUpperCase(),
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: listing.dietaryType == DietaryType.veg ? const Color(0xFF15803D) : const Color(0xFFB91C1C),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.people_outline, size: 11, color: Colors.white),
                              const SizedBox(width: 3),
                              Text(
                                '${listing.servings} Pax',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10.5, color: Colors.white),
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
                padding: const EdgeInsets.fromLTRB(6, 10, 6, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      listing.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: BhojanaColors.charcoal),
                    ),
                    const SizedBox(height: 6),

                    // Location / District
                    Row(
                      children: [
                        const Icon(Icons.place_outlined, size: 13, color: BhojanaColors.elayilaGreen),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${listing.district} • ${listing.distanceKm} km',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Direct Action Button (Concise, high-impact CTA)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: listing.status == DonationStatus.available ? BhojanaColors.terracotta : const Color(0xFF9CA3AF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        onPressed: () {
                          _switchRole('Community Receiver');
                          setState(() {
                            _showWebsiteLanding = false;
                            _activeNav = 0;
                          });
                        },
                        child: Text(
                          listing.status == DonationStatus.available ? 'Claim Batch (45m)' : 'View Handoff',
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
