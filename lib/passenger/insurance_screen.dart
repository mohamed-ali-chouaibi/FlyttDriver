import 'package:flutter/material.dart';
import '../utils/theme_provider.dart';
class InsuranceScreen extends StatelessWidget {
  const InsuranceScreen({Key? key}) : super(key: key);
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
          'Insurance',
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
              child: Row(
                children: [
                  Icon(Icons.verified_user, color: Colors.greenAccent, size: 38),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Active Insurance', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(height: 4),
                        Text('Policy #: 123456789', style: TextStyle(color: subText, fontSize: 15)),
                        const SizedBox(height: 2),
                        Text('Expires: 2025-03-20', style: TextStyle(color: subText, fontSize: 15)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.greenAccent.withOpacity(0.13),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text('Active', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text('Available Insurance Options', style: TextStyle(color: subText, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const SizedBox(height: 10),
          _InsuranceOptionCard(
            name: 'Standard Coverage',
            description: 'Basic protection for your vehicle and passengers.',
            price: ' 20/month',
            onQuote: () {},
          ),
          _InsuranceOptionCard(
            name: 'Premium Coverage',
            description: 'Enhanced protection with roadside assistance.',
            price: ' 35/month',
            onQuote: () {},
          ),
          _InsuranceOptionCard(
            name: 'Family Plan',
            description: 'Covers multiple vehicles and family members.',
            price: ' 50/month',
            onQuote: () {},
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text('My Claims', style: TextStyle(color: subText, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const SizedBox(height: 10),
          _ClaimItem(date: '2024-01-12', status: 'Approved', amount: ' 250'),
          _ClaimItem(date: '2023-10-03', status: 'Pending', amount: ' 120'),
          _ClaimItem(date: '2023-06-18', status: 'Rejected', amount: ' 300'),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
class _InsuranceOptionCard extends StatelessWidget {
  final String name;
  final String description;
  final String price;
  final VoidCallback onQuote;
  const _InsuranceOptionCard({required this.name, required this.description, required this.price, required this.onQuote});
  @override
  Widget build(BuildContext context) {
    final Color cardBg = RydyColors.cardBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(18),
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
          children: [
            Icon(Icons.policy, color: subText, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(description, style: TextStyle(color: subText, fontSize: 14)),
                  const SizedBox(height: 6),
                  Text(price, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: onQuote,
              style: ElevatedButton.styleFrom(
                backgroundColor: RydyColors.cardBg,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              ),
              child: Text('Get Quote', style: TextStyle(color: RydyColors.textColor, fontWeight: FontWeight.bold, fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }
}
class _ClaimItem extends StatelessWidget {
  final String date;
  final String status;
  final String amount;
  const _ClaimItem({required this.date, required this.status, required this.amount});
  @override
  Widget build(BuildContext context) {
    final Color cardBg = RydyColors.cardBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    Color statusColor;
    switch (status) {
      case 'Approved':
        statusColor = Colors.greenAccent;
        break;
      case 'Pending':
        statusColor = Colors.orangeAccent;
        break;
      case 'Rejected':
        statusColor = Colors.redAccent;
        break;
      default:
        statusColor = subText;
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(Icons.assignment, color: subText, size: 26),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Claim on $date', style: TextStyle(color: textColor, fontWeight: FontWeight.w500, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text('Amount: $amount', style: TextStyle(color: subText, fontSize: 13)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.13),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
} 