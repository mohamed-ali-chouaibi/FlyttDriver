import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:ui' as ui;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../utils/theme_provider.dart';
import 'passenger_home_screen.dart';
class WaitingForRiderScreen extends StatefulWidget {
  final String riderName;
  final String streetName;
  final String stepDistance;
  final IconData maneuverIcon;
  final LatLng fromLatLng;
  final LatLng toLatLng;
  const WaitingForRiderScreen({Key? key, required this.riderName, required this.streetName, required this.stepDistance, required this.maneuverIcon, required this.fromLatLng, required this.toLatLng}) : super(key: key);
  @override
  State<WaitingForRiderScreen> createState() => _WaitingForRiderScreenState();
}
class _WaitingForRiderScreenState extends State<WaitingForRiderScreen> {
  int _waitingSeconds = 300;
  Timer? _waitingTimer;
  GoogleMapController? mapController;
  String _mapStyle = '';
  BitmapDescriptor? _pickupMarker;
  BitmapDescriptor? _destinationMarker;
  @override
  void initState() {
    super.initState();
    _startWaitingTimer();
    _loadMapStyle();
    _createCustomMarkers();
  }
  void _startWaitingTimer() {
    _waitingTimer?.cancel();
    _waitingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_waitingSeconds > 0) {
        setState(() {
          _waitingSeconds--;
        });
      } else {
        _waitingTimer?.cancel();
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const PassengerHomeScreen()),
            (route) => false,
          );
        }
      }
    });
  }
  Future<void> _loadMapStyle() async {
    _mapStyle = '''
    [
      {"featureType": "poi","stylers": [{"visibility": "off"}]},
      {"featureType": "transit","stylers": [{"visibility": "off"}]},
      {"featureType": "road","elementType": "geometry","stylers": [{"color": "#ffffff"}]},
      {"featureType": "water","stylers": [{"color": "#e9e9e9"}]},
      {"featureType": "landscape","stylers": [{"color": "#f5f5f5"}]},
      {"featureType": "road.highway","elementType": "geometry","stylers": [{"color": "#b3b3b3"}]},
      {"featureType": "road.arterial","elementType": "geometry","stylers": [{"color": "#cccccc"}]},
      {"featureType": "road.local","elementType": "geometry","stylers": [{"color": "#e6e6e6"}]},
      {"featureType": "administrative","elementType": "labels.text.fill","stylers": [{"color": "#444444"}]}
    ]
    ''';
  }
  Future<void> _createCustomMarkers() async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    const double size = 80;
    final Paint glow = Paint()
      ..color = Colors.white.withOpacity(0.65)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawCircle(const Offset(size/2, size/2+8), 20, glow);
    final Paint arrowPaint = Paint()..color = Color(0xFF1565C0);
    final Paint border = Paint()
      ..color = Colors.black.withOpacity(0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final Path arrow = Path();
    arrow.moveTo(size/2, 18); 
    arrow.lineTo(size/2-16, size/2+18); 
    arrow.lineTo(size/2, size/2+2); 
    arrow.lineTo(size/2+16, size/2+18); 
    arrow.close();
    canvas.drawPath(arrow, arrowPaint);
    canvas.drawPath(arrow, border);
    final img = await recorder.endRecording().toImage(size.toInt(), size.toInt());
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    _pickupMarker = BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
    final ui.PictureRecorder rec2 = ui.PictureRecorder();
    final Canvas canvas2 = Canvas(rec2);
    final Paint destPaint = Paint()..color = Colors.green[700]!;
    final Offset center = Offset(size/2, size/2-16);
    canvas2.drawCircle(center, 22, destPaint);
    final double stickTop = center.dy + 22;
    final double stickBottom = size/2+24-7 + 10;
    final Paint stickPaint = Paint()
      ..color = Colors.green[700]!
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas2.drawLine(
      Offset(size/2, stickTop),
      Offset(size/2, stickBottom),
      stickPaint,
    );
    final double squareSize = 16;
    canvas2.drawRect(
      Rect.fromCenter(center: center, width: squareSize, height: squareSize),
      Paint()..color = Colors.white,
    );
    final shadowCenter = Offset(size/2, size/2+34);
    final Rect shadowRect = Rect.fromCenter(center: shadowCenter, width: 22, height: 10);
    final Paint shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.50)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6);
    canvas2.drawOval(shadowRect, shadowPaint);
    final img2 = await rec2.endRecording().toImage(size.toInt(), size.toInt());
    final data2 = await img2.toByteData(format: ui.ImageByteFormat.png);
    _destinationMarker = BitmapDescriptor.fromBytes(data2!.buffer.asUint8List());
    setState(() {});
  }
  @override
  void dispose() {
    _waitingTimer?.cancel();
    super.dispose();
  }
  void _onSwipeStart() {
  }
  @override
  Widget build(BuildContext context) {
    final cardBg = RydyColors.cardBg;
    final textColor = RydyColors.textColor;
    final subText = RydyColors.subText;
    final darkBg = RydyColors.darkBg;
    String timer = '${(_waitingSeconds ~/ 60).toString().padLeft(1, '0')}:${(_waitingSeconds % 60).toString().padLeft(2, '0')}' ;
    final Set<Marker> _markers = {
      Marker(
        markerId: const MarkerId('from'),
        position: widget.fromLatLng,
        icon: _pickupMarker ?? BitmapDescriptor.defaultMarker,
      ),
      Marker(
        markerId: const MarkerId('to'),
        position: widget.toLatLng,
        icon: _destinationMarker ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
    };
    return Scaffold(
      backgroundColor: RydyColors.darkBg,
      body: Stack(
        children: [
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: widget.fromLatLng,
                zoom: 18,
                tilt: 60,
                bearing: 0,
              ),
              onMapCreated: (controller) async {
                mapController = controller;
                if (_mapStyle.isNotEmpty) {
                  await controller.setMapStyle(_mapStyle);
                }
                await Future.delayed(const Duration(milliseconds: 100));
                mapController?.animateCamera(
                  CameraUpdate.newCameraPosition(
                    CameraPosition(
                      target: widget.fromLatLng,
                      zoom: 18,
                      tilt: 60,
                      bearing: 0,
                    ),
                  ),
                );
              },
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: false,
              trafficEnabled: false,
              buildingsEnabled: true,
              indoorViewEnabled: false,
              minMaxZoomPreference: const MinMaxZoomPreference(10, 20),
              markers: _markers,
            ),
          ),
          Positioned(
            top: 36,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              decoration: BoxDecoration(
                color: darkBg,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(widget.maneuverIcon, color: textColor, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.streetName, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: -0.5)),
                        const SizedBox(height: 2),
                        Text(widget.stepDistance, style: TextStyle(color: subText, fontSize: 15, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.13),
                    blurRadius: 18,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Waiting for rider', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 22)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(timer, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28, color: textColor)),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person, color: subText, size: 24),
                      const SizedBox(width: 8),
                      Text(widget.riderName, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 19)),
                      const SizedBox(width: 12),
                      Icon(Icons.pets, color: subText, size: 20),
                      const SizedBox(width: 4),
                      Text('Rider with service animal', style: TextStyle(color: subText, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: _SwipeToStartButton(onSwipe: _onSwipeStart, text: 'Swipe to start'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _SwipeToStartButton extends StatefulWidget {
  final VoidCallback onSwipe;
  final String text;
  const _SwipeToStartButton({required this.onSwipe, required this.text});
  @override
  State<_SwipeToStartButton> createState() => _SwipeToStartButtonState();
}
class _SwipeToStartButtonState extends State<_SwipeToStartButton> {
  double _dragPercent = 0;
  bool _completed = false;
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width > 400 ? 320.0 : MediaQuery.of(context).size.width * 0.9;
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          _dragPercent += details.primaryDelta! / (width - 48);
          _dragPercent = _dragPercent.clamp(0.0, 1.0);
        });
      },
      onHorizontalDragEnd: (details) {
        if (_dragPercent >= 1.0 && !_completed) {
          setState(() {
            _completed = true;
          });
          widget.onSwipe();
        } else {
          setState(() {
            _dragPercent = 0;
          });
        }
      },
      child: Stack(
        children: [
          Container(
            height: 54,
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(_completed ? 1 : 0.85),
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 80),
                  opacity: (_dragPercent >= 1.0 || _completed) ? 0.0 : 1.0,
                  child: Text(
                    widget.text,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ),
                if (_completed)
                  const Text(
                    'Started!',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                  ),
              ],
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 80),
            left: 8 + (width - 64) * _dragPercent,
            top: 3,
            bottom: 3,
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_forward, color: Colors.green, size: 28),
            ),
          ),
        ],
      ),
    );
  }
} 