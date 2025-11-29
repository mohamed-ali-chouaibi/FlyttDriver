import 'package:flutter/material.dart';
import '../utils/theme_provider.dart';
class RideRequestCard extends StatelessWidget {
  final double fare;
  final dynamic time; 
  final dynamic distance; 
  final String pickup;
  final String destination;
  final VoidCallback onAccept;
  final VoidCallback? onReject;
  final String carType;
  final double rating;
  final int ratingCount;
  final String passengerName;
  final String? profileImageUrl;
  final String currency;
  const RideRequestCard({
    Key? key,
    required this.fare,
    required this.time,
    required this.distance,
    required this.pickup,
    required this.destination,
    required this.onAccept,
    this.onReject,
    this.carType = 'Standard',
    this.rating = 4.9,
    this.ratingCount = 120,
    this.passengerName = 'Jane Cooper',
    this.profileImageUrl,
    this.currency = 'TND',
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final Color darkBg = RydyColors.darkBg;
    final Color cardBg = RydyColors.cardBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    return Container(
      decoration: BoxDecoration(
        color: darkBg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Stack(
        children: [
          if (onReject != null)
          Positioned(
            top: 16,
            right: 16,
            child: GestureDetector(
              onTap: onReject,
              child: Container(
            decoration: BoxDecoration(
              color: cardBg,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.close, color: textColor, size: 20),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: cardBg,
                      backgroundImage: profileImageUrl != null ? NetworkImage(profileImageUrl!) : null,
                      child: profileImageUrl == null 
                          ? Icon(Icons.person, color: subText, size: 24)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            passengerName,
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                      ),
                    ),
                    Row(
                      children: [
                              const Icon(Icons.star, color: Colors.amber, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                rating.toStringAsFixed(1),
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '• $ratingCount rides',
                                style: TextStyle(
                                  color: subText,
                                  fontSize: 14,
                                ),
                              ),
                      ],
                    ),
                  ],
                ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        const Icon(Icons.play_arrow, color: Colors.greenAccent, size: 20),
                        Container(width: 2, height: 20, color: subText.withOpacity(0.3)),
                        const Icon(Icons.location_on, color: Colors.redAccent, size: 20),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pickup,
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            destination,
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSimpleDetail('Fare', '${fare.toStringAsFixed(2)} $currency'),
                    _buildSimpleDetail('Time', '${time is int ? time : time.toString()} min'),
                    _buildSimpleDetail('Distance', '${distance is double ? distance.toStringAsFixed(1) : distance.toString()} km'),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cardBg,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 0,
                    ),
                    child: Text(
                      'Accept',
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildSimpleDetail(String label, String value) {
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: subText,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
} 