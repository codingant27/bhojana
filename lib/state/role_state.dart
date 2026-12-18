import 'package:flutter/material.dart';
import '../services/donation_repository.dart';
import '../theme/bhojana_theme.dart';

// ==========================================
// CENTRALIZED BHOJANA ROLE & APP STATE
// ==========================================
class BhojanaRoleState {
  static ValueNotifier<String> get activeRole => DonationRepository.instance.activeRoleNotifier;
  static ValueNotifier<bool> get isMalayalam => DonationRepository.instance.isMalayalamNotifier;
  static final ValueNotifier<bool> showWebsiteLanding = ValueNotifier<bool>(true);

  static bool get isDonor => activeRole.value == 'Donor';
  static bool get isReceiver => activeRole.value == 'Community Receiver';

  static void switchRole(BuildContext context, String newRole) {
    if (activeRole.value == newRole) return;
    DonationRepository.instance.setActiveRole(newRole);

    try {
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
    } catch (_) {
      // In tests where ScaffoldMessenger might not be in scope
    }
  }

  static void toggleRole(BuildContext context) {
    final next = isDonor ? 'Community Receiver' : 'Donor';
    switchRole(context, next);
  }

  static void toggleLanguage() {
    DonationRepository.instance.toggleLanguage();
  }

  static void openAppPortal() {
    showWebsiteLanding.value = false;
  }

  static void openWebsite() {
    showWebsiteLanding.value = true;
  }
}
