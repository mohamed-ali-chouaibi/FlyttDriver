import 'package:flutter/material.dart';
import '../../utils/app_localizations.dart';
import '../../utils/theme_provider.dart';
class HomeEarningsBadge extends StatelessWidget {
  final bool isLoadingEarnings;
  final bool isLoadingLastTrip;
  final bool showingLastTrip;
  final Map<String, dynamic>? lastTrip;
  final bool isDriver;
  final Map<String, dynamic>? todayEarnings;
  final Map<String, dynamic>? userData;
  final VoidCallback onTap;
  final Function(DragEndDetails) onSwipe;
  const HomeEarningsBadge({
    Key? key,
    required this.isLoadingEarnings,
    required this.isLoadingLastTrip,
    required this.showingLastTrip,
    required this.lastTrip,
    required this.isDriver,
    required this.todayEarnings,
    required this.userData,
    required this.onTap,
    required this.onSwipe,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onPanEnd: onSwipe,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          color: RydyColors.cardBg,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: isLoadingEarnings || isLoadingLastTrip
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : showingLastTrip && lastTrip != null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppLocalizations.of(context).translate('last_trip'),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        "\$${(lastTrip!['price'] as num).toStringAsFixed(2)}",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        lastTrip!['passenger'] != null 
                            ? "${lastTrip!['passenger']['name']} ${lastTrip!['passenger']['surname']}"
                            : AppLocalizations.of(context).translate('unknown'),
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  )
                : Text(
                    isDriver && todayEarnings != null
                        ? "\$${(todayEarnings!['total_earnings'] as num).toStringAsFixed(2)}"
                        : userData != null && userData!["balance"] != null
                            ? "\$${userData!["balance"].toStringAsFixed(2)}"
                            : "\$0.00",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      letterSpacing: -0.5,
                    ),
                  ),
      ),
    );
  }
} 