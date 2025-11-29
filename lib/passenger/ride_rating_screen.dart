import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'passenger_home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/theme_provider.dart';
class RideRatingScreen extends StatefulWidget {
  final String rideId;
  final String passengerId;
  final double price;
  final String fromAddress;
  final String toAddress;
  final String passengerName;
  final String driverName;
  const RideRatingScreen({
    Key? key,
    required this.rideId,
    required this.passengerId,
    required this.price,
    required this.fromAddress,
    required this.toAddress,
    required this.passengerName,
    required this.driverName,
  }) : super(key: key);
  @override
  State<RideRatingScreen> createState() => _RideRatingScreenState();
}
class _RideRatingScreenState extends State<RideRatingScreen> {
  double _rating = 0;
  final TextEditingController _feedbackController = TextEditingController();
  final List<String> _quickFeedbackOptions = [
    'Great Passenger',
    'On Time',
    'Clean & Respectful',
    'Good Communication',
    'Friendly'
  ];
  final List<String> _selectedFeedback = [];
  String passengerName = '...';
  String passengerAvatar = 'assets/images/passenger_avatar.png';
  @override
  void initState() {
    super.initState();
    _loadPassengerInfo();
  }
  Future<void> _loadPassengerInfo() async {
    setState(() {
      passengerName = widget.passengerName;
    });
    try {
      if (widget.passengerId.isNotEmpty) {
        final passenger = await Supabase.instance.client
            .from('passenger')
            .select('name, surname, profile_image_url')
            .eq('uid', widget.passengerId)
          .single();
        setState(() {
          passengerName = "${passenger['name'] ?? ''} ${passenger['surname'] ?? ''}".trim();
          passengerAvatar = (passenger['profile_image_url'] ?? 'assets/images/passenger_avatar.png').toString();
        });
      } else {
      setState(() {
          passengerName = widget.passengerName;
          passengerAvatar = 'assets/images/passenger_avatar.png';
      });
      }
    } catch (e) {
      setState(() {
        passengerName = widget.passengerName;
        passengerAvatar = 'assets/images/passenger_avatar.png';
      });
    }
  }
  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RydyColors.darkBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: RydyColors.darkBg,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Rate Your Passenger',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: RydyColors.textColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  SizedBox(width: 44), 
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 18),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: RydyColors.cardBg,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: RydyColors.textColor, width: 2),
                      shape: BoxShape.circle,
                    ),
                    child: CircleAvatar(
                      radius: 32,
                      backgroundImage: AssetImage(passengerAvatar),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          passengerName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: RydyColors.textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Price: ${widget.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 14,
                            color: RydyColors.subText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            RatingBar.builder(
              initialRating: _rating,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: false,
              itemCount: 5,
              itemSize: 44,
              glow: false,
              unratedColor: RydyColors.cardBg,
              itemBuilder: (context, _) => const Icon(
                Icons.star_rounded,
                color: RydyColors.textColor,
              ),
              onRatingUpdate: (rating) {
                setState(() {
                  _rating = rating;
                });
              },
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _quickFeedbackOptions.map((option) {
                  final isSelected = _selectedFeedback.contains(option);
                  return FilterChip(
                    label: Text(option),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedFeedback.add(option);
                        } else {
                          _selectedFeedback.remove(option);
                        }
                      });
                    },
                    backgroundColor: RydyColors.cardBg,
                    selectedColor: RydyColors.textColor,
                    checkmarkColor: RydyColors.cardBg,
                    labelStyle: TextStyle(
                      color: isSelected ? RydyColors.darkBg : RydyColors.subText,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    side: BorderSide.none,
                    selectedShadowColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                  );
                }).toList().cast<Widget>(),
              ),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: TextField(
                controller: _feedbackController,
                maxLines: 3,
                style: const TextStyle(color: RydyColors.textColor),
                decoration: InputDecoration(
                  hintText: 'Additional feedback (optional)',
                  hintStyle: TextStyle(color: RydyColors.subText),
                  filled: true,
                  fillColor: RydyColors.cardBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(18),
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(18),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      await Supabase.instance.client
                          .from('rides')
                          .update({
                            'driver_rating': _rating,
                            'driver_feedback': _feedbackController.text,
                            'driver_rating_submitted_at': DateTime.now().toIso8601String(),
                          })
                          .eq('id', widget.rideId);
                      try {
                        await Supabase.instance.client
                            .from('ride_history')
                            .update({
                              'driver_rating': _rating,
                              'driver_feedback': _feedbackController.text,
                            })
                            .eq('id', widget.rideId);
                      } catch (e) {
                      }
                      if (mounted) {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => const PassengerHomeScreen()),
                          (route) => false,
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error submitting rating: $e')),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: RydyColors.cardBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Submit Rating',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: RydyColors.textColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 