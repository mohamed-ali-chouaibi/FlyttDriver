import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../utils/app_localizations.dart';
import '../../utils/theme_provider.dart';
class SoldeDetailsSheet extends StatelessWidget {
  final double earnings;
  final int rides;
  const SoldeDetailsSheet({required this.earnings, required this.rides});
  @override
  Widget build(BuildContext context) {
    final Color cardBg = RydyColors.cardBg;
    final Color darkBg = RydyColors.darkBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    return Container(
      decoration: BoxDecoration(
        color: darkBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.10), blurRadius: 24, offset: const Offset(0, -4)),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 18),
            decoration: BoxDecoration(
              color: darkBg,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(
            "Today's Earnings",
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              '\$${earnings.toStringAsFixed(2)}',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 32,
                letterSpacing: -1,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.directions_car, color: textColor, size: 26),
                const SizedBox(width: 10),
                Text(
                  '$rides rides today',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: cardBg,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                'Fermer',
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class ProofOfTripStatusSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Color cardBg = RydyColors.cardBg;
    final Color darkBg = RydyColors.darkBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    final now = DateTime.now();
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.10), blurRadius: 24, offset: const Offset(0, -4)),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: darkBg,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Center(
            child: Text(
              'Proof of Trip Status',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Icon(Icons.directions_car, color: subText, size: 28),
              const SizedBox(width: 12),
              Text('In Progress', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 16),
          _tripInfoRow('Driver', 'John Doe', textColor, subText),
          _tripInfoRow('Vehicle', 'Kia K5', textColor, subText),
          _tripInfoRow('Plate', '1234-TN', textColor, subText),
          _tripInfoRow('Current Location', '36.81897, 10.16579', textColor, subText),
          _tripInfoRow('Destination', '36.8065, 10.1815', textColor, subText),
          _tripInfoRow('Time', '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} ${now.day}/${now.month}/${now.year}', textColor, subText),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: cardBg,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text('Close', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
  Widget _tripInfoRow(String label, String value, Color textColor, Color subText) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: TextStyle(color: subText, fontWeight: FontWeight.w500, fontSize: 15))),
          Expanded(child: Text(value, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16))),
        ],
      ),
    );
  }
}
class SurgePlaceDetailsSheet extends StatelessWidget {
  final Map<String, dynamic> surgePlace;
  const SurgePlaceDetailsSheet({required this.surgePlace});
  @override
  Widget build(BuildContext context) {
    final Color cardBg = RydyColors.cardBg;
    final Color darkBg = RydyColors.darkBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    final Color accent = Color(0xFFFF6B1B);
    final surgeMultiplier = surgePlace['surge_multiplier'] as double;
    final demandLevel = surgePlace['demand_level'] as String;
    final estimatedEarnings = surgePlace['estimated_earnings'] as double;
    final activeDrivers = surgePlace['active_drivers'] as int;
    final waitTime = surgePlace['wait_time'] as String;
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.10), blurRadius: 24, offset: const Offset(0, -4)),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: darkBg,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getSurgeColor(surgeMultiplier).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.local_fire_department,
                  color: _getSurgeColor(surgeMultiplier),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      surgePlace['name'],
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    Text(
                      '$demandLevel Demand',
                      style: TextStyle(
                        color: subText,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getSurgeColor(surgeMultiplier),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${surgeMultiplier.toStringAsFixed(1)}x',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _surgeInfoRow('Estimated Earnings', '\$${estimatedEarnings.toStringAsFixed(2)}', Icons.attach_money, textColor, subText),
          _surgeInfoRow('Active Drivers', '$activeDrivers drivers', Icons.directions_car, textColor, subText),
          _surgeInfoRow('Wait Time', waitTime, Icons.access_time, textColor, subText),
          _surgeInfoRow('Distance', '${_calculateDistance(surgePlace['location']).toStringAsFixed(1)} km', Icons.location_on, textColor, subText),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _navigateToSurgePlace(surgePlace);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Navigate There',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cardBg,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text('Close', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _surgeInfoRow(String label, String value, IconData icon, Color textColor, Color subText) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: subText, size: 20),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(color: subText, fontWeight: FontWeight.w500, fontSize: 14),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }
  Color _getSurgeColor(double surgeMultiplier) {
    if (surgeMultiplier >= 3.0) return Colors.red;
    if (surgeMultiplier >= 2.5) return Colors.orange;
    if (surgeMultiplier >= 2.0) return Colors.yellow;
    return Colors.green;
  }
  double _calculateDistance(LatLng location) {
    const userLocation = LatLng(36.81897, 10.16579); 
    return Geolocator.distanceBetween(
      userLocation.latitude,
      userLocation.longitude,
      location.latitude,
      location.longitude,
    ) / 1000; 
  }
  void _navigateToSurgePlace(Map<String, dynamic> surgePlace) {
    print('Navigating to surge place: ${surgePlace['name']}');
  }
} 