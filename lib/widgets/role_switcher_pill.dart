import 'package:flutter/material.dart';
import '../state/role_state.dart';
import '../theme/bhojana_theme.dart';

// ==========================================
// REUSABLE ROLE SWITCHER PILL
// ==========================================
class BhojanaRoleSwitcherPill extends StatelessWidget {
  final VoidCallback? onSwitched;

  const BhojanaRoleSwitcherPill({super.key, this.onSwitched});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: BhojanaRoleState.activeRole,
      builder: (context, currentRole, _) {
        final isDonor = currentRole == 'Donor';
        return Container(
          decoration: BoxDecoration(
            color: BhojanaColors.cream,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: BhojanaColors.sand),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Donor Option
              InkWell(
                onTap: () {
                  BhojanaRoleState.switchRole(context, 'Donor');
                  onSwitched?.call();
                },
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDonor ? BhojanaColors.terracotta : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.restaurant,
                        size: 14,
                        color: isDonor ? Colors.white : BhojanaColors.charcoal,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Donor',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDonor ? Colors.white : BhojanaColors.charcoal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Receiver Option
              InkWell(
                onTap: () {
                  BhojanaRoleState.switchRole(context, 'Community Receiver');
                  onSwitched?.call();
                },
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: !isDonor ? BhojanaColors.elayilaGreen : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.groups,
                        size: 14,
                        color: !isDonor ? Colors.white : BhojanaColors.charcoal,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Receiver',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: !isDonor ? Colors.white : BhojanaColors.charcoal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
