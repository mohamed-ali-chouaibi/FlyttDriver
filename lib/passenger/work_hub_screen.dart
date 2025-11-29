import 'package:flutter/material.dart';
import '../utils/theme_provider.dart';
import 'package:flutter/cupertino.dart';
class WorkHubScreen extends StatefulWidget {
  final bool initialPetEnabled;
  final ValueChanged<bool>? onPetEnabledChanged;
  const WorkHubScreen({Key? key, this.initialPetEnabled = false, this.onPetEnabledChanged}) : super(key: key);
  @override
  State<WorkHubScreen> createState() => _WorkHubScreenState();
}
class _WorkHubScreenState extends State<WorkHubScreen> {
  bool foodEnabled = false;
  bool petEnabled = false;
  bool packageEnabled = false;
  @override
  void initState() {
    super.initState();
    petEnabled = widget.initialPetEnabled;
  }
  void _onPetSwitchChanged(bool val) {
    setState(() => petEnabled = val);
    if (widget.onPetEnabledChanged != null) {
      widget.onPetEnabledChanged!(val);
    }
    Navigator.of(context).pop(val); 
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
          onPressed: () => Navigator.of(context).pop(petEnabled),
        ),
        title: const Text(
          'Work Center',
          style: TextStyle(
            color: RydyColors.textColor,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        toolbarHeight: 60,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              color: darkBg,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                children: [
                  _WorkHubCard(
                    title: 'Get more food delivery opportunities',
                    subtitle: 'Sign up for the Plus Card and expand your earning possibilities',
                    icon: Icons.delivery_dining,
                    switchValue: foodEnabled,
                    onSwitchChanged: null, 
                    textColor: textColor,
                    subText: subText,
                    cardBg: cardBg,
                  ),
                  _WorkHubCard(
                    title: 'Earn more on pet-friendly trips',
                    subtitle: 'Now you can give rides to people and their pets.',
                    icon: Icons.pets,
                    switchValue: petEnabled,
                    onSwitchChanged: _onPetSwitchChanged, 
                    textColor: textColor,
                    subText: subText,
                    cardBg: cardBg,
                  ),
                  _WorkHubCard(
                    title: 'Deliver packages and parcels',
                    subtitle: 'Enable package delivery to earn more by delivering parcels.',
                    icon: Icons.local_shipping,
                    switchValue: packageEnabled,
                    onSwitchChanged: null, 
                    textColor: textColor,
                    subText: subText,
                    cardBg: cardBg,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _WorkHubCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData? icon;
  final Widget? image;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitchChanged;
  final Color textColor;
  final Color subText;
  final Color cardBg;
  const _WorkHubCard({
    required this.title,
    required this.subtitle,
    this.icon,
    this.image,
    this.switchValue,
    this.onSwitchChanged,
    required this.textColor,
    required this.subText,
    required this.cardBg,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (image != null)
            image!
          else if (icon != null)
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: cardBg.withOpacity(0.13),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: textColor, size: 32),
            ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: subText,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          if (switchValue != null && onSwitchChanged != null)
            CupertinoSwitch(
              value: switchValue!,
              onChanged: onSwitchChanged,
              activeColor: textColor,
              trackColor: cardBg.withOpacity(0.4),
            ),
        ],
      ),
    );
  }
} 