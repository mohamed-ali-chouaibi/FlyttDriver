import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:math' show min, max, sin, cos, sqrt, atan2, pi, pow;
import 'dart:typed_data';
import '../utils/app_localizations.dart';
import 'passenger_history_screen.dart';
import 'passenger_messages_screen.dart';
import 'passenger_profile_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'payment_screen.dart';
import '../settings/personal_info_screen.dart';
import 'promotions_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import '../utils/theme_provider.dart';
import '../utils/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'ride_request_card.dart';
import 'package:google_polyline_algorithm/google_polyline_algorithm.dart' as poly;
import 'navigation_to_rider_screen.dart';
import 'package:camera/camera.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'work_hub_screen.dart';
import 'dart:async';
import '../utils/shared_preferences_util.dart';
import '../settings/support_screen.dart';
import '../settings/about_screen.dart';
import '../driver/driver_subscription_screen.dart';
import 'components/home_drawer.dart';
import 'components/home_earnings_badge.dart';
import 'components/home_safety_toolkit.dart';
import 'components/home_bottom_sheet.dart';
const String _darkMapStyle = '''
[
  {
    "elementType": "geometry",
    "stylers": [
      { "color": "#1A1A1A" }
    ]
  },
  {
    "elementType": "labels.text.fill",
    "stylers": [
      { "color": "#FFFFFF" }
    ]
  },
  {
    "elementType": "labels.text.stroke",
    "stylers": [
      { "color": "#1A1A1A" }
    ]
  },
  {
    "featureType": "administrative",
    "elementType": "geometry",
    "stylers": [
      { "color": "#2B2B2B" }
    ]
  },
  {
    "featureType": "poi",
    "elementType": "geometry",
    "stylers": [
      { "color": "#2B2B2B" }
    ]
  },
  {
    "featureType": "poi.park",
    "elementType": "geometry",
    "stylers": [
      { "color": "#232323" }
    ]
  },
  {
    "featureType": "road",
    "elementType": "geometry",
    "stylers": [
      { "color": "#2B2B2B" }
    ]
  },
  {
    "featureType": "road",
    "elementType": "labels.text.fill",
    "stylers": [
      { "color": "#BBBBBB" }
    ]
  },
  {
    "featureType": "road.highway",
    "elementType": "geometry",
    "stylers": [
      { "color": "#444444" }
    ]
  },
  {
    "featureType": "transit",
    "stylers": [
      { "visibility": "off" }
    ]
  },
  {
    "featureType": "water",
    "stylers": [
      { "color": "#1E1E1E" }
    ]
  }
]
''';
String getPoliceNumberForCountry(String countryCode) {
  switch (countryCode) {
    case '+216': 
      return '197';
    case '+33': 
      return '17';
    case '+49': 
      return '110';
    case '+372': 
      return '112';
    case '+370': 
      return '112';
    default:
      return '112'; 
  }
}
class PassengerHomeScreen extends StatefulWidget {
  const PassengerHomeScreen({Key? key}) : super(key: key);
  @override
  State<PassengerHomeScreen> createState() => _PassengerHomeScreenState();
}
class _PassengerHomeScreenState extends State<PassengerHomeScreen> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  TextAlign get _textAlign {
    final appLocalizations = Provider.of<AppLocalizations>(context, listen: true);
    return appLocalizations.locale.languageCode == 'ar' ? TextAlign.right : TextAlign.left;
  }
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  bool _showMapView = false;
  GoogleMapController? _mapController;
  LatLng? _currentPosition;
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  Map<String, dynamic>? _userData;
  bool _isOnline = false;
  List<LatLng> _polylinePoints = [];
  Set<Polyline> _polylines = {};
  LatLng? _riderLocation;
  LatLng? _destinationLocation;
  Map<String, dynamic>? _currentRideRequest;
  bool _isRecording = false;
  String? _audioFilePath;
  late final AudioRecorder _audioRecorder;
  bool _showRecordingModal = false;
  List<Map<String, dynamic>> _availableRideRequests = [];
  bool _showRequestsModal = false;
  bool _isLoadingRequests = false;
  bool get _isDriver => _userData != null && _userData!['is_driver'] == true; 
  Map<String, dynamic>? _todayEarnings;
  bool _isLoadingEarnings = false;
  Duration _onlineDuration = Duration.zero;
  String? _todayEarningsId; 
  DateTime? _lastPauseTime; 
  DateTime? _lastOnlineStartTime; 
  Timer? _onlineTimer;
  Timer? _dailyResetTimer;
  Timer? _rideRequestRefreshTimer;
  RealtimeChannel? _driverRequestsChannel;
  Map<String, dynamic>? _lastTrip;
  bool _isLoadingLastTrip = false;
  bool _showingLastTrip = false;
  String? _activeRideId;
  bool _hasActiveRide = false;
  bool _petEnabled = false;
  Set<Circle> _surgeCircles = {};
  Circle? _userLocationCircle;
  Set<Polygon> _surgePolygons = {};
  Set<Polygon> _surgeRectangles = {};
  List<Map<String, dynamic>> _surgePlaces = [];
  bool _isLoadingSurgePlaces = false;
  bool _showSurgePlaces = true;
  Set<Marker> _rideRequestMarkers = {};
  BitmapDescriptor? _userArrowMarker;
  BitmapDescriptor? _riderMarker;
  BitmapDescriptor? _destinationMarker;
  BitmapDescriptor? _userLocationIcon;
  BitmapDescriptor? _userLocationIconSmall;
  BitmapDescriptor? _userLocationIconLarge;
  Marker? _userLocationMarker;
  StreamSubscription<Position>? _positionSubscription;
  LatLng? _lastLocationForBearing;
  double _headingDegrees = 0;
  static const double _userMarkerAnchorY = 0.5;
  double _currentZoom = 16.0;
  Set<String> _previousRideRequestIds = {};
  AudioPlayer? _notificationPlayer;
  static const String _rejectedRidesKey = 'rejected_rides';
  Timer? _driverRequestTimer;
  Map<String, dynamic>? _currentDriverRequest;
  bool _isProcessingDriverRequest = false;
  List<Map<String, dynamic>> _pendingDriverRequests = [];
  bool _isLoadingDriverRequests = false;
  @override
  void initState() {
    super.initState();
    _audioRecorder = AudioRecorder();
    _loadUserLocationIcon();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _currentRideRequest = null;
    _notificationPlayer = AudioPlayer();
    _startDailyResetTimer();
    WidgetsBinding.instance.addObserver(this);
    _initializeData();
  }
  Future<void> _initializeData() async {
    unawaited(_loadDataInBackground());
  }
  Future<void> _loadDataInBackground() async {
    try {
      await Future.wait([
        _fetchUserData(),
        _getCurrentLocation(),
        _createCustomMarkers(), 
      ]);
      unawaited(_fetchTodayEarnings());
      unawaited(_loadSurgePlaces());
      unawaited(_drawPolyline());
      unawaited(_checkForActiveRides());
      unawaited(_loadRejectedRides());
    } catch (e) {
      print('Background data loading error: $e');
    }
  }
  Future<void> _startRecording() async {
    final dir = await getTemporaryDirectory();
    final audioPath = '${dir.path}/ride_record_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _audioRecorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000),
      path: audioPath,
    );
    setState(() {
      _isRecording = true;
      _showRecordingModal = true;
      _audioFilePath = audioPath;
    });
  }
  Future<void> _stopRecording() async {
    final audioFilePath = await _audioRecorder.stop();
    setState(() {
      _isRecording = false;
      _showRecordingModal = false;
      _audioFilePath = audioFilePath;
    });
    ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppLocalizations.of(context).translate('audio_recording_saved'))),
    );
  }
  void _shareRide() async {
            final shareText = AppLocalizations.of(context).translate('track_my_ride');
        await Share.share(shareText, subject: AppLocalizations.of(context).translate('follow_my_ride_subject'));
  }
  @override
  void didUpdateWidget(covariant PassengerHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
  }
  @override
  void dispose() {
    try {
      _driverRequestsChannel?.unsubscribe();
    } catch (_) {}
    _controller.dispose();
    _onlineTimer?.cancel();
    _dailyResetTimer?.cancel();
    _rideRequestRefreshTimer?.cancel();
    _driverRequestTimer?.cancel();
    _notificationPlayer?.dispose();
    _positionSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    print('=== LIFECYCLE STATE CHANGE: $state ===');
    print('_isOnline: $_isOnline, _isDriver: $_isDriver');
    if (state == AppLifecycleState.paused) {
      if (_isOnline && _isDriver) {
        _lastPauseTime = DateTime.now();
        print('App paused at: $_lastPauseTime');
        print('Current online time: $_onlineDuration');
        _onlineTimer?.cancel(); 
        print('Timer cancelled');
      } else {
        print('Not online or not driver, skipping pause handling');
      }
    } else if (state == AppLifecycleState.detached) {
      if (_isOnline && _isDriver) {
        print('App being closed, saving online time immediately');
        _onlineTimer?.cancel();
        _saveOnlineTimeToDatabase();
      }
    } else if (state == AppLifecycleState.resumed) {
      print('App resumed at: ${DateTime.now()}');
      if (_isOnline && _isDriver) {
        print('Driver is online, calculating elapsed time');
        _calculateElapsedTimeAndContinue();
      } else {
        print('Not online or not driver, skipping resume handling');
      }
    }
    print('=== END LIFECYCLE STATE CHANGE ===');
  }
  void _showRideRequest(Map<String, dynamic> request) async {
    setState(() {
      _currentRideRequest = request;
    });
    _controller.forward();
    await _drawPolylineFromCurrentToRiderToDestination();
  }
  Future<void> _playNotificationSound() async {
    try {
      await _notificationPlayer?.play(AssetSource('sounds/notification.mp3'));
    } catch (e) {
      print('Error playing notification sound: $e');
    }
  }
  Future<void> _triggerVibration() async {
    try {
      await Haptics.vibrate(HapticsType.heavy);
    } catch (e) {
      print('Error triggering vibration: $e');
    }
  }
  Future<void> _notifyNewRideRequest(List<Map<String, dynamic>> newRequests) async {
    final newRequestIds = newRequests.map((r) => r['id'].toString()).toSet();
    final actuallyNewRequests = newRequestIds.difference(_previousRideRequestIds);
    if (actuallyNewRequests.isNotEmpty) {
      print('🔔 New ride request(s) detected: $actuallyNewRequests');
      await Future.wait([
        _triggerVibration(),
        _playNotificationSound(),
      ]);
      _previousRideRequestIds.addAll(actuallyNewRequests);
    }
  }
  void _hideRideRequest() {
    _controller.reverse().then((_) {
      setState(() {
        _currentRideRequest = null;
        _polylines = {}; 
        _rideRequestMarkers = {}; 
      });
    });
  }
  void _rejectRideRequest() async {
    if (_currentRideRequest == null) {
      _hideRideRequest();
      return;
    }
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      _hideRideRequest();
      return;
    }
    final String rideId = _currentRideRequest!["id"];
    print('❌ Rejecting ride request: $rideId');
    try {
      await Supabase.instance.client
          .from('driver_requests')
          .update({
            'status': 'rejected',
            'responded_at': DateTime.now().toIso8601String(),
          })
          .eq('ride_id', rideId)
          .eq('driver_uid', user.id)
          .eq('status', 'pending');
      print('✅ Driver request rejected for ride: $rideId');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).translate('ride_request_rejected'))),
      );
    } catch (e) {
      print('❌ Error rejecting ride request: $e');
    }
    _hideRideRequest();
  }
  void _navigateToRider() async {
    print('🚗 _navigateToRider() called!');
    setState(() {
      _isLoadingRequests = true;
    });
    try {
      if (_currentRideRequest != null) {
        final user = Supabase.instance.client.auth.currentUser;
        if (user != null) {
          final String rideId = _currentRideRequest!["id"];
          print('✅ Accepting ride request: $rideId');
          try {
            print('🔄 Driver accepting ride: $rideId');
            await Supabase.instance.client
                .from('driver_requests')
                .update({
                  'status': 'accepted',
                  'responded_at': DateTime.now().toIso8601String(),
                })
                .eq('ride_id', rideId)
                .eq('driver_uid', user.id)
                .eq('status', 'pending');
            print('✅ Updated driver_requests table for ride: $rideId');
            await Supabase.instance.client
                .from('rides')
                .update({
                  'driver_uid': user.id,
                  'status': 'accepted',
                })
                .eq('id', rideId);
            print('✅ Updated rides table for ride: $rideId');
            await Supabase.instance.client
                .from('driver_requests')
                .update({
                  'status': 'expired',
                  'responded_at': DateTime.now().toIso8601String(),
                })
                .eq('ride_id', rideId)
                .neq('driver_uid', user.id)
                .eq('status', 'pending');
            print('✅ Expired all other pending requests for ride: $rideId');
            setState(() {
              _hasActiveRide = true;
              _activeRideId = rideId;
            });
          } catch (e) {
            print('❌ Error accepting ride request: $e');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppLocalizations.of(context).translate('error_accepting_ride') + e.toString())),
            );
            return;
          }
        }
      }
      print('📍 Getting current location...');
      final position = await Geolocator.getCurrentPosition();
      final LatLng userLatLng = LatLng(position.latitude, position.longitude);
      print('📍 Current location: $userLatLng');
      final String pickupName = _currentRideRequest != null 
                  ? '${(_currentRideRequest!["passenger"] as Map<String, dynamic>?)?['name'] ?? AppLocalizations.of(context).translate('default_passenger_name')} ${(_currentRideRequest!["passenger"] as Map<String, dynamic>?)?['surname'] ?? AppLocalizations.of(context).translate('default_passenger_surname')}'
        : AppLocalizations.of(context).translate('rider');
      final String? rideId = _currentRideRequest?["id"];
          String pickupAddress = AppLocalizations.of(context).translate('default_location');
    String destinationAddress = AppLocalizations.of(context).translate('default_location');
      LatLng pickupLatLng = userLatLng; 
      LatLng destinationLatLng = userLatLng; 
      if (_currentRideRequest != null) {
        pickupAddress = _currentRideRequest!["from_address"] ?? AppLocalizations.of(context).translate('default_location');
        destinationAddress = _currentRideRequest!["to_address"] ?? AppLocalizations.of(context).translate('default_location');
        print('📍 Pickup address from DB: $pickupAddress');
        print('🎯 Destination address from DB: $destinationAddress');
        try {
          final apiKey = 'AIzaSyDaIk1468iXr5IaRhHvYe32tnWgLqyyTg4';
          final pickupGeocodeUrl = 'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(pickupAddress)}&key=$apiKey';
          final pickupResponse = await http.get(Uri.parse(pickupGeocodeUrl));
          final pickupData = json.decode(pickupResponse.body);
          if (pickupData['results'] != null && pickupData['results'].isNotEmpty) {
            final location = pickupData['results'][0]['geometry']['location'];
            pickupLatLng = LatLng(location['lat'], location['lng']);
            print('📍 Geocoded pickup location: $pickupLatLng');
          }
        } catch (e) {
          print('❌ Geocoding pickup address failed: $e');
          pickupLatLng = LatLng(userLatLng.latitude + 0.01, userLatLng.longitude + 0.01);
        }
        try {
          final apiKey = 'AIzaSyDaIk1468iXr5IaRhHvYe32tnWgLqyyTg4';
          final destGeocodeUrl = 'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(destinationAddress)}&key=$apiKey';
          final destResponse = await http.get(Uri.parse(destGeocodeUrl));
          final destData = json.decode(destResponse.body);
          if (destData['results'] != null && destData['results'].isNotEmpty) {
            final location = destData['results'][0]['geometry']['location'];
            destinationLatLng = LatLng(location['lat'], location['lng']);
            print('🎯 Geocoded destination location: $destinationLatLng');
          }
        } catch (e) {
          print('❌ Geocoding destination address failed: $e');
          destinationLatLng = LatLng(userLatLng.latitude + 0.02, userLatLng.longitude + 0.02);
        }
      } else {
        pickupLatLng = LatLng(userLatLng.latitude + 0.01, userLatLng.longitude + 0.01);
        destinationLatLng = LatLng(userLatLng.latitude + 0.02, userLatLng.longitude + 0.02);
      }
      print('🎯 Starting navigation to: $pickupName');
      print('📍 From: $pickupAddress ($pickupLatLng)');
      print('🎯 To: $destinationAddress ($destinationLatLng)');
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NavigationToRiderScreen(
            fromLatLng: userLatLng, 
            toLatLng: pickupLatLng, 
            pickupName: pickupName,
            rideId: rideId,
            finalDestinationLatLng: destinationLatLng, 
            finalDestinationAddress: destinationAddress, 
          ),
        ),
      );
      if (result == 'completed' && rideId != null) {
        await _completeRide(rideId);
      } else if (result == 'cancelled' && rideId != null) {
        setState(() {
          _hasActiveRide = false;
          _activeRideId = null;
        });
        print('🚫 Ride was cancelled, resetting active ride state');
      }
      print('✅ Navigation screen opened successfully');
      _hideRideRequest();
    } catch (e) {
      print('Error navigating to rider: $e');
      final position = await Geolocator.getCurrentPosition();
      final LatLng userLatLng = LatLng(position.latitude, position.longitude);
      final LatLng fallbackPickup = LatLng(userLatLng.latitude + 0.01, userLatLng.longitude + 0.01);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NavigationToRiderScreen(
            fromLatLng: userLatLng,
            toLatLng: fallbackPickup,
            pickupName: AppLocalizations.of(context).translate('rider'),
            rideId: _currentRideRequest?["id"],
          ),
        ),
      );
      _hideRideRequest();
    } finally {
      setState(() {
        _isLoadingRequests = false;
      });
    }
  }
  Future<void> _fetchUserData() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    dynamic response;
    bool isDriver = false;
    try {
    if (user.id.isNotEmpty) {
      response = await Supabase.instance.client
          .from('driver')
          .select()
          .eq('uid', user.id)
          .single();
        isDriver = true;
        print('Found user in driver table: ${response['name']}');
    } else if (user.phone != null && user.phone!.isNotEmpty) {
      response = await Supabase.instance.client
          .from('driver')
          .select()
          .eq('phone', user.phone!)
          .single();
        isDriver = true;
        print('Found user in driver table by phone: ${response['name']}');
      }
    } catch (e) {
      print('User not found in driver table, trying passenger table...');
      try {
        if (user.id.isNotEmpty) {
          response = await Supabase.instance.client
              .from('passenger')
              .select()
              .eq('uid', user.id)
              .single();
          isDriver = false;
          print('Found user in passenger table: ${response['name']}');
        } else if (user.phone != null && user.phone!.isNotEmpty) {
          response = await Supabase.instance.client
              .from('passenger')
              .select()
              .eq('phone', user.phone!)
              .single();
          isDriver = false;
          print('Found user in passenger table by phone: ${response['name']}');
        }
      } catch (e2) {
        print('User not found in either table: $e2');
      return;
    }
    }
    setState(() {
      _userData = response;
      if (_userData != null) {
        _userData!['is_driver'] = isDriver;
      }
    });
  }
  Future<void> _fetchTodayEarnings() async {
    if (!_isDriver) return;
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      final today = DateTime.now().toIso8601String().split('T')[0]; 
      Map<String, dynamic>? earnings;
      try {
        earnings = await Supabase.instance.client
            .from('driver_earnings')
            .select()
            .eq('driver_uid', user.id)
            .eq('date', today)
            .single();
      } catch (e) {
        earnings = await Supabase.instance.client
            .from('driver_earnings')
            .insert({
              'driver_uid': user.id,
              'date': today,
              'total_earnings': 0.0,
              'trip_earnings': 0.0,
              'tip': 0.0,
              'trip_count': 0,
              'time_online': '00:00:00',
              'week_earnings': 0.0,
              'month_earnings': 0.0,
            })
            .select()
            .single();
        if (earnings != null && earnings['id'] != null) {
          _todayEarningsId = earnings['id'];
          print('Created new earnings record with ID: $_todayEarningsId');
        }
      }
      if (mounted) {
        setState(() {
          _todayEarnings = earnings;
          final timeOnline = earnings != null ? earnings['time_online'] : null;
          if (timeOnline is Duration) {
            _onlineDuration = timeOnline;
          } else if (timeOnline is String) {
            final parts = timeOnline.split(":");
            if (parts.length == 3) {
              _onlineDuration = Duration(
                hours: int.tryParse(parts[0]) ?? 0,
                minutes: int.tryParse(parts[1]) ?? 0,
                seconds: int.tryParse(parts[2]) ?? 0,
              );
              print('Loaded online duration from DB: $_onlineDuration'); 
            } else {
              _onlineDuration = Duration.zero;
            }
          } else {
            _onlineDuration = Duration.zero;
          }
          _isLoadingEarnings = false;
        });
      }
    } catch (e) {
      print('Error fetching/creating earnings: $e');
      if (mounted) {
        setState(() {
          _todayEarnings = {
            'total_earnings': 0.0,
            'trip_count': 0,
            'time_online': '00:00:00',
          };
          _onlineDuration = Duration.zero;
          _isLoadingEarnings = false;
        });
      }
    }
  }
  Future<void> _updateEarnings(double rideEarnings, {double tip = 0.0}) async {
    if (!_isDriver) return;
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      final today = DateTime.now().toIso8601String().split('T')[0];
      Map<String, dynamic>? existingEarnings;
      try {
        existingEarnings = await Supabase.instance.client
            .from('driver_earnings')
            .select()
            .eq('driver_uid', user.id)
            .eq('date', today)
            .single();
      } catch (e) {
      }
      if (existingEarnings != null) {
        final newTotalEarnings = (existingEarnings['total_earnings'] as num) + rideEarnings;
        final newTripCount = (existingEarnings['trip_count'] as num) + 1;
        final newTip = (existingEarnings['tip'] as num) + tip;
        await Supabase.instance.client
            .from('driver_earnings')
            .update({
              'total_earnings': newTotalEarnings,
              'trip_count': newTripCount,
              'tip': newTip,
            })
            .eq('id', existingEarnings['id']);
      } else {
        await Supabase.instance.client
            .from('driver_earnings')
            .insert({
              'driver_uid': user.id,
              'date': today,
              'total_earnings': rideEarnings,
              'trip_earnings': rideEarnings,
              'tip': tip,
              'trip_count': 1,
              'week_earnings': rideEarnings,
              'month_earnings': rideEarnings,
            });
      }
      await _fetchTodayEarnings();
    } catch (e) {
      print('Error updating earnings: $e');
    }
  }
    Future<void> _getCurrentLocation() async {
		try {
			bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
			if (!serviceEnabled) {
				return;
			}
			LocationPermission permission = await Geolocator.checkPermission();
			if (permission == LocationPermission.denied) {
				permission = await Geolocator.requestPermission();
				if (permission == LocationPermission.denied) {
					return;
				}
			}
			if (permission == LocationPermission.deniedForever) {
				return;
			}
			Position position = await Geolocator.getCurrentPosition(
				desiredAccuracy: LocationAccuracy.medium, 
				timeLimit: const Duration(seconds: 5), 
			);
			setState(() {
				_currentPosition = LatLng(position.latitude, position.longitude);
			});
			if (_mapController != null && _currentPosition != null) {
				_mapController!.animateCamera(
					CameraUpdate.newCameraPosition(
						CameraPosition(target: _currentPosition!, zoom: 16, tilt: 0),
					),
				);
			}
			_startLocationStream();
		} catch (e) {
			print('Error getting location: $e');
		}
	}
    Future<void> _loadSurgePlaces() async {
    if (!_isDriver) return; 
      setState(() {
      _isLoadingSurgePlaces = true;
    });
    try {
      final mockSurgePlaces = [
        {
          'id': 'surge_1',
          'name': 'Downtown Tunis',
          'location': const LatLng(36.81897, 10.16579),
          'surge_multiplier': 1.4,
          'demand_level': 'High',
          'estimated_earnings': 25.0,
          'active_drivers': 3,
          'wait_time': '5-10 min',
          'shape_type': 'circle', 
        },
        {
          'id': 'surge_2',
          'name': 'Carthage Airport',
          'location': const LatLng(36.8519, 10.2272),
          'surge_multiplier': 1.5,
          'demand_level': 'Very High',
          'estimated_earnings': 30.0,
          'active_drivers': 1,
          'wait_time': '2-5 min',
          'shape_type': 'polygon', 
        },
        {
          'id': 'surge_3',
          'name': 'La Marsa Beach',
          'location': const LatLng(36.8781, 10.3247),
          'surge_multiplier': 1.2,
          'demand_level': 'Medium',
          'estimated_earnings': 20.0,
          'active_drivers': 5,
          'wait_time': '10-15 min',
          'shape_type': 'rectangle', 
        },
        {
          'id': 'surge_4',
          'name': 'Sidi Bou Said',
          'location': const LatLng(36.8711, 10.3414),
          'surge_multiplier': 1.3,
          'demand_level': 'High',
          'estimated_earnings': 22.0,
          'active_drivers': 2,
          'wait_time': '5-8 min',
          'shape_type': 'polygon', 
        },
        {
          'id': 'surge_5',
          'name': 'Tunis Mall',
          'location': const LatLng(36.8065, 10.1815),
          'surge_multiplier': 1.1,
          'demand_level': 'Medium',
          'estimated_earnings': 18.0,
          'active_drivers': 4,
          'wait_time': '8-12 min',
          'shape_type': 'circle', 
        },
      ];
      setState(() {
        _surgePlaces = mockSurgePlaces;
        _surgeCircles = _createSurgeCircles(mockSurgePlaces);
        _surgePolygons = _createSurgePolygons(mockSurgePlaces);
        _surgeRectangles = _createSurgeRectangles(mockSurgePlaces);
        _isLoadingSurgePlaces = false;
      });
    } catch (e) {
      print('Error loading surge places: $e');
      setState(() {
        _isLoadingSurgePlaces = false;
      });
    }
  }
  Future<void> _createCustomMarkers() async {
    	final PictureRecorder recorder = PictureRecorder();
	final Canvas canvas = Canvas(recorder);
	const double size = 12;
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
    final Paint riderPaint = Paint()..color = Colors.green[700]!;
    final Offset center = Offset(size/2, size/2-16);
    canvas2.drawCircle(center, 22, riderPaint);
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
    canvas2.drawCircle(center, 18, Paint()..color = Colors.white);
    final img2 = await rec2.endRecording().toImage(size.toInt(), size.toInt());
    final data2 = await img2.toByteData(format: ImageByteFormat.png);
    _riderMarker = BitmapDescriptor.fromBytes(data2!.buffer.asUint8List());
    final PictureRecorder rec3 = PictureRecorder();
    final Canvas canvas3 = Canvas(rec3);
    final Paint destPaint = Paint()..color = Colors.green[700]!;
    final Offset destCenter = Offset(size/2, size/2-16);
    canvas3.drawCircle(destCenter, 22, destPaint);
    final double destStickTop = destCenter.dy + 22;
    final double destStickBottom = size/2+24-7 + 10;
    final Paint destStickPaint = Paint()
      ..color = Colors.green[700]!
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas3.drawLine(
      Offset(size/2, destStickTop),
      Offset(size/2, destStickBottom),
      destStickPaint,
    );
    canvas3.drawRect(
      Rect.fromCenter(center: destCenter, width: 16, height: 16),
      Paint()..color = Colors.white,
    );
    final img3 = await rec3.endRecording().toImage(size.toInt(), size.toInt());
    final data3 = await img3.toByteData(format: ImageByteFormat.png);
    _destinationMarker = BitmapDescriptor.fromBytes(data3!.buffer.asUint8List());
    setState(() {});
  }
  Set<Circle> _createSurgeCircles(List<Map<String, dynamic>> surgePlaces) {
    final Set<Circle> circles = {};
    for (final place in surgePlaces) {
      final location = place['location'] as LatLng;
      final surgeMultiplier = place['surge_multiplier'] as double;
      final shapeType = place['shape_type'] as String? ?? 'circle';
      if (shapeType == 'circle') {
        final circleColor = _getSurgeShapeColor(surgeMultiplier);
        final circleRadius = _getSurgeShapeSize(surgeMultiplier);
        circles.add(
          Circle(
            circleId: CircleId(place['id']),
            center: location,
            radius: circleRadius,
            fillColor: circleColor.withOpacity(0.3),
            strokeColor: circleColor,
            strokeWidth: 3,
            onTap: () => _showSurgePlaceDetails(place),
          ),
        );
      }
    }
    return circles;
  }
  Set<Polygon> _createSurgePolygons(List<Map<String, dynamic>> surgePlaces) {
    final Set<Polygon> polygons = {};
    for (final place in surgePlaces) {
      final location = place['location'] as LatLng;
      final surgeMultiplier = place['surge_multiplier'] as double;
      final shapeType = place['shape_type'] as String? ?? 'circle';
      if (shapeType == 'polygon') {
        final polygonColor = _getSurgeShapeColor(surgeMultiplier);
        final polygonSize = _getSurgeShapeSize(surgeMultiplier);
        final points = _createHexagonPoints(location, polygonSize);
        polygons.add(
          Polygon(
            polygonId: PolygonId(place['id']),
            points: points,
            fillColor: polygonColor.withOpacity(0.3),
            strokeColor: polygonColor,
            strokeWidth: 3,
            onTap: () => _showSurgePlaceDetails(place),
          ),
        );
      }
    }
    return polygons;
  }
  Set<Polygon> _createSurgeRectangles(List<Map<String, dynamic>> surgePlaces) {
    final Set<Polygon> rectangles = {};
    for (final place in surgePlaces) {
      final location = place['location'] as LatLng;
      final surgeMultiplier = place['surge_multiplier'] as double;
      final shapeType = place['shape_type'] as String? ?? 'circle';
      if (shapeType == 'rectangle') {
        final rectangleColor = _getSurgeShapeColor(surgeMultiplier);
        final rectangleSize = _getSurgeShapeSize(surgeMultiplier);
        final points = _createRectanglePoints(location, rectangleSize);
        rectangles.add(
          Polygon(
            polygonId: PolygonId(place['id']),
            points: points,
            fillColor: rectangleColor.withOpacity(0.3),
            strokeColor: rectangleColor,
            strokeWidth: 3,
            onTap: () => _showSurgePlaceDetails(place),
          ),
        );
      }
    }
    return rectangles;
  }
  double _getMarkerHue(double surgeMultiplier) {
    if (surgeMultiplier >= 1.4) return BitmapDescriptor.hueRed; 
    if (surgeMultiplier >= 1.3) return BitmapDescriptor.hueOrange; 
    if (surgeMultiplier >= 1.2) return BitmapDescriptor.hueYellow; 
    return BitmapDescriptor.hueGreen; 
  }
  Color _getSurgeShapeColor(double surgeMultiplier) {
    if (surgeMultiplier >= 1.4) return Colors.red;
    if (surgeMultiplier >= 1.3) return Colors.orange;
    if (surgeMultiplier >= 1.2) return Colors.yellow;
    return Colors.green;
  }
  double _getSurgeShapeSize(double surgeMultiplier) {
    if (surgeMultiplier >= 1.4) return 600.0; 
    if (surgeMultiplier >= 1.3) return 500.0; 
    if (surgeMultiplier >= 1.2) return 400.0; 
    return 300.0; 
  }
  List<LatLng> _createHexagonPoints(LatLng center, double radius) {
    final List<LatLng> points = [];
    const int sides = 6;
    for (int i = 0; i < sides; i++) {
      final angle = (2 * pi * i) / sides;
      final lat = center.latitude + (radius / 111000) * cos(angle);
      final lng = center.longitude + (radius / (111000 * cos(center.latitude * pi / 180))) * sin(angle);
      points.add(LatLng(lat, lng));
    }
    return points;
  }
  List<LatLng> _createRectanglePoints(LatLng center, double size) {
    final List<LatLng> points = [];
    final halfSize = size / 2;
    final latOffset = halfSize / 111000;
    final lngOffset = halfSize / (111000 * cos(center.latitude * pi / 180));
    points.add(LatLng(center.latitude - latOffset, center.longitude - lngOffset)); 
    points.add(LatLng(center.latitude - latOffset, center.longitude + lngOffset)); 
    points.add(LatLng(center.latitude + latOffset, center.longitude + lngOffset)); 
    points.add(LatLng(center.latitude + latOffset, center.longitude - lngOffset)); 
    return points;
  }
  void _showSurgePlaceDetails(Map<String, dynamic> surgePlace) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => SurgePlaceDetailsSheet(surgePlace: surgePlace),
    );
  }
  Future<void> _drawPolyline() async {
    if (_currentPosition != null && _riderLocation != null && _destinationLocation != null && _currentRideRequest == null) {
      setState(() {
        _polylinePoints = [
          _currentPosition!,
          _riderLocation!,
          _destinationLocation!,
        ];
        _polylines = {
          Polyline(
            polylineId: PolylineId('route'),
            color: RydyColors.cardBg,
            width: 6,
            points: _polylinePoints,
          ),
        };
      });
    }
  }
  Future<void> _drawPolylineFromCurrentToRiderToDestination() async {
    if (_currentRideRequest == null) return;
    try {
    final position = await Geolocator.getCurrentPosition();
    final LatLng userLatLng = LatLng(position.latitude, position.longitude);
          String pickupAddress = _currentRideRequest!["from_address"] ?? AppLocalizations.of(context).translate('default_location');
    String destinationAddress = _currentRideRequest!["to_address"] ?? AppLocalizations.of(context).translate('default_location');
      LatLng riderLatLng = userLatLng; 
      try {
        final apiKey = 'AIzaSyDaIk1468iXr5IaRhHvYe32tnWgLqyyTg4';
        final pickupGeocodeUrl = 'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(pickupAddress)}&key=$apiKey';
        final pickupResponse = await http.get(Uri.parse(pickupGeocodeUrl));
        final pickupData = json.decode(pickupResponse.body);
        if (pickupData['results'] != null && pickupData['results'].isNotEmpty) {
          final location = pickupData['results'][0]['geometry']['location'];
          riderLatLng = LatLng(location['lat'], location['lng']);
        }
      } catch (e) {
        print('Geocoding pickup address failed: $e');
        riderLatLng = LatLng(userLatLng.latitude + 0.01, userLatLng.longitude + 0.01);
      }
      LatLng destinationLatLng = userLatLng; 
      try {
        final apiKey = 'AIzaSyDaIk1468iXr5IaRhHvYe32tnWgLqyyTg4';
        final destGeocodeUrl = 'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(destinationAddress)}&key=$apiKey';
        final destResponse = await http.get(Uri.parse(destGeocodeUrl));
        final destData = json.decode(destResponse.body);
        if (destData['results'] != null && destData['results'].isNotEmpty) {
          final location = destData['results'][0]['geometry']['location'];
          destinationLatLng = LatLng(location['lat'], location['lng']);
        }
      } catch (e) {
        print('Geocoding destination address failed: $e');
        destinationLatLng = LatLng(userLatLng.latitude + 0.02, userLatLng.longitude + 0.02);
      }
    final String apiKey = 'AIzaSyDaIk1468iXr5IaRhHvYe32tnWgLqyyTg4';
    final url1 = 'https://maps.googleapis.com/maps/api/directions/json?origin=${userLatLng.latitude},${userLatLng.longitude}&destination=${riderLatLng.latitude},${riderLatLng.longitude}&key=$apiKey';
    final url2 = 'https://maps.googleapis.com/maps/api/directions/json?origin=${riderLatLng.latitude},${riderLatLng.longitude}&destination=${destinationLatLng.latitude},${destinationLatLng.longitude}&key=$apiKey';
    final response1 = await http.get(Uri.parse(url1));
    final response2 = await http.get(Uri.parse(url2));
    final data1 = json.decode(response1.body);
    final data2 = json.decode(response2.body);
    List<LatLng> polylineCoords = [];
    if (data1['routes'] != null && data1['routes'].isNotEmpty) {
      final points = data1['routes'][0]['overview_polyline']['points'];
      final List<List<num>> decoded = poly.decodePolyline(points);
      polylineCoords.addAll(decoded.map((e) => LatLng(e[0].toDouble(), e[1].toDouble())));
    }
    if (data2['routes'] != null && data2['routes'].isNotEmpty) {
      final points = data2['routes'][0]['overview_polyline']['points'];
      final List<List<num>> decoded = poly.decodePolyline(points);
      if (decoded.isNotEmpty) decoded.removeAt(0);
      polylineCoords.addAll(decoded.map((e) => LatLng(e[0].toDouble(), e[1].toDouble())));
    }
      Set<Marker> markers = {};
      if (_userArrowMarker != null) {
        markers.add(Marker(
          markerId: const MarkerId('user'),
          position: userLatLng,
          icon: _userArrowMarker!,
          anchor: const Offset(0.5, 0.5),
          flat: true,
        ));
      }
      if (_riderMarker != null) {
        final String? profileImageUrl = (_currentRideRequest!["passenger"] as Map<String, dynamic>?)?['profile_image_url'];
        if (profileImageUrl != null && profileImageUrl.isNotEmpty) {
          try {
            final response = await http.get(Uri.parse(profileImageUrl));
            if (response.statusCode == 200) {
              final BitmapDescriptor profileMarker = await _createCircularProfileMarker(response.bodyBytes);
              markers.add(Marker(
                markerId: const MarkerId('rider'),
                position: riderLatLng,
                icon: profileMarker,
                infoWindow: InfoWindow(
                  title: 'Pickup Location',
                  snippet: pickupAddress,
                ),
              ));
            } else {
              markers.add(Marker(
                markerId: const MarkerId('rider'),
                position: riderLatLng,
                icon: _riderMarker!,
                infoWindow: InfoWindow(
                  title: 'Pickup Location',
                  snippet: pickupAddress,
                ),
              ));
            }
          } catch (e) {
            markers.add(Marker(
              markerId: const MarkerId('rider'),
              position: riderLatLng,
              icon: _riderMarker!,
              infoWindow: InfoWindow(
                title: 'Pickup Location',
                snippet: pickupAddress,
              ),
            ));
          }
        } else {
          markers.add(Marker(
            markerId: const MarkerId('rider'),
            position: riderLatLng,
            icon: _riderMarker!,
            infoWindow: InfoWindow(
              title: 'Pickup Location',
              snippet: pickupAddress,
            ),
          ));
        }
      }
      if (_destinationMarker != null) {
        markers.add(Marker(
          markerId: const MarkerId('destination'),
          position: destinationLatLng,
          icon: _destinationMarker!,
          infoWindow: InfoWindow(
            title: 'Destination',
            snippet: destinationAddress,
          ),
        ));
      }
    setState(() {
      _polylinePoints = polylineCoords;
      _polylines = {
        Polyline(
          polylineId: PolylineId('route'),
          color: RydyColors.cardBg,
          width: 6,
          points: _polylinePoints,
        ),
      };
        _rideRequestMarkers = markers;
    });
      if (_mapController != null && polylineCoords.isNotEmpty) {
        _zoomToFitRoute(polylineCoords);
      }
    } catch (e) {
      print('Error drawing polyline: $e');
    }
  }
  void _zoomToFitRoute(List<LatLng> routePoints) {
    if (routePoints.isEmpty) return;
    double minLat = routePoints.first.latitude;
    double maxLat = routePoints.first.latitude;
    double minLng = routePoints.first.longitude;
    double maxLng = routePoints.first.longitude;
    for (final point in routePoints) {
      minLat = min(minLat, point.latitude);
      maxLat = max(maxLat, point.latitude);
      minLng = min(minLng, point.longitude);
      maxLng = max(maxLng, point.longitude);
    }
    const double padding = 0.01; 
    minLat -= padding;
    maxLat += padding;
    minLng -= padding;
    maxLng += padding;
    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 50.0), 
    );
  }
  	Future<BitmapDescriptor> _createCircularProfileMarker(Uint8List imageBytes) async {
	const double size = 12;
	final codec = await instantiateImageCodec(imageBytes);
	final frame = await codec.getNextFrame();
    final image = frame.image;
    final PictureRecorder recorder = PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    final Paint backgroundPaint = Paint()..color = Colors.green[700]!;
    final Offset center = Offset(size/2, size/2-16);
    canvas.drawCircle(center, 22, backgroundPaint);
    final double stickTop = center.dy + 22;
    final double stickBottom = size/2+24-7 + 10;
    final Paint stickPaint = Paint()
      ..color = Colors.green[700]!
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size/2, stickTop),
      Offset(size/2, stickBottom),
      stickPaint,
    );
    final Path clipPath = Path();
    clipPath.addOval(Rect.fromCircle(center: center, radius: 18));
    canvas.clipPath(clipPath);
    final Rect imageRect = Rect.fromCircle(center: center, radius: 18);
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      imageRect,
      Paint(),
    );
    final img = await recorder.endRecording().toImage(size.toInt(), size.toInt());
    final data = await img.toByteData(format: ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
  }
  void _goToCurrentLocation() async {
    if (_currentPosition != null && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: _currentPosition!, zoom: 16, tilt: 0),
        ),
      );
    } else {
      await _getCurrentLocation();
      if (_currentPosition != null && _mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: _currentPosition!, zoom: 16, tilt: 0),
          ),
        );
      }
    }
  }
  void _showProofOfTripStatus() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ProofOfTripStatusSheet(),
    );
  }
  void _callPoliceAssistance() async {
    String countryCode = '+216';
    final policeNumber = getPoliceNumberForCountry(countryCode);
    final uri = Uri(scheme: 'tel', path: policeNumber);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).translate('could_not_launch_phone'))),
      );
    }
  }
  void _startRecordingTrip() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        _audioFilePath = '${directory.path}/trip_recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await _audioRecorder.start(
          RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 128000,
            sampleRate: 44100,
          ),
          path: _audioFilePath!,
        );
        setState(() {
          _isRecording = true;
          _showRecordingModal = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Recording started')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Microphone permission required')),
        );
      }
    } catch (e) {
      print('Error starting recording: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to start recording')),
      );
    }
  }
  void _stopRecordingTrip() async {
    try {
      await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _showRecordingModal = false;
      });
      if (_audioFilePath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Recording saved')),
        );
      }
    } catch (e) {
      print('Error stopping recording: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to stop recording')),
      );
    }
  }
  void _shareCurrentLocation() async {
    try {
      if (_currentPosition != null) {
        final locationUrl = 'https://www.google.com/maps?q=${_currentPosition!.latitude},${_currentPosition!.longitude}';
        await Share.share('My current location: $locationUrl');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Location not available')),
        );
      }
    } catch (e) {
      print('Error sharing location: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to share location')),
      );
    }
  }
  void _startDailyResetTimer() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final timeUntilMidnight = tomorrow.difference(now);
    print('Daily reset timer set for: ${tomorrow.toString()}');
    print('Time until reset: ${timeUntilMidnight.inHours}h ${timeUntilMidnight.inMinutes % 60}m');
    _dailyResetTimer = Timer(timeUntilMidnight, () {
      _resetDailyTimer();
      _startDailyResetTimer();
    });
  }
  void _resetDailyTimer() {
    print('Daily reset triggered at: ${DateTime.now().toString()}');
    setState(() {
      _onlineDuration = Duration.zero;
    });
    if (_isOnline) {
      _onlineTimer?.cancel();
      setState(() {
        _isOnline = false;
      });
    }
    _saveDailyReset();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Daily timer reset! New day started.'),
        duration: Duration(seconds: 3),
      ),
    );
  }
  Future<void> _saveDailyReset() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null || !_isDriver) return;
      final today = DateTime.now().toIso8601String().split('T')[0];
      await Supabase.instance.client
          .from('driver_earnings')
          .upsert({
            'driver_uid': user.id,
            'date': today,
            'total_earnings': 0.0,
            'trip_earnings': 0.0,
            'tip': 0.0,
            'trip_count': 0,
            'time_online': '00:00:00',
            'week_earnings': 0.0,
            'month_earnings': 0.0,
          });
      print('Daily reset saved to database');
      await _fetchTodayEarnings();
    } catch (e) {
      print('Error saving daily reset: $e');
    }
  }
  void _toggleOnline() async {
    if (!_isOnline) {
      setState(() {
        _isOnline = true;
      });
      try {
        final user = Supabase.instance.client.auth.currentUser;
        if (user != null) {
          try {
            if (_currentPosition == null) {
              final pos = await Geolocator.getCurrentPosition();
              _currentPosition = LatLng(pos.latitude, pos.longitude);
            }
          } catch (_) {}
          final updateData = <String, dynamic>{
            'is_available': true,
            'is_online': true,
            'ride_type': 'flytt',
          };
          if (_currentPosition != null) {
            updateData['lat'] = _currentPosition!.latitude;
            updateData['lng'] = _currentPosition!.longitude;
          }
          await Supabase.instance.client
              .from('driver')
              .update(updateData)
              .eq('uid', user.id);
        }
      } catch (e) {
        print('Error updating driver availability (online): $e');
      }
      print('Going online - loading existing time');
      await _loadExistingOnlineTime();
      _lastOnlineStartTime = DateTime.now();
      print('Recorded online start time: $_lastOnlineStartTime');
      if (_isDriver) {
        _subscribeToDriverRequests();
        _onlineTimer?.cancel(); 
        _onlineTimer = Timer.periodic(Duration(seconds: 1), (timer) {
          if (mounted && _isOnline && _isDriver) { 
            setState(() {
              _onlineDuration += Duration(seconds: 1);
            });
            unawaited(_syncDriverAvailabilityToDatabase());
            if (_onlineDuration.inSeconds % 30 == 0) {
              _saveOnlineTimeToDatabase();
            }
          } else if (!_isOnline || !_isDriver) {
            timer.cancel(); 
          } else {
            timer.cancel(); 
          }
        });
      }
      print('Timer started, current duration: $_onlineDuration');
      if (_isDriver) {
        print('Driver going online - checking for active rides');
        await _checkForActiveRides();
        await _syncDriverAvailabilityToDatabase();
        if (!_hasActiveRide) {
          print('Driver going online - fetching ride requests');
          await _fetchAvailableRideRequests();
          _startRideRequestsPolling();
        } else {
          print('Driver has active ride - not fetching new requests');
        }
      }
    } else {
      print('Going offline - stopping timer and saving');
      _onlineTimer?.cancel();
      _lastOnlineStartTime = null; 
      await _saveOnlineTimeToDatabase();
      try {
        final user = Supabase.instance.client.auth.currentUser;
        if (user != null) {
          await Supabase.instance.client
              .from('driver')
              .update({'is_available': false, 'is_online': false})
              .eq('uid', user.id);
        }
      } catch (e) {
        print('Error updating driver availability (offline): $e');
      }
      try {
        _driverRequestsChannel?.unsubscribe();
        _driverRequestsChannel = null;
      } catch (_) {}
      _stopRideRequestsPolling();
    setState(() {
        _availableRideRequests = [];
      });
      setState(() {
        _isOnline = false;
    });
    }
  }
  Future<void> _syncDriverAvailabilityToDatabase() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      final bool shouldBeAvailable = !_hasActiveRide && _isOnline && _isDriver;
      final updateData = <String, dynamic>{
        'is_available': shouldBeAvailable,
        'is_online': _isOnline,
        'ride_type': 'flytt',
      };
      if (_currentPosition != null) {
        updateData['lat'] = _currentPosition!.latitude;
        updateData['lng'] = _currentPosition!.longitude;
      }
      await Supabase.instance.client
          .from('driver')
          .update(updateData)
          .eq('uid', user.id);
      print('Synced driver availability to ${shouldBeAvailable ? 'available' : 'unavailable'}');
    } catch (e) {
      print('Error syncing driver availability: $e');
    }
  }
  void _subscribeToDriverRequests() {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null || !_isDriver) return;
    try {
      _driverRequestsChannel?.unsubscribe();
    } catch (_) {}
    final channelName = 'driver_requests_${user.id}';
    final channel = Supabase.instance.client.channel(channelName);
    channel.onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'driver_requests',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'driver_uid',
        value: user.id,
      ),
      callback: (payload) async {
        try {
          final newRecord = payload.newRecord;
          if (newRecord == null) return;
          if (!_isOnline || _hasActiveRide) return;
          final rideId = newRecord['ride_id'];
          if (rideId == null) return;
          final ride = await Supabase.instance.client
              .from('rides')
              .select('''
                id,
                price,
                duration_minutes,
                distance_km,
                from_address,
                to_address,
                ride_type,
                currency,
                status,
                driver_uid,
                passenger:passenger_uid(
                  name,
                  surname,
                  rating,
                  number_of_rides,
                  profile_image_url
                )
              ''')
              .eq('id', rideId)
              .single();
          if (ride != null && ride['status'] == 'requested' && ride['driver_uid'] == null) {
            _showRideRequest(ride);
            await _notifyNewRideRequest([ride]);
          }
        } catch (e) {
          print('Realtime driver request handling error: $e');
        }
      },
    );
    channel.subscribe();
    _driverRequestsChannel = channel;
    _startRideRequestsPolling();
  }
  void _startRideRequestsPolling() {
    _rideRequestRefreshTimer?.cancel();
    _rideRequestRefreshTimer = Timer.periodic(const Duration(seconds: 8), (timer) {
      if (_isOnline && _isDriver && !_hasActiveRide) {
        _fetchAvailableRideRequests();
      } else {
        timer.cancel();
      }
    });
  }
  void _stopRideRequestsPolling() {
    _rideRequestRefreshTimer?.cancel();
    _rideRequestRefreshTimer = null;
  }
  Future<void> _calculateElapsedTimeAndContinue() async {
    try {
      print('=== RESUME DEBUG ===');
      print('_lastPauseTime: $_lastPauseTime');
      print('_lastOnlineStartTime: $_lastOnlineStartTime');
      print('_isOnline: $_isOnline');
      print('_isDriver: $_isDriver');
      print('Current _onlineDuration: $_onlineDuration');
      if (_lastPauseTime != null) {
        final now = DateTime.now();
        final elapsedTime = now.difference(_lastPauseTime!);
        print('App was paused for: $elapsedTime');
        print('Current online duration before adding: $_onlineDuration');
        final newDuration = _onlineDuration + elapsedTime;
        setState(() {
          _onlineDuration = newDuration;
        });
        print('Updated online duration: $_onlineDuration');
        print('New duration calculated: $newDuration');
        _lastPauseTime = null;
      } 
      else if (_lastOnlineStartTime != null) {
        final now = DateTime.now();
        final totalElapsedTime = now.difference(_lastOnlineStartTime!);
        print('Calculating total elapsed time from online start: $totalElapsedTime');
        await _loadExistingOnlineTime();
        final newDuration = _onlineDuration + totalElapsedTime;
        setState(() {
          _onlineDuration = newDuration;
        });
        print('Updated online duration with total elapsed: $_onlineDuration');
      }
      else {
        print('No timing data available, loading from database');
        await _loadExistingOnlineTime();
      }
      if (_isDriver) {
        _onlineTimer?.cancel(); 
        _onlineTimer = Timer.periodic(Duration(seconds: 1), (timer) {
          if (mounted && _isOnline && _isDriver) { 
            setState(() {
              _onlineDuration += Duration(seconds: 1);
            });
            if (_onlineDuration.inSeconds % 30 == 0) {
              _saveOnlineTimeToDatabase();
            }
          } else if (!_isOnline || !_isDriver) {
            timer.cancel(); 
          } else {
            timer.cancel(); 
          }
        });
      }
      print('Timer restarted after resume');
      print('=== END RESUME DEBUG ===');
    } catch (e) {
      print('Error calculating elapsed time: $e');
      print('Stack trace: ${StackTrace.current}');
      await _loadExistingOnlineTime();
    }
  }
  Future<void> _loadExistingOnlineTime() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null || !_isDriver) {
        print('No user or not a driver in _loadExistingOnlineTime');
        return;
      }
      final today = DateTime.now().toIso8601String().split('T')[0];
      print('Loading existing online time for date: $today');
      final earnings = await Supabase.instance.client
          .from('driver_earnings')
          .select('id, time_online')
          .eq('driver_uid', user.id)
          .eq('date', today)
          .single();
      print('Found earnings record: $earnings');
      if (earnings != null && earnings['id'] != null) {
        _todayEarningsId = earnings['id'];
        print('Stored today\'s earnings ID: $_todayEarningsId');
      }
      if (_lastPauseTime != null) {
        print('Resuming from pause, keeping current duration: $_onlineDuration');
        return;
      }
      if (earnings != null && earnings['time_online'] != null) {
        final timeOnline = earnings['time_online'];
        print('Raw time_online from DB: $timeOnline (type: ${timeOnline.runtimeType})');
        if (timeOnline is String) {
          final parts = timeOnline.split(":");
          if (parts.length == 3) {
            final hours = int.tryParse(parts[0]) ?? 0;
            final minutes = int.tryParse(parts[1]) ?? 0;
            final seconds = int.tryParse(parts[2]) ?? 0;
            final loadedDuration = Duration(hours: hours, minutes: minutes, seconds: seconds);
            setState(() {
              _onlineDuration = loadedDuration;
            });
            print('Loaded existing online time: $_onlineDuration (${loadedDuration.inSeconds} seconds)');
          } else {
            print('Invalid time format: $timeOnline');
            setState(() {
              _onlineDuration = Duration.zero;
            });
          }
        } else if (timeOnline is Duration) {
          setState(() {
            _onlineDuration = timeOnline;
          });
          print('Loaded existing online time: $_onlineDuration');
        } else {
          print('Unknown time_online type: ${timeOnline.runtimeType}');
          setState(() {
            _onlineDuration = Duration.zero;
          });
        }
      } else {
        print('No time_online found in earnings record');
        setState(() {
          _onlineDuration = Duration.zero;
        });
      }
    } catch (e) {
      print('Error loading existing online time: $e');
      setState(() {
        _onlineDuration = Duration.zero;
      });
    }
  }
  Future<void> _saveOnlineTimeToDatabase() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null || !_isDriver) {
        print('No user or not a driver');
        return;
      }
      final today = DateTime.now().toIso8601String().split('T')[0];
      final hours = _onlineDuration.inHours.toString().padLeft(2, '0');
      final minutes = (_onlineDuration.inMinutes % 60).toString().padLeft(2, '0');
      final seconds = (_onlineDuration.inSeconds % 60).toString().padLeft(2, '0');
      final timeOnlineStr = '$hours:$minutes:$seconds';
      print('Attempting to save online time: $timeOnlineStr for user: ${user.id}');
      print('Today\'s earnings ID: $_todayEarningsId');
      Map<String, dynamic> updateData = {
        'time_online': timeOnlineStr,
        'total_earnings': _todayEarnings?['total_earnings'] ?? 0.0,
        'trip_earnings': _todayEarnings?['trip_earnings'] ?? 0.0,
        'tip': _todayEarnings?['tip'] ?? 0.0,
        'trip_count': _todayEarnings?['trip_count'] ?? 0,
        'week_earnings': _todayEarnings?['week_earnings'] ?? 0.0,
        'month_earnings': _todayEarnings?['month_earnings'] ?? 0.0,
      };
      dynamic response;
      if (_todayEarningsId != null) {
        print('Updating existing record with ID: $_todayEarningsId');
        response = await Supabase.instance.client
            .from('driver_earnings')
            .update(updateData)
            .eq('id', _todayEarningsId!)
            .select();
      } else {
        print('Creating new record for today');
        updateData['driver_uid'] = user.id;
        updateData['date'] = today;
        response = await Supabase.instance.client
            .from('driver_earnings')
            .insert(updateData)
            .select();
        if (response != null && response.isNotEmpty) {
          _todayEarningsId = response[0]['id'];
          print('Created new record with ID: $_todayEarningsId');
        }
      }
      print('Save response: $response');
      print('Successfully saved online time to database');
    } catch (e) {
      print('Error saving online time to database: $e');
      print('Error details: ${e.toString()}');
    }
  }
  void _handleEarningsSwipe(DragEndDetails details) {
    if (details.primaryVelocity! < 0) {
      if (!_showingLastTrip) {
        _fetchLastTrip();
        setState(() {
          _showingLastTrip = true;
        });
      }
    } else if (details.primaryVelocity! > 0) {
      setState(() {
        _showingLastTrip = false;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: RydyColors.darkBg,
      drawer: HomeDrawer(
        userData: _userData,
        onProfileTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PersonalInfoScreen())),
        onWalletTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PaymentScreen())),
        onEarningsTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EarningsScreen())),
        onTripsTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PassengerHistoryScreen())),
        onAccountTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PassengerProfileScreen())),
        onSupportTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => SupportScreen())),
        onAboutTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AboutScreen())),
        onSubscriptionTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DriverSubscriptionScreen())),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: _currentPosition != null
                ? GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _currentPosition!,
                      zoom: 17, 
                    ),
                    myLocationEnabled: false,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: true,
                    mapToolbarEnabled: false,
                    onMapCreated: (controller) {
						_mapController = controller;
						_mapController!.setMapStyle(_darkMapStyle);
						if (_currentPosition != null) {
							_mapController!.animateCamera(
								CameraUpdate.newCameraPosition(
									CameraPosition(target: _currentPosition!, zoom: 17, tilt: 0),
								),
							);
						}
					},
					onCameraMove: (position) {
						_currentZoom = position.zoom;
						if (_currentPosition != null) {
							_updateUserLocationMarker(_currentPosition!, _headingDegrees);
						}
					},
                    polylines: _polylines,
                    markers: _composeMapMarkers(),
                    circles: {
  if (_showSurgePlaces) ..._surgeCircles,
},
                    polygons: _showSurgePlaces ? {..._surgePolygons, ..._surgeRectangles} : {},
                    buildingsEnabled: false, 
                    compassEnabled: false,
                    trafficEnabled: false,
                    indoorViewEnabled: false,
                    minMaxZoomPreference: const MinMaxZoomPreference(10, 20),
                    liteModeEnabled: false, 
                    mapType: MapType.normal, 
                  )
                    : Container(
                        color: RydyColors.darkBg,
                      ),
          ),
          if (_isDriver)
          Positioned(
            right: 20,
              bottom: 200,
            child: FloatingActionButton(
                backgroundColor: _showSurgePlaces ? Colors.orange : RydyColors.cardBg,
                child: Icon(
                  Icons.local_fire_department,
                  color: _showSurgePlaces ? Colors.white : RydyColors.textColor,
                ),
              onPressed: () {
                  setState(() {
                    _showSurgePlaces = !_showSurgePlaces;
                  });
              },
                tooltip: _showSurgePlaces 
                  ? AppLocalizations.of(context).translate('hide_surge_places')
                  : AppLocalizations.of(context).translate('show_surge_places'),
                          ),
                        ),
          if (kDebugMode && _isDriver)
          Positioned(
            right: 20,
            bottom: 120,
            child: FloatingActionButton(
              backgroundColor: Colors.deepPurple,
              child: Icon(Icons.bug_report, color: Colors.white),
              onPressed: () {
                final mockRideRequest = {
                  'id': 'test-ride-${DateTime.now().millisecondsSinceEpoch}',
                  'from_address': 'Test Pickup Location',
                  'to_address': 'Test Destination',
                  'price': 15.50,
                  'duration_minutes': 12,
                  'distance_km': 5.2,
                  'ride_type': 'Standard',
                  'currency': 'TND',
                  'passenger': {
                    'name': 'Test',
                    'surname': 'Passenger',
                    'rating': 4.8,
                    'number_of_rides': 45,
                    'profile_image_url': null,
                  },
                  'status': 'requested',
                  'created_at': DateTime.now().toIso8601String(),
                };
                setState(() {
                  _currentRideRequest = mockRideRequest;
                });
                _showRideRequest(mockRideRequest);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Test ride request received! Safety/Location buttons should be hidden, texting button should appear.'),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                print('🧪 Simulated ride request: ${mockRideRequest['id']}');
              },
              tooltip: 'Test Ride Request',
            ),
          ),
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: RydyColors.cardBg,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.10),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: Icon(Icons.menu, color: RydyColors.textColor, size: 28),
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      HomeEarningsBadge(
                        isLoadingEarnings: _isLoadingEarnings,
                        isLoadingLastTrip: _isLoadingLastTrip,
                        showingLastTrip: _showingLastTrip,
                        lastTrip: _lastTrip,
                        isDriver: _isDriver,
                        todayEarnings: _todayEarnings,
                        userData: _userData,
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: Colors.transparent,
                            builder: (context) => SoldeDetailsSheet(
                              earnings: _isDriver && _todayEarnings != null
                                  ? (_todayEarnings!['total_earnings'] as num).toDouble()
                                  : 0.0,
                              rides: _isDriver && _todayEarnings != null
                                  ? (_todayEarnings!['trip_count'] as num).toInt()
                                  : 0,
                            ),
                          );
                        },
                        onSwipe: _handleEarningsSwipe,
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => PersonalInfoScreen()),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: RydyColors.cardBg, width: 4),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: RydyColors.cardBg,
                      backgroundImage: _userData != null && _userData!['profile_image_url'] != null && (_userData!['profile_image_url'] as String).isNotEmpty
                          ? NetworkImage(_userData!['profile_image_url'])
                          : null,
                      child: (_userData == null || _userData!['profile_image_url'] == null || (_userData!['profile_image_url'] as String).isEmpty)
                          ? Icon(Icons.person, color: RydyColors.subText, size: 28)
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isDriver && !_hasActiveRide)
            Positioned(
              left: 20,
              bottom: 100,
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: RydyColors.cardBg,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(Icons.shield, color: RydyColors.textColor, size: 28),
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          builder: (context) => HomeSafetyToolkit(
                            isRecording: _isRecording,
                            isDriver: _isDriver,
                            onPoliceAssistance: () {
                              Navigator.pop(context);
                              _callPoliceAssistance();
                            },
                            onProofOfTripStatus: () {
                              Navigator.pop(context);
                              _showProofOfTripStatus();
                            },
                            onRecordStart: () {
                              Navigator.pop(context);
                              _startRecordingTrip();
                            },
                            onRecordStop: () {
                              Navigator.pop(context);
                              _stopRecordingTrip();
                            },
                            onShareRide: () {
                              Navigator.pop(context);
                              _shareCurrentLocation();
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: RydyColors.cardBg,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(Icons.my_location, color: RydyColors.textColor, size: 28),
                      onPressed: _goToCurrentLocation,
                    ),
                  ),
                ],
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              decoration: BoxDecoration(
                color: RydyColors.darkBg,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                _hasActiveRide 
                                  ? AppLocalizations.of(context).translate('active_ride')
                                  : (_isOnline 
                                      ? AppLocalizations.of(context).translate('you_are_online')
                                      : AppLocalizations.of(context).translate('you_are_offline')
                                    ),
                              style: TextStyle(
                                color: RydyColors.textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 19,
                                ),
                                textAlign: _textAlign,
                              ),
                            ),
                          ],
                        ),
                        if (_isOnline && !_hasActiveRide) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const SizedBox(width: 14),
                              Icon(Icons.timer, color: RydyColors.textColor.withOpacity(0.7), size: 16),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${AppLocalizations.of(context).translate('online')}: ${_onlineDuration.inHours.toString().padLeft(2, '0')}:${(_onlineDuration.inMinutes % 60).toString().padLeft(2, '0')}:${(_onlineDuration.inSeconds % 60).toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  color: RydyColors.textColor.withOpacity(0.7),
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                  ),
                                  textAlign: _textAlign,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: _hasActiveRide ? null : _toggleOnline,
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: _hasActiveRide ? Colors.grey : RydyColors.cardBg,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.10),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _hasActiveRide 
                          ? AppLocalizations.of(context).translate('busy')
                          : (_isOnline 
                              ? AppLocalizations.of(context).translate('off')
                              : AppLocalizations.of(context).translate('go')
                            ),
                        style: TextStyle(
                          color: _hasActiveRide ? Colors.white70 : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_currentRideRequest != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SlideTransition(
                position: _slideAnimation,
                child: RideRequestCard(
                  fare: _currentRideRequest!["price"] ?? 16.05,
                  time: _currentRideRequest!["duration_minutes"] ?? 12,
                  distance: _currentRideRequest!["distance_km"] ?? 7.3,
                  pickup: _currentRideRequest!["from_address"] ?? '1901 Thornridge Cir. Shiloh',
                  destination: _currentRideRequest!["to_address"] ?? '4140 Parker Rd. Allentown, New Mexico',
                  onAccept: _navigateToRider,
                  onReject: _rejectRideRequest,
                  carType: _currentRideRequest!["ride_type"] ?? 'Standard',
                  rating: (_currentRideRequest!["passenger"] as Map<String, dynamic>?)?['rating'] ?? 4.9,
                  ratingCount: (_currentRideRequest!["passenger"] as Map<String, dynamic>?)?['number_of_rides'] ?? 210,
                  passengerName: '${(_currentRideRequest!["passenger"] as Map<String, dynamic>?)?['name'] ?? 'Jane'} ${(_currentRideRequest!["passenger"] as Map<String, dynamic>?)?['surname'] ?? 'Cooper'}',
                  profileImageUrl: (_currentRideRequest!["passenger"] as Map<String, dynamic>?)?['profile_image_url'],
                  currency: _currentRideRequest!["currency"] ?? 'TND',
                ),
              ),
          ),
          if (_showRequestsModal && _isDriver)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.5),
                child: Center(
                  child: _isLoadingRequests
                      ? const CircularProgressIndicator()
                      : _availableRideRequests.isEmpty
                          ? Container(
                              padding: const EdgeInsets.all(32),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const Text('No ride requests available', style: TextStyle(fontSize: 18)),
                            )
                          : SizedBox(
                              width: 350,
                              child: ListView.builder(
                                shrinkWrap: true,
                                itemCount: _availableRideRequests.length,
                                itemBuilder: (context, idx) {
                                  final req = _availableRideRequests[idx];
                                  final passenger = req['passenger'] as Map<String, dynamic>?;
                                  final passengerName = passenger != null 
                                      ? '${passenger['name'] ?? AppLocalizations.of(context).translate('unknown')} ${passenger['surname'] ?? ''}'
                                      : AppLocalizations.of(context).translate('unknown_passenger');
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                                    child: RideRequestCard(
                                      fare: (req['price'] as num?)?.toDouble() ?? 0.0,
                                      time: req['duration_minutes'] ?? 0,
                                      distance: (req['distance_km'] as num?)?.toDouble() ?? 0.0,
                                      pickup: req['from_address'] ?? 'Unknown',
                                      destination: req['to_address'] ?? 'Unknown',
                                      carType: req['ride_type'] ?? 'Standard',
                                      rating: (passenger?['rating'] as num?)?.toDouble() ?? 5.0,
                                      ratingCount: (passenger?['number_of_rides'] as num?)?.toInt() ?? 0,
                                      passengerName: passengerName,
                                      profileImageUrl: passenger?['profile_image_url'],
                                      onAccept: () => _acceptRideRequest(req['ride']?['id'] ?? req['id']),
                                      onReject: () => _rejectRideRequestFromModal(req['ride']?['id'] ?? req['id']),
                                      currency: req['currency'] ?? 'TND',
                                    ),
                                  );
                                },
                              ),
                            ),
                ),
              ),
            ),
        ],
      ),
    );
  }
  Future<void> _fetchAvailableRideRequests() async {
    if (!_isOnline) {
      print('❌ Driver is offline, not fetching ride requests');
      setState(() {
        _availableRideRequests = [];
        _isLoadingRequests = false;
      });
      return;
    }
    if (_hasActiveRide) {
      print('🚫 Driver has an active ride, not fetching new requests');
      setState(() {
        _availableRideRequests = [];
        _isLoadingRequests = false;
      });
      return;
    }
    print('🔍 Fetching driver requests...');
    print('✅ Driver is online: $_isOnline');
    print('✅ Driver check: $_isDriver');
    setState(() {
      _isLoadingRequests = true;
    });
    try {
      print('📡 Querying Supabase driver_requests table...');
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        print('❌ No authenticated user found');
        return;
      }
      print('🔍 Fetching pending driver requests for this driver');
      final requests = await Supabase.instance.client
          .from('driver_requests')
          .select('''
            id,
            ride_id,
            driver_uid,
            status,
            requested_at,
            distance_km,
            eta_minutes
          ''')
          .eq('driver_uid', user.id)
          .eq('status', 'pending')
          .order('requested_at', ascending: false); 
      print('📊 Raw driver requests from database: ${requests.length}');
      List<Map<String, dynamic>> filtered = [];
      for (final request in requests) {
        try {
          final rideId = request['ride_id'];
          final ride = await Supabase.instance.client
              .from('rides')
              .select('''
                id,
                price,
                duration_minutes,
                distance_km,
                from_address,
                to_address,
                ride_type,
                currency,
                created_at,
                driver_uid,
                status,
                passenger_uid,
                passenger:passenger_uid(
                  name,
                  surname,
                  rating,
                  number_of_rides,
                  profile_image_url
                )
              ''')
              .eq('id', rideId)
              .single();
          if (ride != null && 
              ride['status'] == 'requested' && 
              ride['driver_uid'] == null &&
              ride['passenger_uid'] != user.id) { 
            if (_petEnabled || (ride['ride_type'] ?? '') != 'pet') {
              filtered.add({
                ...request,
                'ride': ride,
              });
            }
          }
        } catch (e) {
          print('❌ Error fetching ride data for request ${request['id']}: $e');
        }
      }
      setState(() {
        _availableRideRequests = filtered;
        _isLoadingRequests = false;
      });
      print('✅ Final filtered driver requests: ${filtered.length}');
      if (filtered.isNotEmpty) {
        print('📝 First request: ${filtered.first}');
        if (_currentRideRequest == null) {
          print('🎯 Showing first ride request as card');
          _showRideRequest(filtered.first['ride']);
        }
      }
      await _notifyNewRideRequest(filtered.map((req) => req['ride'] as Map<String, dynamic>).toList());
    } catch (e) {
      print('❌ Error fetching driver requests: $e');
      print('🔍 Error details: ${e.toString()}');
      setState(() {
        _availableRideRequests = [];
        _isLoadingRequests = false;
      });
    }
  }
  Future<void> _acceptRideRequest(dynamic rideId) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      final existingRide = await Supabase.instance.client
          .from('rides')
          .select('id, status, driver_uid, passenger_uid')
          .eq('id', rideId)
          .maybeSingle();
      if (existingRide != null && existingRide['passenger_uid'] == user.id) {
        print('❌ Driver cannot accept their own ride: ${user.id}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('You cannot accept your own ride request')),
        );
        return;
      }
      if (existingRide != null && existingRide['driver_uid'] != null) {
        print('❌ Ride already has a driver: ${existingRide['driver_uid']}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ride already taken by another driver')),
        );
        return;
      }
      print('🔄 Updating driver request for ride $rideId with driver_uid: ${user.id}');
      await Supabase.instance.client
          .from('driver_requests')
          .update({
            'status': 'accepted',
            'responded_at': DateTime.now().toIso8601String(),
          })
          .eq('ride_id', rideId)
          .eq('driver_uid', user.id)
          .eq('status', 'pending');
      print('✅ Driver request accepted for ride: $rideId');
      final updatedRide = await Supabase.instance.client
          .from('rides')
          .update({
            'driver_uid': user.id,
            'status': 'accepted',
          })
          .eq('id', rideId)
          .eq('status', 'requested')
          .filter('driver_uid', 'is', 'null')
          .select('id, status, driver_uid')
          .maybeSingle();
      if (updatedRide == null) {
        print('❌ Ride update failed or not allowed (RLS/race). Ride: $rideId');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ride already taken or not available.')),
        );
        return;
      }
      print('✅ Updated rides table to accepted for ride: ${updatedRide['id']} by driver: ${updatedRide['driver_uid']}');
      setState(() {
        _hasActiveRide = true;
        _activeRideId = rideId.toString();
        _showRequestsModal = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ride accepted!')),
      );
    await _fetchAvailableRideRequests();
    await _fetchTodayEarnings();
      print('Successfully accepted ride: $rideId');
    } catch (e) {
      print('Error accepting ride: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error accepting ride: $e')),
      );
    }
  }
  Future<void> _rejectRideRequestFromModal(dynamic rideId) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      await Supabase.instance.client
          .from('driver_requests')
          .update({
            'status': 'rejected',
            'responded_at': DateTime.now().toIso8601String(),
          })
          .eq('ride_id', rideId)
          .eq('driver_uid', user.id)
          .eq('status', 'pending');
      print('✅ Driver request rejected from modal: $rideId');
      setState(() {
        _showRequestsModal = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ride request rejected')),
      );
      await _fetchAvailableRideRequests();
    } catch (e) {
      print('❌ Error rejecting ride request from modal: $e');
      setState(() {
        _showRequestsModal = false;
      });
    }
  }
  Future<void> _loadRejectedRides() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rejectedRidesJson = prefs.getString(_rejectedRidesKey);
      if (rejectedRidesJson != null) {
        final List<dynamic> rejectedList = json.decode(rejectedRidesJson);
        _previousRideRequestIds = rejectedList.map((e) => e.toString()).toSet();
        print('📋 Loaded ${_previousRideRequestIds.length} rejected rides from storage');
      }
    } catch (e) {
      print('❌ Error loading rejected rides: $e');
    }
  }
  Future<void> _saveRejectedRides() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rejectedList = _previousRideRequestIds.toList();
      await prefs.setString(_rejectedRidesKey, json.encode(rejectedList));
      print('💾 Saved ${rejectedList.length} rejected rides to storage');
    } catch (e) {
      print('❌ Error saving rejected rides: $e');
    }
  }
  Future<void> _checkForActiveRides() async {
    if (!_isDriver) return;
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      final activeRides = await Supabase.instance.client
          .from('rides')
          .select('id, status')
          .eq('driver_uid', user.id)
          .inFilter('status', ['accepted', 'in_progress', 'picked_up'])
          .limit(1);
      if (activeRides.isNotEmpty) {
        final activeRide = activeRides.first;
        setState(() {
          _hasActiveRide = true;
          _activeRideId = activeRide['id'];
        });
        print('🚫 Found active ride: ${activeRide['id']} with status: ${activeRide['status']}');
      } else {
        setState(() {
          _hasActiveRide = false;
          _activeRideId = null;
        });
        print('✅ No active rides found');
      }
    } catch (e) {
      print('Error checking for active rides: $e');
    }
  }
  Future<void> _completeRide(String rideId) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      await Supabase.instance.client
          .from('rides')
          .update({
            'status': 'completed',
          })
          .eq('id', rideId);
      setState(() {
        _hasActiveRide = false;
        _activeRideId = null;
      });
      print('✅ Ride completed: $rideId');
      if (_isOnline) {
        await _fetchAvailableRideRequests();
      }
    } catch (e) {
      print('Error completing ride: $e');
    }
  }
  Future<void> _fetchLastTrip() async {
    if (!_isDriver) return;
    setState(() {
      _isLoadingLastTrip = true;
    });
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      final lastTrip = await Supabase.instance.client
          .from('ride_history')
          .select('''
            id,
            created_at,
            price,
            ride_type,
            from_address,
            to_address,
            passenger:passenger_uid(name, surname, profile_image_url)
          ''')
          .eq('driver_uid', user.id)
          .order('created_at', ascending: false)
          .limit(1)
          .single();
      setState(() {
        _lastTrip = lastTrip;
        _isLoadingLastTrip = false;
      });
    } catch (e) {
      print('Error fetching last trip: $e');
      setState(() {
        _lastTrip = null;
        _isLoadingLastTrip = false;
      });
    }
  }
  Future<void> _createDriverRequestForRide(String rideId) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      final rideResponse = await Supabase.instance.client
          .from('rides')
          .select('''
            id,
            from_address,
            to_address,
            ride_type,
            passenger_uid,
            passenger:passenger_uid(
              name,
              surname,
              rating,
              number_of_rides,
              profile_image_url
            )
          ''')
          .eq('id', rideId)
          .single();
      if (rideResponse == null) return;
      final closestDrivers = await _findClosestDrivers(
        rideResponse['from_address'] ?? 'Tunis, Tunisia',
        rideResponse['ride_type'] ?? 'Standard',
        5, 
      );
      if (closestDrivers.isEmpty) {
        print('No available drivers found for ride: $rideId');
        return;
      }
      List<Map<String, dynamic>> driverRequests = [];
      for (int i = 0; i < closestDrivers.length; i++) {
        final driver = closestDrivers[i];
        final driverRequest = {
          'ride_id': rideId,
          'driver_uid': driver['driver_uid'],
          'status': 'pending',
          'distance_km': driver['distance_km'],
          'eta_minutes': driver['eta_minutes'],
          'requested_at': DateTime.now().toIso8601String(),
        };
        driverRequests.add(driverRequest);
      }
      final insertResponse = await Supabase.instance.client
          .from('driver_requests')
          .insert(driverRequests)
          .select();
      print('Created ${driverRequests.length} driver requests for ride: $rideId');
      _startDriverRequestMonitoring(rideId);
    } catch (e) {
      print('Error creating driver requests: $e');
    }
  }
  Future<List<Map<String, dynamic>>> _findClosestDrivers(String pickupAddress, String rideType, int limit) async {
    try {
      final apiKey = 'AIzaSyDaIk1468iXr5IaRhHvYe32tnWgLqyyTg4';
      final geocodeUrl = 'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(pickupAddress)}&key=$apiKey';
      final response = await http.get(Uri.parse(geocodeUrl));
      final data = json.decode(response.body);
      if (data['results'] == null || data['results'].isEmpty) {
        return [];
      }
      final location = data['results'][0]['geometry']['location'];
      final lat = location['lat'];
      final lng = location['lng'];
      final driversResponse = await Supabase.instance.client
          .rpc('get_closest_drivers', params: {
            'p_lat': lat,
            'p_lng': lng,
            'p_ride_type': rideType,
            'p_limit': limit,
          });
      return List<Map<String, dynamic>>.from(driversResponse);
    } catch (e) {
      print('Error finding closest drivers: $e');
      return [];
    }
  }
  void _startDriverRequestMonitoring(String rideId) {
    _driverRequestTimer?.cancel();
    _driverRequestTimer = Timer.periodic(Duration(seconds: 5), (timer) async {
      await _checkDriverRequestResponses(rideId);
    });
  }
  Future<void> _checkDriverRequestResponses(String rideId) async {
    try {
      final requestsResponse = await Supabase.instance.client
          .from('driver_requests')
          .select('''
            id,
            ride_id,
            driver_uid,
            status,
            requested_at,
            responded_at,
            response_time_ms,
            distance_km,
            eta_minutes
          ''')
          .eq('ride_id', rideId)
          .order('requested_at', ascending: true);
      final requests = List<Map<String, dynamic>>.from(requestsResponse);
      final acceptedRequest = requests.firstWhere(
        (req) => req['status'] == 'accepted',
        orElse: () => <String, dynamic>{},
      );
      if (acceptedRequest != null) {
        _driverRequestTimer?.cancel();
        await _processDriverAcceptance(acceptedRequest);
        return;
      }
      final now = DateTime.now();
      final expiredRequests = requests.where((req) {
        final requestedAt = DateTime.parse(req['requested_at']);
        final timeDiff = now.difference(requestedAt).inSeconds;
        return req['status'] == 'pending' && timeDiff > 30;
      }).toList();
      for (final expiredRequest in expiredRequests) {
        await Supabase.instance.client
            .from('driver_requests')
            .update({
              'status': 'expired',
              'responded_at': now.toIso8601String(),
            })
            .eq('id', expiredRequest['id']);
      }
      final allRejectedOrExpired = requests.every((req) => 
        req['status'] == 'rejected' || req['status'] == 'expired'
      );
      if (allRejectedOrExpired) {
        _driverRequestTimer?.cancel();
        await _sendToNextBatchOfDrivers(rideId);
      }
    } catch (e) {
      print('Error checking driver request responses: $e');
    }
  }
  Future<void> _processDriverAcceptance(Map<String, dynamic> acceptedRequest) async {
    try {
      final driverUid = acceptedRequest['driver_uid'];
      final rideId = acceptedRequest['ride_id'];
      final driverRequestId = acceptedRequest['id'];
      final ride = await Supabase.instance.client
          .from('rides')
          .select('''
            id,
            status,
            driver_uid,
            from_address,
            to_address,
            ride_type,
            price,
            duration_minutes,
            distance_km,
            currency,
            passenger:passenger_uid(
              name,
              surname,
              rating,
              number_of_rides,
              profile_image_url
            )
          ''')
          .eq('id', rideId)
          .single();
      print('🔄 Processing driver acceptance for ride: $rideId by driver: $driverUid');
      await Supabase.instance.client
          .from('rides')
          .update({
            'driver_uid': driverUid,
            'status': 'accepted',
          })
          .eq('id', rideId);
      print('✅ Updated rides table - ride $rideId assigned to driver $driverUid');
      final requestedAt = DateTime.parse(acceptedRequest['requested_at']);
      final respondedAt = DateTime.now();
      final responseTimeMs = respondedAt.difference(requestedAt).inMilliseconds;
      await Supabase.instance.client
          .from('driver_requests')
          .update({
            'status': 'accepted',
            'responded_at': respondedAt.toIso8601String(),
            'response_time_ms': responseTimeMs,
          })
          .eq('id', driverRequestId);
      print('✅ Updated driver_requests table - request $driverRequestId marked as accepted');
      await Supabase.instance.client
          .from('driver_requests')
          .update({
            'status': 'expired',
            'responded_at': respondedAt.toIso8601String(),
          })
          .eq('ride_id', rideId)
          .neq('driver_uid', driverUid)
          .eq('status', 'pending');
      print('✅ Expired all other pending requests for ride $rideId');
      final updatedRide = await Supabase.instance.client
          .from('rides')
          .select('id, status, driver_uid')
          .eq('id', rideId)
          .single();
      final updatedDriverRequest = await Supabase.instance.client
          .from('driver_requests')
          .select('id, status, driver_uid')
          .eq('id', driverRequestId)
          .single();
      print('🔍 Verification - Ride status: ${updatedRide['status']}, driver_uid: ${updatedRide['driver_uid']}');
      print('🔍 Verification - Driver request status: ${updatedDriverRequest['status']}, driver_uid: ${updatedDriverRequest['driver_uid']}');
      if (updatedRide['driver_uid'] != driverUid || updatedRide['status'] != 'accepted') {
        print('❌ Ride table update verification failed!');
        throw Exception('Ride table update failed');
      }
      if (updatedDriverRequest['status'] != 'accepted' || updatedDriverRequest['driver_uid'] != driverUid) {
        print('❌ Driver request table update verification failed!');
        throw Exception('Driver request table update failed');
      }
      print('✅ Driver $driverUid successfully accepted ride $rideId');
      _showRideRequest(ride);
    } catch (e) {
      print('❌ Error processing driver acceptance: $e');
    }
  }
  Future<void> _sendToNextBatchOfDrivers(String rideId) async {
    try {
      final rideResponse = await Supabase.instance.client
          .from('rides')
          .select('''
            id,
            from_address,
            to_address,
            ride_type,
            passenger_uid
          ''')
          .eq('id', rideId)
          .single();
      if (rideResponse == null) return;
      final contactedDriversResponse = await Supabase.instance.client
          .from('driver_requests')
          .select('driver_uid')
          .eq('ride_id', rideId);
      final contactedDriverUids = contactedDriversResponse
          .map((req) => req['driver_uid'] as String)
          .toList();
      final nextDrivers = await _findNextClosestDrivers(
        rideResponse['from_address'] ?? 'Tunis, Tunisia',
        rideResponse['ride_type'] ?? 'Standard',
        contactedDriverUids,
        5, 
      );
      if (nextDrivers.isEmpty) {
        print('No more available drivers for ride: $rideId');
        return;
      }
      List<Map<String, dynamic>> newDriverRequests = [];
      for (final driver in nextDrivers) {
        final driverRequest = {
          'ride_id': rideId,
          'driver_uid': driver['driver_uid'],
          'status': 'pending',
          'distance_km': driver['distance_km'],
          'eta_minutes': driver['eta_minutes'],
          'requested_at': DateTime.now().toIso8601String(),
        };
        newDriverRequests.add(driverRequest);
      }
      await Supabase.instance.client
          .from('driver_requests')
          .insert(newDriverRequests);
      print('Sent ride $rideId to next batch of ${newDriverRequests.length} drivers');
      _startDriverRequestMonitoring(rideId);
    } catch (e) {
      print('Error sending to next batch of drivers: $e');
    }
  }
  Future<List<Map<String, dynamic>>> _findNextClosestDrivers(String pickupAddress, String rideType, List<String> excludeDriverUids, int limit) async {
    try {
      final apiKey = 'AIzaSyDaIk1468iXr5IaRhHvYe32tnWgLqyyTg4';
      final geocodeUrl = 'https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(pickupAddress)}&key=$apiKey';
      final response = await http.get(Uri.parse(geocodeUrl));
      final data = json.decode(response.body);
      if (data['results'] == null || data['results'].isEmpty) {
        return [];
      }
      final location = data['results'][0]['geometry']['location'];
      final lat = location['lat'];
      final lng = location['lng'];
      final driversResponse = await Supabase.instance.client
          .from('driver')
          .select('uid, lat, lng, rating')
          .eq('is_available', true)
          .eq('ride_type', rideType)
          .not('uid', 'in', excludeDriverUids)
          .not('lat', 'is', null)
          .not('lng', 'is', null)
          .limit(limit + excludeDriverUids.length); 
      final drivers = List<Map<String, dynamic>>.from(driversResponse);
      final driversWithDistance = drivers.map((driver) {
        final distance = _calculateDistance(lat, lng, driver['lat'], driver['lng']);
        final eta = (distance * 60 / 40).ceil(); 
        return {
          'driver_uid': driver['uid'],
          'distance_km': distance,
          'eta_minutes': eta,
          'driver_rating': driver['rating'],
        };
      }).toList();
      driversWithDistance.sort((a, b) => a['distance_km'].compareTo(b['distance_km']));
      return driversWithDistance.take(limit).toList();
    } catch (e) {
      print('Error finding next closest drivers: $e');
      return [];
    }
  }
  double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371; 
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLng = _degreesToRadians(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) * cos(_degreesToRadians(lat2)) *
        sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }
  double _degreesToRadians(double degrees) {
    return degrees * (pi / 180);
  }
  	Future<void> _loadUserLocationIcon() async {
	try {
		final configSmall = const ImageConfiguration(size: Size(16, 16));
		final configNormal = const ImageConfiguration(size: Size(24, 24));
		final configLarge = const ImageConfiguration(size: Size(28, 28));
		final iconSmall = await BitmapDescriptor.fromAssetImage(configSmall, 'assets/icon/navigation.png');
		final iconNormal = await BitmapDescriptor.fromAssetImage(configNormal, 'assets/icon/navigation.png');
		final iconLarge = await BitmapDescriptor.fromAssetImage(configLarge, 'assets/icon/navigation.png');
		if (mounted) {
			setState(() {
				_userLocationIconSmall = iconSmall;
				_userLocationIcon = iconNormal;
				_userLocationIconLarge = iconLarge;
			});
		}
	} catch (_) {
	}
  }
  void _startLocationStream() {
	final settings = const LocationSettings(
		accuracy: LocationAccuracy.best,
		distanceFilter: 0,
	);
	_positionSubscription?.cancel();
	_positionSubscription = Geolocator.getPositionStream(locationSettings: settings).listen((pos) {
		final LatLng newPos = LatLng(pos.latitude, pos.longitude);
		double newHeading = pos.heading;
		if (newHeading.isNaN || newHeading < 0) {
			if (_lastLocationForBearing != null) {
				newHeading = _computeBearing(_lastLocationForBearing!, newPos);
			} else {
				newHeading = _headingDegrees;
			}
		}
		setState(() {
			_currentPosition = newPos;
			_headingDegrees = newHeading;
			_updateUserLocationMarker(newPos, newHeading);
			_lastLocationForBearing = newPos;
		});
		if (_isOnline && _isDriver) {
			unawaited(_syncDriverAvailabilityToDatabase());
		}
	});
  }
  double _computeBearing(LatLng from, LatLng to) {
	final double lat1 = _degreesToRadians(from.latitude);
	final double lat2 = _degreesToRadians(to.latitude);
	final double dLon = _degreesToRadians(to.longitude - from.longitude);
	final double y = sin(dLon) * cos(lat2);
	final double x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);
	final double brng = atan2(y, x);
	final double deg = (brng * 180 / pi + 360) % 360;
	return deg;
  }
  void _updateUserLocationMarker(LatLng position, double heading) {
	BitmapDescriptor? selectedIcon;
	if (_currentZoom < 12) {
		selectedIcon = _userLocationIconSmall ?? _userLocationIcon ?? _userArrowMarker ?? BitmapDescriptor.defaultMarker;
	} else if (_currentZoom > 18) {
		selectedIcon = _userLocationIconLarge ?? _userLocationIcon ?? _userArrowMarker ?? BitmapDescriptor.defaultMarker;
	} else {
		selectedIcon = _userLocationIcon ?? _userArrowMarker ?? BitmapDescriptor.defaultMarker;
	}
	double metersPerPixel;
	if (_currentPosition != null) {
		final double latRad = _currentPosition!.latitude * pi / 180.0;
		metersPerPixel = 156543.03392 * cos(latRad) / pow(2.0, _currentZoom);
	} else {
		metersPerPixel = 156543.03392 / pow(2.0, _currentZoom);
	}
	const double desiredPixelsRadius = 12.0;
	double circleRadius = metersPerPixel * desiredPixelsRadius;
	_userLocationMarker = Marker(
		markerId: const MarkerId('me'),
		position: position,
		icon: selectedIcon,
		rotation: heading,
		anchor: const Offset(0.5, _userMarkerAnchorY),
		flat: true,
		zIndex: 1000,
	);
	_userLocationCircle = Circle(
		circleId: const CircleId('me-circle'),
		center: position,
		radius: circleRadius,
		strokeColor: Colors.white,
		strokeWidth: 2,
		zIndex: 999,
	);
  }
  Set<Marker> _composeMapMarkers() {
	final set = <Marker>{};
	if (_userLocationMarker != null) set.add(_userLocationMarker!);
	if (_currentRideRequest != null) set.addAll(_rideRequestMarkers);
	return set;
  }
}
class _SuggestionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color textColor;
  final VoidCallback? onTap;
  const _SuggestionCard({required this.icon, required this.label, required this.bg, required this.textColor, this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 36),
            const SizedBox(height: 10),
            Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;
  const _NavBarItem({required this.icon, required this.label, required this.selected, required this.onTap, required this.color});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
          onTap: onTap,
                  child: Column(
        mainAxisSize: MainAxisSize.min,
                    children: [
          Icon(icon, color: selected ? Colors.white : Colors.white54, size: 28),
          const SizedBox(height: 2),
                      Text(
            label,
                        style: TextStyle(
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              color: selected ? Colors.white : Colors.white54,
                            fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
} 
class _SoldeDetailsSheet extends StatelessWidget {
  final double earnings;
  final int rides;
  const _SoldeDetailsSheet({required this.earnings, required this.rides});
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
class _SafetyToolkitSheet extends StatelessWidget {
  final bool isRecording;
  final VoidCallback onRecordStart;
  final VoidCallback onRecordStop;
  final VoidCallback onShareRide;
  final VoidCallback onProofOfTripStatus;
  final VoidCallback onPoliceAssistance;
  const _SafetyToolkitSheet({
    required this.isRecording,
    required this.onRecordStart,
    required this.onRecordStop,
    required this.onShareRide,
    required this.onProofOfTripStatus,
    required this.onPoliceAssistance,
  });
  @override
  Widget build(BuildContext context) {
    final Color cardBg = RydyColors.cardBg;
    final Color darkBg = RydyColors.darkBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    final Color accent = Color(0xFF6C5CE7); 
    final Color accent2 = Color(0xFF00CEC9); 
    final Color danger = Color(0xFFFF6B6B); 
    final Color safe = Color(0xFF00B894); 
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 32, offset: const Offset(0, -8)),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 48,
            height: 5,
            decoration: BoxDecoration(
              color: darkBg.withOpacity(0.18),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.13),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.shield, color: accent, size: 32),
              ),
              const SizedBox(width: 14),
              Text(
                'Safety Toolkit',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Column(
              children: [
                _ModernSafetyCard(
                  icon: Icons.videocam,
                  iconBg: accent2,
                  title: 'Record My Ride',
                  subtitle: 'Record your trips with your phone',
                  action: _ModernActionButton(
                    label: isRecording ? 'Cancel' : 'Start',
                    color: isRecording ? danger : accent2,
                    onTap: isRecording ? onRecordStop : onRecordStart,
                  ),
                ),
                const SizedBox(height: 14),
                _ModernSafetyCard(
                  icon: Icons.wifi,
                  iconBg: accent,
                  title: 'Follow My Ride',
                  subtitle: 'Share location and trip status with family and friends',
                  action: _ModernActionButton(
                    label: 'Share',
                    color: accent,
                    onTap: onShareRide,
                  ),
                ),
                const SizedBox(height: 14),
                _ModernSafetyCard(
                  icon: Icons.verified_user,
                  iconBg: safe,
                  title: 'Proof of Trip Status',
                  subtitle: 'Show law enforcement your current trip status',
                  action: _ModernActionButton(
                    label: 'Show',
                    color: safe,
                    onTap: onProofOfTripStatus,
                  ),
                ),
                const SizedBox(height: 14),
                _ModernSafetyCard(
                  icon: Icons.report,
                  iconBg: danger,
                  title: 'Report a crash',
                  subtitle: 'Quickly report an accident or unsafe event',
                  action: _ModernActionButton(
                    label: 'Report',
                    color: danger,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Crash reporting coming soon!')),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                _ModernSafetyCard(
                  icon: Icons.local_police,
                  iconBg: danger.withOpacity(0.85),
                  title: 'Police Assistance',
                  subtitle: 'Call local police for emergency help',
                  action: _ModernActionButton(
                    label: 'Call',
                    color: danger.withOpacity(0.85),
                    onTap: onPoliceAssistance,
                  ),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class _ModernSafetyCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final Widget action;
  const _ModernSafetyCard({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.action,
  });
  @override
  Widget build(BuildContext context) {
    final Color cardBg = RydyColors.cardBg;
    final Color textColor = RydyColors.textColor;
    final Color subText = RydyColors.subText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      decoration: BoxDecoration(
        color: cardBg.withOpacity(0.98),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 17)),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(color: subText, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          action,
        ],
      ),
    );
  }
}
class _ModernActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;
  const _ModernActionButton({required this.label, required this.color, this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.18),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
} 
class _ProofOfTripStatusSheet extends StatelessWidget {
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
          _tripInfoRow(AppLocalizations.of(context).translate('destination'), '36.8065, 10.1815', textColor, subText),
          _tripInfoRow(AppLocalizations.of(context).translate('time'), '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} ${now.day}/${now.month}/${now.year}', textColor, subText),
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
              child: Text(AppLocalizations.of(context).translate('close'), style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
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
class _SurgePlaceDetailsSheet extends StatelessWidget {
  final Map<String, dynamic> surgePlace;
  const _SurgePlaceDetailsSheet({required this.surgePlace});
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
                      '$demandLevel ${AppLocalizations.of(context).translate('demand')}',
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
          _surgeInfoRow(AppLocalizations.of(context).translate('estimated_earnings'), '\$${estimatedEarnings.toStringAsFixed(2)}', Icons.attach_money, textColor, subText),
          _surgeInfoRow(AppLocalizations.of(context).translate('active_drivers'), '$activeDrivers ${AppLocalizations.of(context).translate('drivers')}', Icons.directions_car, textColor, subText),
          _surgeInfoRow(AppLocalizations.of(context).translate('wait_time'), waitTime, Icons.access_time, textColor, subText),
          _surgeInfoRow(AppLocalizations.of(context).translate('distance'), '${_calculateDistance(surgePlace['location']).toStringAsFixed(1)} ${AppLocalizations.of(context).translate('km')}', Icons.location_on, textColor, subText),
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
                  child: Text(
                    AppLocalizations.of(context).translate('navigate_there'),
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
                  child: Text(AppLocalizations.of(context).translate('close'), style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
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
    if (surgeMultiplier >= 1.4) return Colors.red;
    if (surgeMultiplier >= 1.3) return Colors.orange;
    if (surgeMultiplier >= 1.2) return Colors.yellow;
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