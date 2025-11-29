import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'passenger_history_screen.dart';
import 'passenger_messages_screen.dart';
import '../settings/support_screen.dart';
import '../settings/about_screen.dart';
import '../settings/personal_info_screen.dart';
import '../settings/communication_preferences_screen.dart';
import '../settings/calendars_screen.dart';
import 'passenger_home_screen.dart';
import '../auth/language_screen.dart';
import '../utils/theme_provider.dart';
import '../settings/security_screen.dart';
import '../utils/app_localizations.dart';
import '../settings/safety_screen.dart';
import 'privacy_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../auth/signup_screen.dart';
import '../settings/pricing_comparison_screen.dart';
import 'dart:ui';
import 'vehicles_management_screen.dart';
import 'work_hub_screen.dart';
import 'driver_documents_screen.dart';
import 'app_settings_screen.dart';
import 'insurance_screen.dart';
Route createFadeRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 400),
  );
}
class PassengerProfileScreen extends StatefulWidget {
  const PassengerProfileScreen({Key? key}) : super(key: key);
  @override
  State<PassengerProfileScreen> createState() => _PassengerProfileScreenState();
}
class _PassengerProfileScreenState extends State<PassengerProfileScreen> {
  int _selectedIndex = 2;
  Map<String, dynamic>? _userData;
  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }
  Future<void> _fetchUserData() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    dynamic response;
    if (user.id.isNotEmpty) {
      response = await Supabase.instance.client
          .from('driver')
          .select()
          .eq('uid', user.id)
          .single();
    } else if (user.phone != null && user.phone!.isNotEmpty) {
      response = await Supabase.instance.client
          .from('driver')
          .select()
          .eq('phone', user.phone!)
          .single();
    } else {
      return;
    }
    setState(() {
      _userData = response;
    });
  }
  Widget _buildHeader() {
    final double rating = _userData != null && _userData!['rating'] != null
        ? (_userData!['rating'] as num).toDouble()
        : 5.0;
    final int rides = _userData != null && _userData!['number_of_rides'] != null
        ? (_userData!['number_of_rides'] as int)
        : 0;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    String? profileImageUrl = _userData != null ? _userData!['profile_image_url'] as String? : null;
    return Container(
      margin: const EdgeInsets.only(top: 32, left: 24, right: 24, bottom: 24),
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDarkMode ? [RydyColors.darkBg, RydyColors.cardBg] : [RydyColors.textColor, RydyColors.subText],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(36),
        boxShadow: [
          BoxShadow(
            color: isDarkMode ? RydyColors.subText.withOpacity(0.10) : RydyColors.subText.withOpacity(0.10),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: RydyColors.textColor, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 44,
              backgroundColor: isDarkMode ? RydyColors.darkBg : RydyColors.textColor,
              backgroundImage: (profileImageUrl != null && profileImageUrl.isNotEmpty)
                  ? NetworkImage(profileImageUrl)
                  : null,
              child: (profileImageUrl == null || profileImageUrl.isEmpty)
                  ? Icon(
                Icons.person_outline,
                color: isDarkMode ? RydyColors.subText : RydyColors.subText,
                size: 44,
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _userData != null ? (_userData!['name'] ?? 'Unknown') : 'Loading...',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? RydyColors.textColor : RydyColors.textColor,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star_rounded, color: RydyColors.textColor, size: 20),
              const SizedBox(width: 4),
              Text(
                rating.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? RydyColors.textColor : RydyColors.textColor,
                ),
              ),
              const SizedBox(width: 18),
              Icon(Icons.directions_car_filled_rounded, color: isDarkMode ? RydyColors.textColor : RydyColors.textColor, size: 18),
              const SizedBox(width: 4),
              Text(
                '$rides rides',
                style: TextStyle(
                  fontSize: 15,
                  color: isDarkMode ? RydyColors.subText : RydyColors.subText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildSettingsSection(String title, List<Widget> children) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10, left: 4),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isDarkMode ? RydyColors.textColor : RydyColors.textColor,
                letterSpacing: 0.5,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: isDarkMode ? RydyColors.darkBg : RydyColors.textColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: isDarkMode ? RydyColors.subText : RydyColors.subText),
              boxShadow: [
                BoxShadow(
                  color: isDarkMode ? RydyColors.subText.withOpacity(0.04) : RydyColors.subText.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
  Widget _buildListItem(IconData icon, String title, {VoidCallback? onTap}) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, size: 26, color: isDarkMode ? RydyColors.textColor : RydyColors.textColor),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: isDarkMode ? RydyColors.textColor : RydyColors.textColor,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: RydyColors.subText),
      minLeadingWidth: 32,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      dense: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      hoverColor: RydyColors.cardBg,
      splashColor: RydyColors.cardBg,
    );
  }
  Widget _buildNavBarItem(int index, IconData icon, String label, VoidCallback onTap) {
    final bool isSelected = _selectedIndex == index;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedIndex = index);
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? (isDarkMode ? RydyColors.darkBg : RydyColors.subText) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? (isDarkMode ? RydyColors.textColor : RydyColors.textColor) : (isDarkMode ? RydyColors.subText : RydyColors.subText),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? (isDarkMode ? RydyColors.textColor : RydyColors.textColor) : (isDarkMode ? RydyColors.subText : RydyColors.subText),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
  String _getLanguageLabel(BuildContext context) {
    final code = AppLocalizations.of(context).locale.languageCode;
    switch (code) {
      case 'en':
        return 'English - US';
      case 'fr':
        return 'Français';
      case 'ar':
        return 'العربية';
      default:
        return 'English - US';
    }
  }
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final Color darkBg = RydyColors.darkBg;
    final Color cardBg = RydyColors.cardBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text('Manager', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 24,)),
          ],
        ),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: darkBg,
            child: IconButton(
              icon: Icon(Icons.arrow_back, color: textColor),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ),
      body: Container(
        color: RydyColors.darkBg,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
          children: [
            _buildHeader(),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const VehiclesManagementScreen()),
                );
              },
              child: Container(
                margin: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                decoration: BoxDecoration(
                  color: RydyColors.cardBg,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: RydyColors.cardBg.withOpacity(0.10),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 28),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: subText.withOpacity(0.13),
                      child: Icon(Icons.directions_car, color: textColor, size: 32),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _userData != null && _userData!['vehicle'] != null
                                ? _userData!['vehicle']
                                : 'Vehicles',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: textColor, letterSpacing: -0.5),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _userData != null && _userData!['vehicle_model'] != null
                                ? _userData!['vehicle_model']
                                : 'Kia K5',
                            style: TextStyle(color: subText, fontWeight: FontWeight.w500, fontSize: 16),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: subText, size: 28),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: cardBg.withOpacity(0.10),
                    blurRadius: 16,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildModernListItem(Icons.work, 'Work Hub', onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const WorkHubScreen()),
                    );
                  }),
                  _divider(),
                  _buildModernListItem(Icons.description, 'Documents', onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const DriverDocumentsScreen()),
                    );
                  }),
                  _divider(),
                  _buildModernListItem(Icons.credit_card, 'Payment'),
                  _divider(),
                  _buildModernListItem(
                    Icons.person_outline,
                    'Manage your account',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const PersonalInfoScreen()),
                      );
                    },
                  ),
                  _divider(),
                  _buildModernListItem(Icons.umbrella, 'Insurance', onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const InsuranceScreen()),
                    );
                  }),
                  _divider(),
                  _buildModernListItem(Icons.lock_outline, 'Privacy', onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const PrivacyScreen()),
                    );
                  }),
                  _divider(),
                  _buildModernListItem(Icons.settings, 'App Settings', onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AppSettingsScreen()),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () async {
                    await Supabase.instance.client.auth.signOut();
                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const SignupScreen()),
                        (route) => false,
                      );
                    }
                  },
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
                      if (states.contains(MaterialState.hovered) || states.contains(MaterialState.pressed)) {
                        return Colors.red.withOpacity(1.0);
                      }
                      return Colors.red.withOpacity(0.75);
                    }),
                    shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                    elevation: MaterialStateProperty.all(0),
                  ),
                  child: const Text(
                    'Sign Out',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _divider() {
    return const Divider(height: 1, color: RydyColors.subText, thickness: 1, indent: 22, endIndent: 22);
  }
  Widget _buildModernListItem(IconData icon, String title, {VoidCallback? onTap}) {
    final Color cardBg = RydyColors.cardBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          if (onTap != null) {
            onTap();
          }
        },
        splashColor: cardBg.withOpacity(0.10),
        highlightColor: cardBg.withOpacity(0.07),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(12),
                child: Icon(icon, size: 28, color: textColor),
              ),
              const SizedBox(width: 22),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: RydyColors.subText),
            ],
          ),
        ),
      ),
    );
  }
} 