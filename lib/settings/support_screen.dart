import 'package:flutter/material.dart';
import '../utils/theme_provider.dart';
class SupportScreen extends StatelessWidget {
  const SupportScreen({Key? key}) : super(key: key);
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
          'Aide & Support',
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
          _buildSection(
            title: 'FAQ',
            items: [
              _buildFaqItem(
                'Comment réserver un trajet ?',
                'Pour réserver un trajet, accédez à l\'écran des réservations, sélectionnez un trajet disponible et suivez les étapes de réservation.',
              ),
              _buildFaqItem(
                'Comment annuler une réservation ?',
                'Vous pouvez annuler votre réservation depuis l\'écran de vos réservations en cours. Des frais peuvent s\'appliquer selon le moment de l\'annulation.',
              ),
              _buildFaqItem(
                'Comment contacter le chauffeur ?',
                'Une fois votre réservation confirmée, vous pouvez contacter le chauffeur via la messagerie intégrée dans l\'application.',
              ),
              _buildFaqItem(
                'Comment modifier mes informations ?',
                'Accédez à votre profil depuis l\'écran des paramètres pour modifier vos informations personnelles.',
              ),
              _buildFaqItem(
                'Comment signaler un problème ?',
                'Utilisez la fonction "Signaler un problème" dans l\'écran de support ou contactez-nous directement.',
              ),
            ],
          ),
          const SizedBox(height: 32),
          _buildSection(
            title: 'Nous Contacter',
            items: [
              _buildContactItem(
                Icons.phone_outlined,
                'Service Client',
                '+216 XX XXX XXX',
                Colors.greenAccent,
              ),
              _buildContactItem(
                Icons.email_outlined,
                'Email Support',
                'support@wayfaro.com',
                Colors.blueAccent,
              ),
              _buildContactItem(
                Icons.message_outlined,
                'Chat en direct',
                'Disponible 24/7',
                Colors.orangeAccent,
              ),
              _buildContactItem(
                Icons.location_on_outlined,
                'Bureau principal',
                'Tunis, Tunisie',
                Colors.purpleAccent,
              ),
            ],
          ),
          const SizedBox(height: 32),
          _buildSection(
            title: 'Actions Rapides',
            items: [
              _buildQuickActionItem(
                Icons.bug_report_outlined,
                'Signaler un bug',
                'Rapporter un problème technique',
                RydyColors.textColor,
              ),
              _buildQuickActionItem(
                Icons.feedback_outlined,
                'Donner un avis',
                'Partager votre expérience',
                Colors.amber,
              ),
              _buildQuickActionItem(
                Icons.help_outline,
                'Guide d\'utilisation',
                'Tutoriels et astuces',
                Colors.tealAccent,
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
  Widget _buildSection({
    required String title,
    required List<Widget> items,
  }) {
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
        ...items,
      ],
    );
  }
  Widget _buildFaqItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Theme(
        data: ThemeData(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          title: Text(
            question,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: RydyColors.textColor,
            ),
          ),
          iconColor: RydyColors.textColor,
          collapsedIconColor: RydyColors.subText,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Text(
                answer,
                style: TextStyle(
                  color: RydyColors.subText,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildContactItem(
    IconData icon,
    String title,
    String subtitle,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
  Widget _buildQuickActionItem(
    IconData icon,
    String title,
    String subtitle,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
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