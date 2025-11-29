import 'package:flutter/material.dart';
import '../utils/theme_provider.dart';
class AboutScreen extends StatelessWidget {
  const AboutScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RydyColors.darkBg,
      appBar: AppBar(
        backgroundColor: RydyColors.darkBg,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: RydyColors.darkBg,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(Icons.arrow_back, color: RydyColors.textColor),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          'À propos',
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: RydyColors.cardBg,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: RydyColors.textColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.directions_car_rounded,
                    size: 60,
                    color: RydyColors.textColor,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Wayfaro',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: RydyColors.textColor,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    fontSize: 16,
                    color: RydyColors.subText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Votre partenaire de mobilité intelligent',
                  style: TextStyle(
                    fontSize: 14,
                    color: RydyColors.subText,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildSection(
            'Informations légales',
            [
              _buildInfoItem(
                'Conditions d\'utilisation',
                'Consultez nos conditions générales d\'utilisation',
                Icons.description_outlined,
                RydyColors.textColor,
              ),
              _buildInfoItem(
                'Politique de confidentialité',
                'Comment nous protégeons vos données',
                Icons.privacy_tip_outlined,
                Colors.blueAccent,
              ),
              _buildInfoItem(
                'Licences',
                'Licences des logiciels tiers',
                Icons.file_copy_outlined,
                Colors.greenAccent,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            'Application',
            [
              _buildInfoItem(
                'Développeur',
                'Wayfaro Team',
                Icons.code_rounded,
                Colors.purpleAccent,
              ),
              _buildInfoItem(
                'Année de création',
                '2024',
                Icons.calendar_today_outlined,
                Colors.orangeAccent,
              ),
              _buildInfoItem(
                'Pays',
                'Tunisie',
                Icons.location_on_outlined,
                Colors.redAccent,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            'Réseaux sociaux',
            [
              _buildSocialItem(
                'Facebook',
                '@wayfaroapp',
                Icons.facebook_rounded,
                Colors.blue,
              ),
              _buildSocialItem(
                'Instagram',
                '@wayfaro',
                Icons.camera_alt_rounded,
                Colors.purple,
              ),
              _buildSocialItem(
                'Twitter',
                '@wayfaro',
                Icons.flutter_dash_rounded,
                Colors.lightBlue,
              ),
              _buildSocialItem(
                'LinkedIn',
                '@wayfaro',
                Icons.work_outline,
                Colors.blue.shade700,
              ),
            ],
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: RydyColors.cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: RydyColors.subText.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Text(
                  '© 2024 Wayfaro',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: RydyColors.textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tous droits réservés',
                  style: TextStyle(
                    fontSize: 14,
                    color: RydyColors.subText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
  Widget _buildSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: RydyColors.textColor,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: RydyColors.textColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: RydyColors.cardBg,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: items,
          ),
        ),
      ],
    );
  }
  Widget _buildInfoItem(String title, String subtitle, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: RydyColors.subText.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color,
            size: 28,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: RydyColors.textColor,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: RydyColors.subText,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: RydyColors.darkBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.arrow_forward_ios_rounded,
            color: RydyColors.subText,
            size: 16,
          ),
        ),
      ),
    );
  }
  Widget _buildSocialItem(
    String platform,
    String handle,
    IconData icon,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: RydyColors.subText.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color,
            size: 28,
          ),
        ),
        title: Text(
          platform,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: RydyColors.textColor,
          ),
        ),
        subtitle: Text(
          handle,
          style: TextStyle(
            color: RydyColors.subText,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.arrow_forward_ios_rounded,
            color: color,
            size: 16,
          ),
        ),
      ),
    );
  }
} 