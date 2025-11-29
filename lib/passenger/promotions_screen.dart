import 'package:flutter/material.dart';
import '../utils/theme_provider.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
class EarningsScreen extends StatefulWidget {
  const EarningsScreen({Key? key}) : super(key: key);
  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}
class _EarningsScreenState extends State<EarningsScreen> {
  Map<String, dynamic>? _todayEarnings;
  Map<String, dynamic>? _weekEarnings;
  Map<String, dynamic>? _monthEarnings;
  List<Map<String, dynamic>> _recentRides = [];
  bool _isLoading = true;
  @override
  void initState() {
    super.initState();
    _fetchEarningsData();
  }
  Future<void> _fetchEarningsData() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      final today = DateTime.now().toIso8601String().split('T')[0];
      final now = DateTime.now();
      final weekStart = now.subtract(Duration(days: now.weekday - 1));
      final monthStart = DateTime(now.year, now.month, 1);
      try {
        _todayEarnings = await Supabase.instance.client
            .from('driver_earnings')
            .select()
            .eq('driver_uid', user.id)
            .eq('date', today)
            .single();
      } catch (e) {
        _todayEarnings = {
          'total_earnings': 0.0,
          'trip_earnings': 0.0,
          'tip': 0.0,
          'trip_count': 0,
          'time_online': '00:00:00',
        };
      }
      final weekEarnings = await Supabase.instance.client
          .from('driver_earnings')
          .select('total_earnings')
          .eq('driver_uid', user.id)
          .gte('date', weekStart.toIso8601String().split('T')[0])
          .lte('date', today);
      double weekTotal = 0.0;
      for (var earning in weekEarnings) {
        weekTotal += (earning['total_earnings'] as num).toDouble();
      }
      _weekEarnings = {'total_earnings': weekTotal};
      final monthEarnings = await Supabase.instance.client
          .from('driver_earnings')
          .select('total_earnings')
          .eq('driver_uid', user.id)
          .gte('date', monthStart.toIso8601String().split('T')[0])
          .lte('date', today);
      double monthTotal = 0.0;
      for (var earning in monthEarnings) {
        monthTotal += (earning['total_earnings'] as num).toDouble();
      }
      _monthEarnings = {'total_earnings': monthTotal};
      final recentRides = await Supabase.instance.client
          .from('ride_history')
          .select('''
            id,
            created_at,
            price,
            ride_type,
            passenger:passenger_uid(name, surname)
          ''')
          .eq('driver_uid', user.id)
          .order('created_at', ascending: false)
          .limit(5);
      _recentRides = List<Map<String, dynamic>>.from(recentRides);
    } catch (e) {
      print('Error fetching earnings data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: RydyColors.darkBg,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: RydyColors.darkBg,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
    final now = DateTime.now();
    final String date = '${_getDayOfWeek(now.weekday)}, ${now.month}/${now.day}';
    final double totalEarnings = _todayEarnings?['total_earnings']?.toDouble() ?? 0.0;
    final double tripEarnings = _todayEarnings?['trip_earnings']?.toDouble() ?? 0.0;
    final double tip = _todayEarnings?['tip']?.toDouble() ?? 0.0;
    final int trips = _todayEarnings?['trip_count']?.toInt() ?? 0;
    final Duration timeOnline = _todayEarnings?['time_online'] is Duration 
        ? _todayEarnings!['time_online'] as Duration
        : _parseDuration(_todayEarnings?['time_online'] as String?) ?? Duration.zero;
    final String timeOnlineStr = '${timeOnline.inHours}hr ${timeOnline.inMinutes % 60}min';
    return Scaffold(
      backgroundColor: RydyColors.darkBg,
      appBar: AppBar(
        backgroundColor: RydyColors.darkBg,
        foregroundColor: RydyColors.textColor,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: CircleAvatar(
            backgroundColor: RydyColors.darkBg,
            child: IconButton(
              icon: Icon(Icons.arrow_back, color: RydyColors.textColor),
              onPressed: () => Navigator.of(context).pop(),
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
            ),
          ),
        ),
        title: const Text(
          'Daily Earnings',
          style: TextStyle(
            color: RydyColors.textColor,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        toolbarHeight: 60,
        shadowColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
        children: [
          const SizedBox(height: 18),
          Center(
            child: Text(
              date,
              style: TextStyle(
                color: RydyColors.subText,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: _isLoading
                ? SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(RydyColors.textColor),
                    ),
                  )
                : Text(
                    '\$${totalEarnings.toStringAsFixed(2)}',
              style: TextStyle(
                color: RydyColors.textColor,
                fontWeight: FontWeight.bold,
                fontSize: 48,
                letterSpacing: -2,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Container(
              decoration: BoxDecoration(
                color: RydyColors.cardBg,
                borderRadius: BorderRadius.circular(18),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              child: Column(
                children: [
                  _earningsRow('Trip Earnings', '\$${tripEarnings.toStringAsFixed(2)}', sub: 'Includes Surge, Boost, and tolls'),
                  const SizedBox(height: 8),
                  _earningsRow('Tip', '\$${tip.toStringAsFixed(2)}'),
                  const Divider(color: Colors.white24, thickness: 1, height: 24),
                  _earningsRow('Total Daily Earnings', '\$${totalEarnings.toStringAsFixed(2)}', bold: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: RydyColors.cardBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Column(
                      children: [
                        Text(
                          timeOnlineStr,
                          style: TextStyle(
                            color: RydyColors.textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'TIME ONLINE',
                          style: TextStyle(
                            color: RydyColors.subText,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: RydyColors.cardBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Column(
                      children: [
                        Text(
                          '$trips',
                          style: TextStyle(
                            color: RydyColors.textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'TRIPS',
                          style: TextStyle(
                            color: RydyColors.subText,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Container(
              decoration: BoxDecoration(
                color: RydyColors.cardBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: Icon(Icons.help_outline, color: RydyColors.textColor),
                title: Text('Earnings Help', style: TextStyle(color: RydyColors.textColor, fontWeight: FontWeight.bold)),
                trailing: Icon(Icons.chevron_right, color: RydyColors.subText),
                onTap: () {},
              ),
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Text('TRIPS', style: TextStyle(color: RydyColors.subText, fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 1.1)),
          ),
          const SizedBox(height: 8),
          ..._recentRides.map((ride) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: RydyColors.cardBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                leading: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _formatTime(ride['created_at']), 
                      style: TextStyle(color: RydyColors.textColor, fontWeight: FontWeight.bold, fontSize: 16)
                    ),
                    Text(
                      ride['ride_type'] ?? 'Standard', 
                      style: TextStyle(color: RydyColors.subText, fontSize: 13)
                    ),
                  ],
                ),
                trailing: Text(
                  '\$${(ride['price'] as num?)?.toStringAsFixed(2) ?? '0.00'}', 
                  style: TextStyle(color: RydyColors.textColor, fontWeight: FontWeight.bold, fontSize: 17)
                ),
              ),
            ),
          )),
          const SizedBox(height: 24),
          Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: RydyColors.cardBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        child: Column(
                          children: [
                            Text(
                              'This Week',
                              style: TextStyle(
                                color: RydyColors.subText,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                          '\$${(_weekEarnings?['total_earnings'] ?? 0.0).toStringAsFixed(2)}',
                              style: TextStyle(
                                color: RydyColors.textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(left: 8),
                        decoration: BoxDecoration(
                          color: RydyColors.cardBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        child: Column(
                          children: [
                            Text(
                              'This Month',
                              style: TextStyle(
                                color: RydyColors.subText,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                          '\$${(_monthEarnings?['total_earnings'] ?? 0.0).toStringAsFixed(2)}',
                              style: TextStyle(
                                color: RydyColors.textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ],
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
  String _getDayOfWeek(int weekday) {
    switch (weekday) {
      case 1: return 'MONDAY';
      case 2: return 'TUESDAY';
      case 3: return 'WEDNESDAY';
      case 4: return 'THURSDAY';
      case 5: return 'FRIDAY';
      case 6: return 'SATURDAY';
      case 7: return 'SUNDAY';
      default: return 'UNKNOWN';
    }
  }
  String _formatTime(String? createdAt) {
    if (createdAt == null) return 'Unknown';
    try {
      final dateTime = DateTime.parse(createdAt);
      final hour = dateTime.hour;
      final minute = dateTime.minute;
      final period = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      return '${displayHour}:${minute.toString().padLeft(2, '0')} $period';
    } catch (e) {
      return 'Unknown';
    }
  }
  Duration? _parseDuration(String? durationStr) {
    if (durationStr == null) return null;
    final parts = durationStr.split(":");
    if (parts.length != 3) return null;
    return Duration(
      hours: int.tryParse(parts[0]) ?? 0,
      minutes: int.tryParse(parts[1]) ?? 0,
      seconds: int.tryParse(parts[2]) ?? 0,
    );
  }
}
Widget _earningsRow(String label, String value, {String? sub, bool bold = false}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: RydyColors.textColor, fontWeight: bold ? FontWeight.bold : FontWeight.w600, fontSize: 16)),
          if (sub != null)
            Text(sub, style: TextStyle(color: RydyColors.subText, fontSize: 13)),
        ],
      ),
      Text(value, style: TextStyle(color: RydyColors.textColor, fontWeight: bold ? FontWeight.bold : FontWeight.w600, fontSize: 16)),
    ],
  );
} 