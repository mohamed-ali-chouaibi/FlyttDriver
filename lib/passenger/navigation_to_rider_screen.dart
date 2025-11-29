import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_polyline_algorithm/google_polyline_algorithm.dart' as poly;
import 'dart:async';
import '../utils/theme_provider.dart';
import 'passenger_home_screen.dart';
import 'ride_rating_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
class NavigationToRiderScreen extends StatefulWidget {
  final LatLng fromLatLng;
  final LatLng toLatLng;
  final String pickupName;
  final String? rideId;
  final LatLng? finalDestinationLatLng; 
  final String? finalDestinationAddress; 
  const NavigationToRiderScreen({
    Key? key, 
    required this.fromLatLng, 
    required this.toLatLng, 
    required this.pickupName, 
    this.rideId,
    this.finalDestinationLatLng,
    this.finalDestinationAddress,
  }) : super(key: key);
  @override
  State<NavigationToRiderScreen> createState() => _NavigationToRiderScreenState();
}
class _NavigationToRiderScreenState extends State<NavigationToRiderScreen> {
  GoogleMapController? mapController;
  Set<Polyline> _polylines = {};
  Set<Marker> _markers = {};
  List<dynamic> _steps = [];
  int _currentStepIndex = 0;
  String eta = '8 min';
  String distance = '3.5 mi';
  double _currentBearing = 0;
  LatLng? _userPosition;
  String _mapStyle = '';
  BitmapDescriptor? _userArrowMarker;
  BitmapDescriptor? _destinationMarker;
  static bool _rideStartedStatic = false;
  bool get _rideStarted => _rideStartedStatic;
  set _rideStarted(bool value) => _rideStartedStatic = value;
  int? _speedLimit;
  StreamSubscription<Position>? _positionStream;
  bool _hasNavigatedToWaiting = false;
  bool _showWaitingWidget = false;
  int _waitingSeconds = 300;
  Timer? _waitingTimer;
  bool _testWidgetOverride = false;
  bool _testAtDestination = false;
  bool _showInProgressWidget = false;
  bool _allowDestinationCheck = false; 
  bool _isAtPickup = false; 
  bool _isAtFinalDestination = false; 
  LatLng _currentDestination = const LatLng(0, 0); 
  String _currentDestinationName = ''; 
  @override
  void initState() {
    super.initState();
    _initializeMap();
    _currentDestination = widget.toLatLng;
    _currentDestinationName = 'Pickup: ${widget.pickupName}';
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _allowDestinationCheck = true;
        });
      }
    });
    _checkCurrentRideStatus();
  }
  Future<void> _initializeMap() async {
    await Future.wait([
      _loadMapStyle(),
      _createCustomMarkers(),
    ]);
    _drawRoute();
    _listenToPosition();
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
    final PictureRecorder recorder = PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    const double size = 80;
    final Paint arrowPaint = Paint()..color = const Color(0xFF1565C0);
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
    final data = await img.toByteData(format: ImageByteFormat.png);
    _userArrowMarker = BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
    final PictureRecorder rec2 = PictureRecorder();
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
    canvas2.drawRect(
      Rect.fromCenter(center: center, width: 16, height: 16),
      Paint()..color = Colors.white,
    );
    final img2 = await rec2.endRecording().toImage(size.toInt(), size.toInt());
    final data2 = await img2.toByteData(format: ImageByteFormat.png);
    _destinationMarker = BitmapDescriptor.fromBytes(data2!.buffer.asUint8List());
    setState(() {});
  }
  Future<void> _drawRoute() async {
    try {
    final apiKey = 'AIzaSyDaIk1468iXr5IaRhHvYe32tnWgLqyyTg4';
      final url = 'https://maps.googleapis.com/maps/api/directions/json?origin=${widget.fromLatLng.latitude},${widget.fromLatLng.longitude}&destination=${widget.toLatLng.latitude},${widget.toLatLng.longitude}&key=$apiKey';
    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);
    if (data['routes'] != null && data['routes'].isNotEmpty) {
      final steps = data['routes'][0]['legs'][0]['steps'] ?? [];
      List<LatLng> polylineCoords = [];
      for (final step in steps) {
        final stepPoints = step['polyline']['points'];
        final List<List<num>> decoded = poly.decodePolyline(stepPoints);
        polylineCoords.addAll(decoded.map((e) => LatLng(e[0].toDouble(), e[1].toDouble())));
      }
        if (mounted) {
      setState(() {
        _polylines = {
          Polyline(
            polylineId: const PolylineId('route'),
            color: Colors.blueAccent,
            width: 6,
            points: polylineCoords,
          ),
        };
        _markers = {
          Marker(
            markerId: const MarkerId('from'),
            position: widget.fromLatLng,
            icon: BitmapDescriptor.defaultMarker,
          ),
          Marker(
            markerId: const MarkerId('to'),
                position: _currentDestination,
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          ),
        };
        _steps = steps;
        eta = data['routes'][0]['legs'][0]['duration']['text'] ?? '8 min';
        distance = data['routes'][0]['legs'][0]['distance']['text'] ?? '3.5 mi';
        _currentStepIndex = 0;
      });
        }
      }
    } catch (e) {
      print('Error drawing route: $e');
    }
  }
  Set<Marker> _buildMarkers() {
    final Set<Marker> baseMarkers = {};
    if (_userPosition != null && _userArrowMarker != null) {
      baseMarkers.add(
        Marker(
          markerId: const MarkerId('user'),
          position: _userPosition!,
          icon: _userArrowMarker!,
          rotation: _currentBearing,
          anchor: const Offset(0.5, 0.5),
          flat: true,
        ),
      );
    } else {
      baseMarkers.add(
        Marker(
          markerId: const MarkerId('from'),
          position: widget.fromLatLng,
          icon: BitmapDescriptor.defaultMarker,
        ),
      );
    }
    if (_destinationMarker != null) {
      baseMarkers.add(
        Marker(
          markerId: const MarkerId('to'),
          position: widget.toLatLng,
          icon: _destinationMarker!,
        ),
      );
    }
    return baseMarkers;
  }
  IconData _getManeuverIcon(String? maneuver) {
    switch (maneuver) {
      case 'turn-left': return Icons.turn_left;
      case 'turn-right': return Icons.turn_right;
      case 'straight': return Icons.straight;
      case 'uturn-left':
      case 'uturn-right': return Icons.u_turn_left;
      case 'merge': return Icons.merge_type;
      case 'ramp-left':
      case 'ramp-right': return Icons.alt_route;
      case 'fork-left':
      case 'fork-right': return Icons.fork_right;
      case 'roundabout-left':
      case 'roundabout-right': return Icons.roundabout_right;
      default: return Icons.navigation;
    }
  }
  bool _isAtDestination() {
    if (_userPosition == null) return false;
    final double dist = Geolocator.distanceBetween(
      _userPosition!.latitude,
      _userPosition!.longitude,
      _currentDestination.latitude,
      _currentDestination.longitude,
    );
    return dist < 200;
  }
  void _goToUserLocation() async {
    if (_userPosition == null) return;
    await mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: _userPosition!, zoom: 18)
      )
    );
  }
  void _goToRiderLocation() async {
    await mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: widget.toLatLng, zoom: 18)
      )
    );
  }
  void _listenToPosition() {
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high, 
        distanceFilter: 5
      ),
    ).listen((Position position) {
      if (mounted) {
      setState(() {
        _userPosition = LatLng(position.latitude, position.longitude);
        _currentBearing = position.heading;
      });
      _moveCameraToUser(position);
      }
    });
  }
  void _moveCameraToUser(Position position) async {
    if (mapController == null) return;
    final cameraUpdate = CameraUpdate.newCameraPosition(
      CameraPosition(
        target: LatLng(position.latitude, position.longitude),
        zoom: 18,
        tilt: 60,
        bearing: position.heading,
      ),
    );
    mapController!.animateCamera(cameraUpdate);
  }
  void _startWaitingTimer() {
    _waitingTimer?.cancel();
    setState(() {
      _waitingSeconds = 300;
    });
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
  void _stopWaitingTimer() {
    _waitingTimer?.cancel();
  }
  Future<void> _updateRideStatus(String status) async {
    if (widget.rideId == null) return;
    try {
      print('🔄 Updating ride status to: $status for ride: ${widget.rideId}');
    await Supabase.instance.client
        .from('rides')
        .update({'status': status})
        .eq('id', widget.rideId!);
      print('✅ Ride status updated successfully');
    } catch (e) {
      print('❌ Error updating ride status: $e');
    }
  }
  Future<void> _checkCurrentRideStatus() async {
    if (widget.rideId == null) return;
    try {
      final rideResponse = await Supabase.instance.client
          .from('rides')
          .select('status')
          .eq('id', widget.rideId!)
          .single();
      final status = rideResponse['status'] as String?;
      print('📊 Current ride status from database: $status');
      if (mounted) {
        setState(() {
          if (status == 'picked_up') {
            _isAtPickup = true;
            _showWaitingWidget = true;
            _startWaitingTimer();
          } else if (status == 'in_progress') {
            _rideStarted = true;
            _showInProgressWidget = true;
            _switchToFinalDestination();
          }
        });
      }
    } catch (e) {
      print('❌ Error checking current ride status: $e');
    }
  }
  Future<void> _updateDriverEarnings() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null || widget.rideId == null) return;
    try {
      final rideResponse = await Supabase.instance.client
          .from('rides')
          .select('price, driver_amount')
          .eq('id', widget.rideId!)
          .single();
      final ridePrice = (rideResponse['price'] as num?)?.toDouble() ?? 0.0;
      final driverAmount = (rideResponse['driver_amount'] as num?)?.toDouble() ?? ridePrice;
      final today = DateTime.now().toIso8601String().split('T')[0];
      try {
        final existingEarnings = await Supabase.instance.client
            .from('driver_earnings')
            .select()
            .eq('driver_uid', user.id)
            .eq('date', today)
            .single();
        final newTotalEarnings = (existingEarnings['total_earnings'] as num) + driverAmount;
        final newTripCount = (existingEarnings['trip_count'] as num) + 1;
        await Supabase.instance.client
            .from('driver_earnings')
            .update({
              'total_earnings': newTotalEarnings,
              'trip_earnings': newTotalEarnings,
              'trip_count': newTripCount,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', existingEarnings['id']);
      } catch (e) {
        await Supabase.instance.client
            .from('driver_earnings')
            .insert({
              'driver_uid': user.id,
              'date': today,
              'total_earnings': driverAmount,
              'trip_earnings': driverAmount,
              'tip': 0.0,
              'trip_count': 1,
              'week_earnings': driverAmount,
              'month_earnings': driverAmount,
            });
      }
      try {
        final driverResponse = await Supabase.instance.client
            .from('driver')
            .select('number_of_rides')
            .eq('uid', user.id)
            .single();
        final currentRides = (driverResponse['number_of_rides'] as num?)?.toInt() ?? 0;
        await Supabase.instance.client
            .from('driver')
            .update({
              'number_of_rides': currentRides + 1,
            })
            .eq('uid', user.id);
      } catch (e) {
        print('Error updating driver rides count: $e');
      }
    } catch (e) {
      print('Error updating driver earnings: $e');
    }
  }
  void _switchToFinalDestination() {
    if (widget.finalDestinationLatLng != null) {
      setState(() {
        _currentDestination = widget.finalDestinationLatLng!;
        _currentDestinationName = widget.finalDestinationAddress ?? 'Final Destination';
        _isAtPickup = false;
        _isAtFinalDestination = false;
      });
      _drawRoute();
    }
  }
  @override
  void dispose() {
    _positionStream?.cancel();
    _waitingTimer?.cancel();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final Color darkBg = RydyColors.darkBg;
    final Color cardBg = RydyColors.cardBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    final step = _steps.isNotEmpty ? _steps[_currentStepIndex] : null;
    final String street = step != null ? (step['html_instructions']?.replaceAll(RegExp(r'<[^>]*>'), '') ?? 'Main St') : 'Main St';
    final String stepDistance = step != null ? (step['distance']?['text'] ?? '600 ft') : '600 ft';
    final String? maneuver = step != null ? step['maneuver'] : null;
    final IconData maneuverIcon = _getManeuverIcon(maneuver);
    String statusText;
    if (_isAtDestination()) {
      statusText = 'Arrived at destination';
    } else if (_rideStarted) {
      statusText = 'Driving to destination';
    } else {
      statusText = 'Picking up ${widget.pickupName}';
    }
    final bool atPickup = _allowDestinationCheck && _isAtDestination();
    if (!_testWidgetOverride) {
      if (atPickup && !_showWaitingWidget && !_isAtPickup) {
        setState(() {
          _isAtPickup = true;
        _showWaitingWidget = true;
        });
        _updateRideStatus('picked_up');
        _startWaitingTimer();
      } else if (!atPickup && _showWaitingWidget && _isAtPickup) {
        setState(() {
        _showWaitingWidget = false;
        });
        _stopWaitingTimer();
      }
    }
    return Scaffold(
      backgroundColor: darkBg,
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: widget.fromLatLng,
              zoom: 18,
              tilt: 60,
              bearing: _currentBearing,
            ),
            onMapCreated: (controller) async {
              mapController = controller;
              if (_mapStyle.isNotEmpty) {
                await controller.setMapStyle(_mapStyle);
              }
            },
            myLocationEnabled: false,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            polylines: _polylines,
            markers: _buildMarkers(),
            compassEnabled: false,
            trafficEnabled: false,
            buildingsEnabled: true,
            indoorViewEnabled: false,
            minMaxZoomPreference: const MinMaxZoomPreference(10, 20),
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
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(maneuverIcon, color: textColor, size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(street, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: -0.5)),
                        const SizedBox(height: 2),
                        Text(stepDistance, style: TextStyle(color: subText, fontSize: 15, fontWeight: FontWeight.w600)),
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
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, anim) => SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
              child: _showWaitingWidget
                ? _WaitingForRiderWidget(
                    key: const ValueKey('waiting'),
                    seconds: _waitingSeconds,
                    riderName: widget.pickupName,
                    onStart: () async {
                      await _updateRideStatus('in_progress');
                      setState(() {
                        _rideStarted = true;
                        _showWaitingWidget = false;
                        _showInProgressWidget = true;
                      });
                      _stopWaitingTimer();
                      _switchToFinalDestination();
                    },
                  )
                : _showInProgressWidget
                    ? _InProgressWidget(
                        onClose: () async {
                          await _updateRideStatus('cancelled');
                          Navigator.of(context).pop('cancelled');
                        },
                        atDestination: _isAtDestination() || _testAtDestination,
                        onUpdateRideStatus: _updateRideStatus,
                        onComplete: () async {
                          await _updateRideStatus('completed');
                          await _updateDriverEarnings();
                          try {
                            final rideDetails = await Supabase.instance.client
                                .from('rides')
                                .select('''
                                  id,
                                  price,
                                  from_address,
                                  to_address,
                                  passenger_uid,
                                  driver_uid,
                                  passenger:passenger_uid(name, surname),
                                  driver:driver_uid(name, surname)
                                ''')
                                .eq('id', widget.rideId!)
                                .single();
                            if (mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => RideRatingScreen(
                                    rideId: widget.rideId!,
                                    passengerId: rideDetails['passenger_uid'] ?? '',
                                    price: (rideDetails['price'] as num?)?.toDouble() ?? 0.0,
                                    fromAddress: rideDetails['from_address'] ?? '',
                                    toAddress: rideDetails['to_address'] ?? '',
                                    passengerName: rideDetails['passenger'] != null 
                                        ? "${rideDetails['passenger']['name']} ${rideDetails['passenger']['surname']}"
                                        : 'Unknown',
                                    driverName: rideDetails['driver'] != null 
                                        ? "${rideDetails['driver']['name']} ${rideDetails['driver']['surname']}"
                                        : 'Unknown',
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => RideRatingScreen(
                                    rideId: widget.rideId!,
                                    passengerId: '',
                                    price: 0.0,
                                    fromAddress: '',
                                    toAddress: '',
                                    passengerName: 'Unknown',
                                    driverName: 'Unknown',
                                  ),
                                ),
                              );
                            }
                          }
                          Navigator.of(context).pop('completed');
                        },
                      )
                    : _InfoCardWidget(
                        key: const ValueKey('info'),
                        eta: eta,
                        distance: distance,
                        statusText: statusText,
                        textColor: textColor,
                        subText: subText,
                      ),
            ),
          ),
          if (!_showWaitingWidget && !(_rideStarted && !_isAtDestination())) ...[
            Positioned(
              right: 16,
              bottom: 110,
              child: Column(
                children: [
                  _FloatingButton(
                    icon: Icons.my_location,
                      onTap: _goToUserLocation,
                    cardBg: cardBg,
                    textColor: textColor,
                  ),
                  const SizedBox(height: 16),
                  _FloatingButton(
                    icon: Icons.person_pin_circle,
                      onTap: _goToRiderLocation,
                    cardBg: cardBg,
                    textColor: textColor,
                  ),
                ],
                    ),
                  ),
                ],
            if (_rideStarted && !_isAtDestination())
              Positioned(
                right: 20,
                bottom: 180,
                child: FloatingActionButton(
                  backgroundColor: Colors.green,
                  child: const Icon(Icons.flag, color: Colors.white),
                  onPressed: () {
                    setState(() {
                      _testAtDestination = !_testAtDestination;
                    });
                  },
                  tooltip: 'Test Complete Ride Button',
                ),
              ),
            if (!_isAtDestination())
              Positioned(
                right: 20,
                bottom: 240,
                child: FloatingActionButton(
                  backgroundColor: Colors.orange,
                  child: const Icon(Icons.timer, color: Colors.white),
                  onPressed: () {
                    setState(() {
                      _testWidgetOverride = !_testWidgetOverride;
                      if (_testWidgetOverride) {
                        _showWaitingWidget = true;
                        _startWaitingTimer();
                      } else {
                        _showWaitingWidget = false;
                        _stopWaitingTimer();
                      }
                    });
                  },
                  tooltip: 'Test Widget Toggle',
                ),
              ),
          Positioned(
            top: 12,
            right: 12,
            child: GestureDetector(
              onTap: () async {
                await _updateRideStatus('cancelled');
                Navigator.of(context).pop('cancelled');
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.10),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(8),
                child: const Icon(Icons.close, color: Colors.redAccent, size: 26),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _WaitingForRiderWidget extends StatelessWidget {
  final int seconds;
  final String riderName;
  final VoidCallback onStart;
  const _WaitingForRiderWidget({
    Key? key, 
    required this.seconds, 
    required this.riderName, 
    required this.onStart
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final cardBg = RydyColors.cardBg;
    final textColor = RydyColors.textColor;
    final subText = RydyColors.subText;
    String timer = '${(seconds ~/ 60).toString().padLeft(1, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Container(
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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Waiting for rider', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 22)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: textColor, width: 1),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Text(timer, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person, color: subText, size: 24),
              const SizedBox(width: 8),
              Text(riderName, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 19)),
              const SizedBox(width: 12),
              Icon(Icons.pets, color: subText, size: 20),
              const SizedBox(width: 4),
              Text('Rider with service animal', style: TextStyle(color: subText, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: _SwipeToStartButton(onSwipe: onStart, text: 'Swipe to start'),
          ),
        ],
      ),
    );
  }
}
class _InfoCardWidget extends StatelessWidget {
  final String eta;
  final String distance;
  final String statusText;
  final Color textColor;
  final Color subText;
  const _InfoCardWidget({
    Key? key, 
    required this.eta, 
    required this.distance, 
    required this.statusText, 
    required this.textColor, 
    required this.subText
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(0),
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 18),
      decoration: BoxDecoration(
        color: RydyColors.darkBg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.access_time, color: textColor, size: 22),
              const SizedBox(width: 6),
              Text(eta, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(width: 18),
              Icon(Icons.navigation, color: textColor, size: 22),
              const SizedBox(width: 6),
              Text(distance, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 10),
          Text(statusText, style: TextStyle(color: subText, fontWeight: FontWeight.w600, fontSize: 16)),
        ],
      ),
    );
  }
}
class _SwipeToStartButton extends StatefulWidget {
  final VoidCallback onSwipe;
  final String text;
  const _SwipeToStartButton({
    Key? key, 
    required this.onSwipe, 
    required this.text
  }) : super(key: key);
  @override
  State<_SwipeToStartButton> createState() => _SwipeToStartButtonState();
}
class _SwipeToStartButtonState extends State<_SwipeToStartButton> {
  double _drag = 0;
  bool _swiped = false;
  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _drag += details.primaryDelta ?? 0;
      if (_drag < 0) _drag = 0;
    });
  }
  void _onDragEnd(DragEndDetails details) {
    final width = context.size?.width ?? 1;
    if (_drag > width * 0.6) {
      setState(() {
        _swiped = true;
      });
      widget.onSwipe();
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) setState(() { _drag = 0; _swiped = false; });
      });
    } else {
      setState(() {
        _drag = 0;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            decoration: BoxDecoration(
              color: RydyColors.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: RydyColors.subText.withOpacity(0.3), width: 2),
            ),
            child: Center(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 120),
                opacity: _swiped ? 0.0 : 1.0,
                child: Text(
                  widget.text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: RydyColors.subText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: _drag,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              curve: Curves.easeOut,
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.blueAccent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.arrow_forward, color: Colors.white, size: 28),
            ),
          ),
        ],
      ),
    );
  }
}
class _InProgressWidget extends StatelessWidget {
  final VoidCallback onClose;
  final bool atDestination;
  final VoidCallback? onComplete;
  final Future<void> Function(String)? onUpdateRideStatus;
  const _InProgressWidget({
    Key? key, 
    required this.onClose, 
    required this.atDestination, 
    this.onComplete,
    this.onUpdateRideStatus,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final cardBg = RydyColors.cardBg;
    final darkBg = RydyColors.darkBg;
    final textColor = RydyColors.textColor;
    final subText = RydyColors.subText;
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.only(left: 0, right: 0, bottom: 0),
          padding: const EdgeInsets.only(top: 18, left: 0, right: 0, bottom: 0),
          decoration: BoxDecoration(
            color: darkBg,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.4),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: Text(
                        atDestination
                            ? 'Arrived to the destination'
                            : 'Arriving In 10 min',
                        key: ValueKey<bool>(atDestination),
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: cardBg.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: darkBg,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 32,
                          backgroundColor: cardBg,
                          backgroundImage: null,
                          child: Icon(Icons.person, color: subText, size: 40),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Jane Cooper', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 18)),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 18),
                                const SizedBox(width: 4),
                                Text('4.9', style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 15)),
                                const SizedBox(width: 12),
                                Icon(Icons.directions_car, color: subText, size: 18),
                                const SizedBox(width: 4),
                                Text('210 rides', style: TextStyle(color: subText, fontSize: 15)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, color: textColor, size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '4140 Parker Rd. Allentown, New Mexico',
                            style: TextStyle(color: textColor, fontWeight: FontWeight.w500, fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: atDestination ? onComplete : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: atDestination ? cardBg : darkBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 8,
                    ),
                    child: Text(
                      'Complete Ride',
                      style: TextStyle(
                        color: atDestination ? textColor : subText,
                        fontWeight: FontWeight.bold,
                        fontSize: 19,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: GestureDetector(
            onTap: () async {
              if (onUpdateRideStatus != null) {
                await onUpdateRideStatus!('cancelled');
              }
              Navigator.of(context).pop('cancelled');
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.10),
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.close, color: Colors.redAccent, size: 26),
            ),
          ),
        ),
      ],
    );
  }
}
class _FloatingButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color cardBg;
  final Color textColor;
  const _FloatingButton({
    required this.icon,
    required this.onTap,
    required this.cardBg,
    required this.textColor,
  });
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      elevation: 6,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: cardBg,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.13),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: textColor, size: 28),
        ),
      ),
    );
  }
}