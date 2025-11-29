import 'package:flutter/material.dart';
import '../utils/theme_provider.dart';
class DriverDocumentsScreen extends StatelessWidget {
  const DriverDocumentsScreen({Key? key}) : super(key: key);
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
          'Documents',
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
          Container(
            color: cardBg,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.directions_car, color: textColor, size: 32),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Need a car? Browse available options',
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Our vehicle partners offer affordable and flexible rental car offers. Find the right one for you.',
                        style: TextStyle(color: subText, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: () {},
                        child: Text(
                          'See offers',
                          style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.help_outline, color: subText, size: 28),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Text(
              'Driver requirements',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _DocumentCard(
            title: 'Background Check',
            completed: true,
          ),
          _DocumentCard(
            title: "Minnesota or Wisconsin Driver's License",
            completed: true,
          ),
          _DocumentCard(
            title: 'City Knowledge Survey',
            completed: true,
          ),
          _DocumentCard(
            title: 'Profile Photo',
            completed: false,
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Text(
              'Kia K5 •••••',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _DocumentCard(
            title: 'Vehicle Insurance',
            completed: true,
            subtitle: 'Effective Mar 20',
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
class _DocumentCard extends StatelessWidget {
  final String title;
  final bool completed;
  final String? subtitle;
  const _DocumentCard({required this.title, required this.completed, this.subtitle});
  @override
  Widget build(BuildContext context) {
    final Color cardBg = RydyColors.cardBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: completed ? cardBg.withOpacity(0.18) : cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: completed ? cardBg.withOpacity(0.18) : cardBg, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  completed ? 'Completed' : 'Missing',
                  style: TextStyle(
                    color: completed ? subText : Colors.redAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2.0),
                    child: Text(
                      'Effective $subtitle',
                      style: TextStyle(color: subText, fontSize: 13),
                    ),
                  ),
                Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          completed
              ? Icon(Icons.check_circle, color: Colors.greenAccent, size: 28)
              : ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cardBg,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  ),
                  child: Text('Complete', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
                ),
        ],
      ),
    );
  }
} 