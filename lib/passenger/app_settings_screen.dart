import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme_provider.dart';
class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({Key? key}) : super(key: key);
  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}
class _AppSettingsScreenState extends State<AppSettingsScreen> {
  static const String _kSoundsEnabled = 'settings_sounds_enabled';
  static const String _kNavigationProvider = 'settings_navigation_provider';
  static const String _kAccessibilityLargeText = 'settings_access_large_text';
  static const String _kAccessibilityHighContrast = 'settings_access_high_contrast';
  static const String _kCommunicationMethod = 'settings_comm_method';
  static const String _kNightMode = 'settings_night_mode';
  static const String _kFollowMyRideEnabled = 'settings_follow_my_ride_enabled';
  static const String _kEmergencyPhone = 'settings_emergency_phone';
  static const String _kSpeedLimit = 'settings_speed_limit';
  static const String _kDataSharing911 = 'settings_data_sharing_911';
  static const String _kRideCheckEnabled = 'settings_ridecheck_enabled';
  static const String _kAutoRecordRide = 'settings_auto_record_enabled';
  bool _soundsEnabled = true;
  String _navigationProvider = 'Google Maps';
  bool _largeText = false;
  bool _highContrast = false;
  String _communicationMethod = 'SMS';
  bool _nightMode = false;
  bool _followMyRideEnabled = false;
  String _emergencyPhone = '';
  double _speedLimit = 90; 
  bool _dataSharing911 = false;
  bool _rideCheckEnabled = true;
  bool _autoRecordRide = false;
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _soundsEnabled = prefs.getBool(_kSoundsEnabled) ?? _soundsEnabled;
      _navigationProvider = prefs.getString(_kNavigationProvider) ?? _navigationProvider;
      _largeText = prefs.getBool(_kAccessibilityLargeText) ?? _largeText;
      _highContrast = prefs.getBool(_kAccessibilityHighContrast) ?? _highContrast;
      _communicationMethod = prefs.getString(_kCommunicationMethod) ?? _communicationMethod;
      _nightMode = prefs.getBool(_kNightMode) ?? _nightMode;
      _followMyRideEnabled = prefs.getBool(_kFollowMyRideEnabled) ?? _followMyRideEnabled;
      _emergencyPhone = prefs.getString(_kEmergencyPhone) ?? _emergencyPhone;
      _speedLimit = prefs.getDouble(_kSpeedLimit) ?? _speedLimit;
      _dataSharing911 = prefs.getBool(_kDataSharing911) ?? _dataSharing911;
      _rideCheckEnabled = prefs.getBool(_kRideCheckEnabled) ?? _rideCheckEnabled;
      _autoRecordRide = prefs.getBool(_kAutoRecordRide) ?? _autoRecordRide;
    });
  }
  Future<void> _saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }
  Future<void> _saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }
  Future<void> _saveDouble(String key, double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(key, value);
  }
  @override
  Widget build(BuildContext context) {
    final Color cardBg = RydyColors.cardBg;
    final Color darkBg = RydyColors.darkBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: darkBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'App Settings',
          style: TextStyle(
            color: RydyColors.textColor,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        toolbarHeight: 60,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 0),
        children: [
          const SizedBox(height: 12),
          _SectionHeader('General'),
          _SettingsCard(
            children: [
              _SettingsToggle(
                icon: Icons.volume_up,
                title: 'Sounds & Voice',
                value: _soundsEnabled,
                onChanged: (v) {
                  setState(() => _soundsEnabled = v);
                  _saveBool(_kSoundsEnabled, v);
                },
              ),
                    _SettingsItem(
                      icon: Icons.navigation,
                      title: 'Navigation',
                trailing: Text(_navigationProvider, style: TextStyle(color: subText, fontWeight: FontWeight.w600)),
                onTap: () async {
                  final choice = await _pickFromOptions(context, 'Navigation', ['Google Maps', 'Apple Maps', 'Waze']);
                  if (choice != null) {
                    setState(() => _navigationProvider = choice);
                    _saveString(_kNavigationProvider, choice);
                  }
                },
                    ),
              _SettingsToggle(
                icon: Icons.format_size,
                title: 'Large Text',
                value: _largeText,
                onChanged: (v) {
                  setState(() => _largeText = v);
                  _saveBool(_kAccessibilityLargeText, v);
                },
              ),
              _SettingsToggle(
                icon: Icons.contrast,
                title: 'High Contrast',
                value: _highContrast,
                onChanged: (v) {
                  setState(() => _highContrast = v);
                  _saveBool(_kAccessibilityHighContrast, v);
                },
              ),
              _SettingsItem(
                icon: Icons.message,
                title: 'Communication',
                trailing: Text(_communicationMethod, style: TextStyle(color: subText, fontWeight: FontWeight.w600)),
                onTap: () async {
                  final choice = await _pickFromOptions(context, 'Communication', ['SMS', 'Call', 'WhatsApp']);
                  if (choice != null) {
                    setState(() => _communicationMethod = choice);
                    _saveString(_kCommunicationMethod, choice);
                  }
                },
              ),
              _SettingsToggle(
                icon: Icons.nightlight_round,
                title: 'Night Mode',
                value: _nightMode,
                onChanged: (v) async {
                  setState(() => _nightMode = v);
                  await _saveBool(_kNightMode, v);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Night mode ${v ? 'enabled' : 'disabled'}')),
                    );
                  }
                },
              ),
                  ],
                ),
                const SizedBox(height: 18),
                _SectionHeader('Safety & Sharing'),
                _SettingsCard(
                  children: [
              _SettingsToggle(
                icon: Icons.wifi,
                title: 'Follow My Ride',
                value: _followMyRideEnabled,
                onChanged: (v) {
                  setState(() => _followMyRideEnabled = v);
                  _saveBool(_kFollowMyRideEnabled, v);
                },
              ),
              _SettingsItem(
                icon: Icons.phone,
                title: 'Emergency Contact',
                trailing: Text(_emergencyPhone.isEmpty ? 'Not set' : _emergencyPhone, style: TextStyle(color: subText, fontWeight: FontWeight.w600)),
                onTap: () async {
                  final value = await _promptText(context, 'Emergency Contact', 'Enter phone number', initial: _emergencyPhone, keyboardType: TextInputType.phone);
                  if (value != null) {
                    setState(() => _emergencyPhone = value);
                    _saveString(_kEmergencyPhone, value);
                  }
                },
              ),
              _SettingsItem(
                icon: Icons.speed,
                title: 'Speed Limit',
                trailing: Text('${_speedLimit.toInt()} km/h', style: TextStyle(color: subText, fontWeight: FontWeight.w600)),
                onTap: () async {
                  final newValue = await _pickSpeedLimit(context, _speedLimit);
                  if (newValue != null) {
                    setState(() => _speedLimit = newValue);
                    _saveDouble(_kSpeedLimit, newValue);
                  }
                },
              ),
              _SettingsToggle(
                icon: Icons.shield,
                title: '911 Data Sharing',
                value: _dataSharing911,
                onChanged: (v) {
                  setState(() => _dataSharing911 = v);
                  _saveBool(_kDataSharing911, v);
                },
              ),
              _SettingsToggle(
                icon: Icons.security,
                title: 'RideCheck',
                value: _rideCheckEnabled,
                onChanged: (v) {
                  setState(() => _rideCheckEnabled = v);
                  _saveBool(_kRideCheckEnabled, v);
                },
              ),
              _SettingsToggle(
                icon: Icons.videocam,
                title: 'Record My Ride',
                value: _autoRecordRide,
                onChanged: (v) {
                  setState(() => _autoRecordRide = v);
                  _saveBool(_kAutoRecordRide, v);
                },
              ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
  Future<String?> _pickFromOptions(BuildContext context, String title, List<String> options) async {
    return await showModalBottomSheet<String>(
      context: context,
      backgroundColor: RydyColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Text(title, style: const TextStyle(color: RydyColors.textColor, fontWeight: FontWeight.bold, fontSize: 18)),
              const Divider(height: 20, color: RydyColors.darkBg),
              for (final opt in options)
                ListTile(
                  title: Text(opt, style: const TextStyle(color: RydyColors.textColor)),
                  onTap: () => Navigator.pop(ctx, opt),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
  Future<String?> _promptText(BuildContext context, String title, String hint, {String initial = '', TextInputType keyboardType = TextInputType.text}) async {
    final controller = TextEditingController(text: initial);
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: RydyColors.cardBg,
          title: Text(title, style: const TextStyle(color: RydyColors.textColor)),
          content: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(color: RydyColors.textColor),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: RydyColors.subText),
              enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: RydyColors.subText)),
              focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: RydyColors.textColor)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: RydyColors.subText)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Save', style: TextStyle(color: RydyColors.textColor)),
            ),
          ],
        );
      },
    );
    return result == null || result.isEmpty ? null : result;
  }
  Future<double?> _pickSpeedLimit(BuildContext context, double current) async {
    double temp = current;
    final result = await showModalBottomSheet<double>(
      context: context,
      backgroundColor: RydyColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Speed Limit', style: TextStyle(color: RydyColors.textColor, fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 12),
                  Text('${temp.toInt()} km/h', style: const TextStyle(color: RydyColors.textColor, fontWeight: FontWeight.w600, fontSize: 16)),
                  Slider(
                    value: temp,
                    min: 30,
                    max: 140,
                    divisions: 110,
                    activeColor: RydyColors.textColor,
                    inactiveColor: RydyColors.subText,
                    onChanged: (v) => setModalState(() => temp = v),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel', style: TextStyle(color: RydyColors.subText)),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, temp),
                        child: const Text('Save', style: TextStyle(color: RydyColors.textColor)),
                      ),
                    ],
                  )
                ],
              ),
            );
          },
        );
      },
    );
    return result;
  }
}
class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 0, 8),
      child: Text(
        title,
        style: TextStyle(
          color: RydyColors.subText,
          fontWeight: FontWeight.bold,
          fontSize: 15,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: RydyColors.cardBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                color: RydyColors.darkBg.withOpacity(0.18),
                height: 0,
                thickness: 1,
                indent: 18,
                endIndent: 18,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}
class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback onTap;
  const _SettingsItem({required this.icon, required this.title, this.trailing, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Row(
            children: [
              Icon(icon, color: subText, size: 28),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 17),
                ),
              ),
              if (trailing != null) ...[
                trailing!,
                const SizedBox(width: 8),
              ],
              Icon(Icons.chevron_right, color: subText, size: 22),
            ],
          ),
        ),
      ),
    );
  }
} 
class _SettingsToggle extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SettingsToggle({required this.icon, required this.title, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Icon(icon, color: subText, size: 28),
          const SizedBox(width: 20),
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 17),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: RydyColors.textColor,
          ),
        ],
      ),
    );
  }
}