import 'package:flutter/material.dart';
import '../../utils/app_localizations.dart';
import '../../utils/theme_provider.dart';
class HomeSafetyToolkit extends StatefulWidget {
  final bool isRecording;
  final VoidCallback onRecordStart;
  final VoidCallback onRecordStop;
  final VoidCallback onShareRide;
  final VoidCallback onProofOfTripStatus;
  final VoidCallback onPoliceAssistance;
  final bool isDriver;
  const HomeSafetyToolkit({
    Key? key,
    required this.isRecording,
    required this.onRecordStart,
    required this.onRecordStop,
    required this.onShareRide,
    required this.onProofOfTripStatus,
    required this.onPoliceAssistance,
    required this.isDriver,
  }) : super(key: key);
  @override
  State<HomeSafetyToolkit> createState() => _HomeSafetyToolkitState();
}
class _HomeSafetyToolkitState extends State<HomeSafetyToolkit> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    _animationController.forward();
  }
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final Color cardBg = RydyColors.cardBg;
    final Color textColor = RydyColors.textColor;
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                cardBg,
                cardBg.withValues(alpha: 0.95),
              ],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(
              color: textColor.withValues(alpha: 0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 40,
                offset: const Offset(0, -10),
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: textColor.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          textColor,
                          textColor.withValues(alpha: 0.8),
                        ],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: textColor.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.shield,
                      color: RydyColors.darkBg,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    AppLocalizations.of(context).translate('safety_toolkit'),
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    _EnhancedSafetyCard(
                      icon: Icons.videocam,
                      iconBg: textColor,
                      title: AppLocalizations.of(context).translate('record_my_ride'),
                      subtitle: AppLocalizations.of(context).translate('record_my_ride_subtitle'),
                      isRecording: widget.isRecording,
                      onTap: widget.isRecording ? widget.onRecordStop : widget.onRecordStart,
                      gradient: LinearGradient(
                        colors: [textColor, textColor.withValues(alpha: 0.8)],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _EnhancedSafetyCard(
                      icon: Icons.location_on,
                      iconBg: textColor,
                      title: AppLocalizations.of(context).translate('follow_my_ride'),
                      subtitle: AppLocalizations.of(context).translate('follow_my_ride_subtitle'),
                      onTap: widget.onShareRide,
                      gradient: LinearGradient(
                        colors: [textColor, textColor.withValues(alpha: 0.8)],
                      ),
                    ),
                    if (widget.isDriver) ...[
                      const SizedBox(height: 12),
                      _EnhancedSafetyCard(
                        icon: Icons.verified_user,
                        iconBg: textColor,
                        title: 'Proof of Trip Status',
                        subtitle: 'Show law enforcement your current trip status',
                        onTap: widget.onProofOfTripStatus,
                        gradient: LinearGradient(
                          colors: [textColor, textColor.withValues(alpha: 0.8)],
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _EnhancedSafetyCard(
                      icon: Icons.report,
                      iconBg: textColor,
                      title: 'Report a crash',
                      subtitle: 'Quickly report an accident or unsafe event',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Crash reporting coming soon!'),
                            backgroundColor: textColor,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      },
                      gradient: LinearGradient(
                        colors: [textColor, textColor.withValues(alpha: 0.8)],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _EnhancedSafetyCard(
                      icon: Icons.local_police,
                      iconBg: textColor,
                      title: 'Police Assistance',
                      subtitle: 'Call local police for emergency help',
                      onTap: widget.onPoliceAssistance,
                      gradient: LinearGradient(
                        colors: [textColor, textColor.withValues(alpha: 0.8)],
                      ),
                      isEmergency: true,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class _EnhancedSafetyCard extends StatefulWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Gradient gradient;
  final bool isRecording;
  final bool isEmergency;
  const _EnhancedSafetyCard({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.gradient,
    this.isRecording = false,
    this.isEmergency = false,
  });
  @override
  State<_EnhancedSafetyCard> createState() => _EnhancedSafetyCardState();
}
class _EnhancedSafetyCardState extends State<_EnhancedSafetyCard> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _animationController.forward();
  }
  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _animationController.reverse();
  }
  void _onTapCancel() {
    setState(() => _isPressed = false);
    _animationController.reverse();
  }
  @override
  Widget build(BuildContext context) {
    final Color cardBg = RydyColors.cardBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    final Color darkBg = RydyColors.darkBg;
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: _onTapDown,
            onTapUp: _onTapUp,
            onTapCancel: _onTapCancel,
            onTap: widget.onTap,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    cardBg,
                    cardBg.withValues(alpha: 0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: textColor.withValues(alpha: 0.1),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                  if (_isPressed)
                    BoxShadow(
                      color: widget.gradient.colors.first.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: widget.gradient,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: widget.gradient.colors.first.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(
                      widget.icon,
                      color: darkBg,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.title,
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            if (widget.isRecording)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'REC',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            if (widget.isEmergency)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'EMERGENCY',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle,
                          style: TextStyle(
                            color: subText,
                            fontSize: 13,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: textColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      color: textColor,
                      size: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}