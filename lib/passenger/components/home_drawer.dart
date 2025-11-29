import 'package:flutter/material.dart';
import '../../utils/app_localizations.dart';
import '../passenger_history_screen.dart';
import '../passenger_profile_screen.dart';
import '../payment_screen.dart';
import '../../settings/support_screen.dart';
import '../../settings/about_screen.dart';
import '../../utils/theme_provider.dart';
import '../../driver/driver_subscription_screen.dart';
class HomeDrawer extends StatelessWidget {
  final Map<String, dynamic>? userData;
  final VoidCallback onProfileTap;
  final VoidCallback onWalletTap;
  final VoidCallback onEarningsTap;
  final VoidCallback onTripsTap;
  final VoidCallback onAccountTap;
  final VoidCallback onSupportTap;
  final VoidCallback onAboutTap;
  final VoidCallback onSubscriptionTap;
  const HomeDrawer({
    Key? key,
    required this.userData,
    required this.onProfileTap,
    required this.onWalletTap,
    required this.onEarningsTap,
    required this.onTripsTap,
    required this.onAccountTap,
    required this.onSupportTap,
    required this.onAboutTap,
    required this.onSubscriptionTap,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: RydyColors.darkBg,
      elevation: 16,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 36, left: 20, right: 20, bottom: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: RydyColors.cardBg,
                  backgroundImage: userData != null && userData!['profile_image_url'] != null && (userData!['profile_image_url'] as String).isNotEmpty
                      ? NetworkImage(userData!['profile_image_url'])
                      : null,
                  child: (userData == null || userData!['profile_image_url'] == null || (userData!['profile_image_url'] as String).isEmpty)
                      ? Icon(Icons.person, color: Colors.grey[500], size: 36)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userData != null
                            ? (userData!['name'] ?? userData!['full_name'] ?? 'Mr')
                            : 'Mr',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white, letterSpacing: -0.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        userData != null && (userData!['email'] ?? '').toString().isNotEmpty
                            ? userData!['email']
                              : AppLocalizations.of(context).translate('my_account'),
                        style: TextStyle(
                          color: userData != null && (userData!['email'] ?? '').toString().isNotEmpty ? Colors.white70 : Colors.greenAccent,
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFFF2F2F2), thickness: 1, height: 0),
          _drawerItem(icon: Icons.person_outline_rounded, label: AppLocalizations.of(context).translate('profile'), onTap: onProfileTap),
          _drawerItem(icon: Icons.credit_card_rounded, label: AppLocalizations.of(context).translate('wallet'), onTap: onWalletTap),
          _drawerItem(icon: Icons.local_offer_outlined, label: AppLocalizations.of(context).translate('earnings'), onTap: onEarningsTap),
          _drawerItem(icon: Icons.calendar_today_rounded, label: AppLocalizations.of(context).translate('my_trips'), onTap: onTripsTap),
          _drawerItem(icon: Icons.settings_outlined, label: AppLocalizations.of(context).translate('account'), onTap: onAccountTap),
          _drawerItem(icon: Icons.star_rounded, label: AppLocalizations.of(context).translate('driver_subscriptions'), onTap: onSubscriptionTap),
          _drawerItem(icon: Icons.help_outline_rounded, label: AppLocalizations.of(context).translate('support'), onTap: onSupportTap),
          _drawerItem(icon: Icons.info_outline_rounded, label: AppLocalizations.of(context).translate('about'), onTap: onAboutTap),
          const SizedBox(height: 18),
        ],
      ),
    );
  }
}
Widget _drawerItem({required IconData icon, required String label, String? subtitle, required VoidCallback onTap}) {
  return ListTile(
    leading: Icon(icon, color: Colors.white, size: 26),
    title: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 17)),
    subtitle: subtitle != null ? Text(subtitle, style: TextStyle(color: Colors.white54, fontSize: 14)) : null,
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    hoverColor: RydyColors.cardBg,
    splashColor: RydyColors.cardBg,
    minLeadingWidth: 32,
  );
} 