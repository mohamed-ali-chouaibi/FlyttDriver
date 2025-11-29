import 'package:flutter/material.dart';
import '../utils/theme_provider.dart';
class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({Key? key}) : super(key: key);
  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}
class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _locationSharing = true;
  bool _dataCollection = true;
  bool _personalizedAds = false;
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
          'Privacy',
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
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
        children: [
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Privacy Settings', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 18),
                  _PrivacyToggle(
                    label: 'Location Sharing',
                    value: _locationSharing,
                    onChanged: (val) => setState(() => _locationSharing = val),
                  ),
                  const SizedBox(height: 10),
                  _PrivacyToggle(
                    label: 'Data Collection',
                    value: _dataCollection,
                    onChanged: (val) => setState(() => _dataCollection = val),
                  ),
                  const SizedBox(height: 10),
                  _PrivacyToggle(
                    label: 'Personalized Ads',
                    value: _personalizedAds,
                    onChanged: (val) => setState(() => _personalizedAds = val),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text('Your Data', style: TextStyle(color: subText, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: cardBg,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text('Download My Data', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.withOpacity(0.85),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Delete My Account', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
class _PrivacyToggle extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _PrivacyToggle({required this.label, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.w500, fontSize: 16)),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: textColor,
          inactiveThumbColor: subText,
          inactiveTrackColor: subText.withOpacity(0.25),
        ),
      ],
    );
  }
} 