import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui; 

import 'package:dio/dio.dart'; // For Directions API
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/dependency_locator.dart';
import '../model/route_details_model.dart' as route_details;
import '../model/active_trip_model.dart' as active_trip;
import '../model/trips_retrieved_model.dart';

class TripLiveTrackingMapController extends GetxController {
  TripLiveTrackingMapController({required this.trip});

  final Datum trip;
  final NetworkService _networkService = getIt<NetworkService>();

  final Completer<GoogleMapController> controllerCompleter = Completer();

  final String _googleMapsApiKey = "AIzaSyDudO3HyvNvrPtuUvbCa4qme_CCIPbQlY8";

  Marker? boardingMarker;
  Marker? droppingMarker;
  Marker? busMarker;
  Set<Marker> stopMarkers = {};
  
  BitmapDescriptor? stopMarkerIcon;
  BitmapDescriptor? liveBusIcon;

  Set<Polyline> polylines = {};
  
  MapType currentMapType = MapType.normal;

  void toggleMapType() {
    currentMapType = currentMapType == MapType.normal 
        ? MapType.hybrid 
        : MapType.normal;
    update();
    LoggerService.log('Map type switched to: $currentMapType');
  }

  LatLng? boardingPoint;
  LatLng? droppingPoint;
  
  List<LatLng> routePoints = [];

  Timer? pollingTimer;
  bool isPolling = false;
  bool isMapReady = false;
  bool hasInitialDataLoaded = false;
  bool hasTriedInitialFit = false;

  LatLng? previousBusPosition;

  static const Duration pollInterval = Duration(seconds: 5);

  bool get isActiveTrip {
    final status = trip.status?.toLowerCase().trim();
    return status == 'active' || status == 'ongoing';
  }

  CameraPosition get initialCameraPosition {
    if (boardingPoint != null && droppingPoint != null) {
      final centerLat = (boardingPoint!.latitude + droppingPoint!.latitude) / 2;
      final centerLng = (boardingPoint!.longitude + droppingPoint!.longitude) / 2;
      
      final distance = _calculateDistance(boardingPoint!, droppingPoint!);
      final zoom = _calculateZoomLevel(distance);
      
      LoggerService.log(' Initial camera: center ($centerLat, $centerLng)');
      LoggerService.log('   Distance: ${distance.toStringAsFixed(2)} km, Zoom: $zoom');
      
      return CameraPosition(
        target: LatLng(centerLat, centerLng),
        zoom: zoom,
      );
    } else if (boardingPoint != null) {
      LoggerService.log(' Initial camera: boarding point');
      return CameraPosition(
        target: boardingPoint!,
        zoom: 13.0,
      );
    } else {
      LoggerService.log(' Initial camera: default (Pune)');
      return const CameraPosition(
        target:  LatLng(18.5204, 73.8567),
        zoom: 12.0,
      );
    }
  }

  double _calculateDistance(LatLng point1, LatLng point2) {
    const earthRadius = 6371.0; // km
    final dLat = (point2.latitude - point1.latitude) * (math.pi / 180);
    final dLon = (point2.longitude - point1.longitude) * (math.pi / 180);
    
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(point1.latitude * (math.pi / 180)) *
            math.cos(point2.latitude * (math.pi / 180)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _calculateZoomLevel(double distanceKm) {
    if (distanceKm > 200) return 8.0;
    if (distanceKm > 100) return 9.0;
    if (distanceKm > 50) return 10.0;
    if (distanceKm > 20) return 11.0;
    if (distanceKm > 10) return 12.0;
    if (distanceKm > 5) return 13.0;
    return 14.0;
  }

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  @override
  void onClose() {
    _stopPolling();
    super.onClose();
  }

  Future<void> _initialize() async {
    try {
      try {
        await GetStorage.init();
      } catch (_) {}

      LoggerService.log(' TripLiveTracking: STARTING INITIALIZATION');

      await _createCustomMarkerBitmap();
      await _createLiveBusMarkerBitmap();

      await fetchRouteDetails();

      hasInitialDataLoaded = true;
      update(); 

      if (isActiveTrip) {
        await Future.delayed(const Duration(seconds: 2));
        startPolling();
      }
      
      LoggerService.log(' TripLiveTracking: INITIALIZATION COMPLETE');
      LoggerService.log('   - Boarding: ${boardingPoint != null}');
      LoggerService.log('   - Dropping: ${droppingPoint != null}');
      LoggerService.log('   - Polylines: ${polylines.length}');
      LoggerService.log('   - Route points: ${routePoints.length}');
    } catch (e, stack) {
      LoggerService.log(' TripLiveTracking: Init error → $e\n$stack');
      hasInitialDataLoaded = true;
      update();
    }
  }

  Future<void> _createCustomMarkerBitmap() async {
    try {
      final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(pictureRecorder);
      final Paint paint = Paint()..color = const Color(0xFFFFC107); // Amber/Yellow
      const double size = 100.0;
      
      canvas.drawCircle(const Offset(size / 2, size / 2), size / 2, paint);
      
      final Paint borderPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0;
      canvas.drawCircle(const Offset(size / 2, size / 2), (size / 2) - 2, borderPaint);

     TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);
      textPainter.text = TextSpan(
        text: String.fromCharCode(Icons.directions_bus.codePoint),
        style: TextStyle(
          fontSize: size * 0.6,
          fontFamily: Icons.directions_bus.fontFamily,
          color: Colors.black, 
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset((size - textPainter.width) / 2, (size - textPainter.height) / 2),
      );

      final ui.Image image = await pictureRecorder.endRecording().toImage(size.toInt(), size.toInt());
      final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
      
      if (data != null) {
        stopMarkerIcon = BitmapDescriptor.fromBytes(data.buffer.asUint8List());
        LoggerService.log('Custom Stop Marker Icon generated successfully');
      }
    } catch (e) {
      LoggerService.log('Error creating custom marker: $e');
    }
  }

  Future<void> fetchRouteDetails() async {
    try {
      final storage = GetStorage();
      final clientId = storage.read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
      final routeId = trip.routeId ?? trip.route?.id ?? '';

      LoggerService.log(' Fetching route: clientId=$clientId, routeId=$routeId');

      if (clientId.isEmpty || routeId.isEmpty) {
        LoggerService.log(' Missing clientId or routeId');
        return;
      }

      final response = await _networkService.getRequest(
        '${EndPoint.getNextStopUrl}/$clientId/route/$routeId',
      );

      if (response == null || response is! Map<String, dynamic>) {
        LoggerService.log(' Invalid API response');
        return;
      }

      LoggerService.log(' API Response received: ${response.toString().substring(0, math.min(500, response.toString().length))}...');

      final model = route_details.RouteDetailsModel.fromJson(response);
      final route = model.route;
      
      if (route == null) {
        LoggerService.log(' Route is null in response');
        return;
      }

      final details = route.routeDetails ?? [];
      LoggerService.log(' API returned ${details.length} route detail points');

      List<LatLng> rawStops = [];
      for (final detail in details) {
        if (detail.coordinates != null) {
          final lat = detail.coordinates!.lat;
          final lng = detail.coordinates!.lng;
          if (lat != null && lng != null && lat != 0 && lng != 0) {
            rawStops.add(LatLng(lat, lng));
          }
        }
      }

      if (rawStops.isEmpty) {
        LoggerService.log(' No valid route points found');
        return;
      }

      boardingPoint = rawStops.first;
      droppingPoint = rawStops.last;
      
      LoggerService.log(' Boarding: $boardingPoint');
      LoggerService.log(' Dropping: $droppingPoint');
      
      final distance = _calculateDistance(boardingPoint!, droppingPoint!);
      LoggerService.log('📏 Straight-line distance: ${distance.toStringAsFixed(2)} km');

      // -------------------------------------------
      // FETCH REAL ROAD GEOMETRY
      // -------------------------------------------
      if (rawStops.length >= 2) {
        LoggerService.log('🛣️ Fetching Directions from Google API...');
        final roadPoints = await _fetchPolylineFromDirections(rawStops);
        
        if (roadPoints.isNotEmpty) {
          routePoints = roadPoints;
          LoggerService.log(' Directions API success: ${routePoints.length} road points');
        } else {
          LoggerService.log(' Directions API failed or empty, using straight lines');
          routePoints = rawStops;
        }
      } else {
        routePoints = rawStops;
      }

      _createPolylines();

      _createMarkers(route);
      
      LoggerService.log(' Route details processing complete');
      LoggerService.log('   - Ready for map display!');
    } catch (e, stack) {
      LoggerService.log(' fetchRouteDetails error → $e\n$stack');
    }
  }

  // --------------------------------------------------
  // GOOGLE DIRECTIONS API HELPERS
  // --------------------------------------------------
  Future<List<LatLng>> _fetchPolylineFromDirections(List<LatLng> points) async {
    if (points.length < 2) return [];
    try {
      final origin = points.first;
      final destination = points.last;
      
      String waypointsStr = '';
      if (points.length > 2) {
        final intermediates = points.sublist(1, points.length - 1);
        waypointsStr = intermediates.map((e) => '${e.latitude},${e.longitude}').join('|');
      }

      final dio = Dio(); 
      const url = 'https://maps.googleapis.com/maps/api/directions/json';
      
      final response = await dio.get(
        url,
        queryParameters: {
          'origin': '${origin.latitude},${origin.longitude}',
          'destination': '${destination.latitude},${destination.longitude}',
          if (waypointsStr.isNotEmpty) 'waypoints': waypointsStr,
          'key': _googleMapsApiKey,
          'mode': 'driving',
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        if (data['status'] == 'OK') {
          final routes = data['routes'] as List<dynamic>;
          if (routes.isNotEmpty) {
            final overviewPolyline = routes[0]['overview_polyline']['points'];
            return _decodePolyline(overviewPolyline);
          }
        } else {
             LoggerService.log('TripLiveTracking: Directions API Error: ${data['status']} - ${data['error_message']}');
        }
      }
    } catch (e) {
      LoggerService.log('TripLiveTracking: Directions request failed → $e');
    }
    return [];
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;
      points.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return points;
  }

  void _createPolylines() {
    polylines.clear();

    if (routePoints.length < 2) {
      LoggerService.log(' Cannot create polyline: need at least 2 points');
      return;
    }

    try {
      final outline = Polyline(
        polylineId: const PolylineId('route_outline'),
        points: routePoints,
        color: const Color(0xFF0D47A1), 
        width: 6, 
        geodesic: true,
        visible: true,
        consumeTapEvents: false,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
        jointType: JointType.round,
      );

      final main = Polyline(
        polylineId: const PolylineId('route_main'),
        points: routePoints,
        color: const Color(0xFF00D4FF), 
        width: 4, 
        geodesic: true,
        visible: true,
        consumeTapEvents: false,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
        jointType: JointType.round,
      );

      polylines.add(outline);
      polylines.add(main);

      LoggerService.log(' POLYLINES CREATED!');
      LoggerService.log('   - Outline: 20px dark blue, ${routePoints.length} pts');
      LoggerService.log('   - Main: 16px bright cyan, ${routePoints.length} pts');
      LoggerService.log('   - First point: ${routePoints.first}');
      LoggerService.log('   - Last point: ${routePoints.last}');
    } catch (e, stack) {
      LoggerService.log(' Error creating polylines → $e\n$stack');
    }
  }

  void _createMarkers(route_details.Route route) {
    try {
      stopMarkers.clear();
      if (boardingPoint != null) {
        boardingMarker = Marker(
          markerId: const MarkerId('boarding'),
          position: boardingPoint!,
          infoWindow: InfoWindow(
            title: 'START: ${route.boardingPoint ?? "Boarding Point"}',
            snippet: 'Journey begins here',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          visible: true,
        );
        LoggerService.log(' Boarding marker created at $boardingPoint');
      }

      if (droppingPoint != null) {
        droppingMarker = Marker(
          markerId: const MarkerId('dropping'),
          position: droppingPoint!,
          infoWindow: InfoWindow(
            title: 'END: ${route.droppingPoint ?? "Dropping Point"}',
            snippet: 'Your destination',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          visible: true,
        );
        LoggerService.log(' Dropping marker created at $droppingPoint');
      }

      if (route.routeDetails != null && route.routeDetails!.isNotEmpty) {
        final details = route.routeDetails!;
        for (int i = 0; i < details.length; i++) {
          final detail = details[i];
          if (i == 0 || i == details.length - 1) continue;

          if (detail.coordinates?.lat != null && detail.coordinates?.lng != null) {
            final pos = LatLng(detail.coordinates!.lat!, detail.coordinates!.lng!);
            if (pos.latitude == 0 && pos.longitude == 0) continue;

            stopMarkers.add(
              Marker(
                markerId: MarkerId('stop_${detail.id ?? i}'),
                position: pos,
                infoWindow: InfoWindow(
                  title: detail.boardingPoint ?? 'Stop ${i + 1}',
                  snippet: 'Route Stop',
                ),
                icon: stopMarkerIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
                visible: true,
                anchor: const Offset(0.5, 0.5), 
              ),
            );
          }
        }
        LoggerService.log(' Added ${stopMarkers.length} intermediate stop markers');
      }

    } catch (e) {
      LoggerService.log(' Error creating markers → $e');
    }
  }

  List<LatLng> _createSmoothRoute(LatLng start, LatLng end) {
    final points = <LatLng>[];
    const segments = 100;
    
    for (int i = 0; i <= segments; i++) {
      final t = i / segments;
      final lat = start.latitude + (end.latitude - start.latitude) * t;
      final lng = start.longitude + (end.longitude - start.longitude) * t;
      points.add(LatLng(lat, lng));
    }
    
    return points;
  }

  List<LatLng> _smoothExistingRoute(List<LatLng> original) {
    if (original.length < 2) return original;
    
    final smoothed = <LatLng>[original.first];
    
    for (int i = 0; i < original.length - 1; i++) {
      final start = original[i];
      final end = original[i + 1];
      
      for (int j = 1; j < 8; j++) {
        final t = j / 8.0;
        final lat = start.latitude + (end.latitude - start.latitude) * t;
        final lng = start.longitude + (end.longitude - start.longitude) * t;
        smoothed.add(LatLng(lat, lng));
      }
      
      smoothed.add(end);
    }
    
    return smoothed;
  }



  Future<void> _createLiveBusMarkerBitmap() async {
    try {
      final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(pictureRecorder);
      const double size = 120.0; 
      
      final Paint shadowPaint = Paint()..color = Colors.orange.withValues(alpha:0.3);
      canvas.drawCircle(const Offset(size / 2, size / 2), size / 2, shadowPaint);

      final Paint bgPaint = Paint()..color = Colors.white;
      canvas.drawCircle(const Offset(size / 2, size / 2), (size / 2) - 8, bgPaint);
      
      final Paint borderPaint = Paint()
        ..color = Colors.deepOrange
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0;
      canvas.drawCircle(const Offset(size / 2, size / 2), (size / 2) - 10, borderPaint);

      TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);
      textPainter.text = TextSpan(
        text: String.fromCharCode(Icons.directions_bus_filled.codePoint),
        style: TextStyle(
          fontSize: size * 0.55,
          fontFamily: Icons.directions_bus_filled.fontFamily,
          color: Colors.deepOrange, 
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset((size - textPainter.width) / 2, (size - textPainter.height) / 2),
      );

      final ui.Image image = await pictureRecorder.endRecording().toImage(size.toInt(), size.toInt());
      final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
      
      if (data != null) {
        liveBusIcon = BitmapDescriptor.fromBytes(data.buffer.asUint8List());
        LoggerService.log('Custom Live Bus Icon generated successfully');
      }
    } catch (e) {
      LoggerService.log('Error creating live bus marker: $e');
    }
  }

  void startPolling() {
    if (pollingTimer != null) return;
    pollingTimer = Timer.periodic(pollInterval, (_) => fetchActiveTripLocation());
    fetchActiveTripLocation();
  }

  void _stopPolling() {
    pollingTimer?.cancel();
    pollingTimer = null;
  }

  Future<void> fetchActiveTripLocation() async {
    if (isPolling) return;
    isPolling = true;

    try {
      final storage = GetStorage();
      final clientId = storage.read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
      final tripId = trip.tripsId ?? '';

      LoggerService.log("🗺️ === FETCHING ACTIVE TRIP LOCATION ===");
      LoggerService.log("   Client ID: $clientId");
      LoggerService.log("   Trip ID: $tripId");

      if (clientId.isEmpty || tripId.isEmpty) {
        LoggerService.log("   ❌ Missing clientId or tripId. Cannot fetch location.");
        isPolling = false;
        return;
      }

      String apiPath = '${EndPoint.getActiveTripUrl}$clientId/trip/$tripId';
      LoggerService.log("   API Path: $apiPath");
      LoggerService.log("   Base URL: ${EndPoint.appBaseUrl}");

      final response = await _networkService.getRequest(apiPath);

      LoggerService.log("   Response received: ${response != null ? 'YES' : 'NO'}");
      if (response != null) {
        LoggerService.log("   Response type: ${response.runtimeType}");
        if (response is Map<String, dynamic>) {
          LoggerService.log("   Response keys: ${response.keys.toList()}");
        }
      }

      dynamic coords;
      if (response != null && response is Map<String, dynamic>) {
        try {
          final model = active_trip.ActiveTripModel.fromJson(response);
          if (model.data?.isNotEmpty == true) {
            coords = model.data!.first.coordinates;
            LoggerService.log("   ✅ Coordinates found: lat=${coords?.lat}, lng=${coords?.lng}");
          } else {
            LoggerService.log("   ⚠️ Model data is empty or null");
          }
        } catch (e) {
          LoggerService.log("   ❌ Error parsing model: $e");
        }
      } else {
        LoggerService.log("   ⚠️ Response is null or not a Map");
      }


      LatLng? targetPosition;
      String snippetText = 'Live tracking';
      double rotation = 0.0;

      if (coords?.lat != null && coords?.lng != null && coords!.lat != 0 && coords!.lng != 0) {
        targetPosition = LatLng(coords.lat!, coords.lng!);
        previousBusPosition = busMarker?.position;
        rotation = _calculateBearing(previousBusPosition, targetPosition);
        snippetText = 'Live tracking';
      } else {
        if (busMarker == null && boardingPoint != null) {
          targetPosition = boardingPoint;
          snippetText = 'Scheduled Start';
          rotation = 0.0;
        } 
    }


      if (targetPosition != null) {
        LoggerService.log("   📍 Setting bus marker at: $targetPosition");
        busMarker = Marker(
          markerId: const MarkerId('bus'),
          position: targetPosition,
          infoWindow: InfoWindow(
            title: '🚌 Bus Location',
            snippet: snippetText,
          ),
          icon: liveBusIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
          rotation: rotation,
          anchor: const Offset(0.5, 0.5), 
          zIndex: 10,
          visible: true,
        );

        update();

        if (isMapReady && hasTriedInitialFit && snippetText == 'Live tracking') {
          await _smoothCameraMove(targetPosition);
        }
      } else {
        LoggerService.log("   ⚠️ No target position available. Using fallback location.");
      }

    } catch (e, stackTrace) {
      LoggerService.log('❌ === ACTIVE TRIP LOCATION ERROR ===');
      LoggerService.log('   Error: $e');
      LoggerService.log('   Stack trace: $stackTrace');
    } finally {
      isPolling = false;
    }
  }

  double _calculateBearing(LatLng? from, LatLng to) {
    if (from == null) return 0;
    final lat1 = from.latitude * (math.pi / 180);
    final lat2 = to.latitude * (math.pi / 180);
    final dLng = (to.longitude - from.longitude) * (math.pi / 180);
    final y = math.sin(dLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) - math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
    final bearing = math.atan2(y, x) * (180 / math.pi);
    return (bearing + 360) % 360;
  }

  void onMapCreated(GoogleMapController mapController) async {
    if (!controllerCompleter.isCompleted) {
      controllerCompleter.complete(mapController);
      isMapReady = true;
      
      LoggerService.log(' Map created!');
      LoggerService.log('   - Polylines available: ${polylines.length}');
      LoggerService.log('   - Route points: ${routePoints.length}');
      LoggerService.log('   - Boarding: $boardingPoint');
      LoggerService.log('   - Dropping: $droppingPoint');

      if (boardingPoint != null && droppingPoint != null && routePoints.length >= 2) {
        LoggerService.log(' Starting aggressive bounds fitting...');
        
        _fitBoundsAggressively();
        
        Future.delayed(const Duration(milliseconds: 50), () => _fitBoundsAggressively());
        Future.delayed(const Duration(milliseconds: 150), () => _fitBoundsAggressively());
        Future.delayed(const Duration(milliseconds: 300), () => _fitBoundsAggressively());
        Future.delayed(const Duration(milliseconds: 500), () => _fitBoundsAggressively());
        Future.delayed(const Duration(milliseconds: 800), () => _fitBoundsAggressively());
        Future.delayed(const Duration(milliseconds: 1200), () {
          _fitBoundsAggressively();
          hasTriedInitialFit = true;
        });
      } else {
        LoggerService.log(' Cannot fit bounds - missing data');
        hasTriedInitialFit = true;
      }
    }
  }

  Future<void> _fitBoundsAggressively() async {
    try {
      if (!controllerCompleter.isCompleted || routePoints.isEmpty) return;

      final mapController = await controllerCompleter.future;

      final points = List<LatLng>.from(routePoints);

      double minLat = points.first.latitude;
      double maxLat = points.first.latitude;
      double minLng = points.first.longitude;
      double maxLng = points.first.longitude;

      for (final point in points) {
        if (point.latitude < minLat) minLat = point.latitude;
        if (point.latitude > maxLat) maxLat = point.latitude;
        if (point.longitude < minLng) minLng = point.longitude;
        if (point.longitude > maxLng) maxLng = point.longitude;
      }

      LoggerService.log(' Route bounds calculated:');
      LoggerService.log('   Lat: $minLat to $maxLat');
      LoggerService.log('   Lng: $minLng to $maxLng');


      final latRange = maxLat - minLat;
      final lngRange = maxLng - minLng;
      final latPadding = latRange * 0.20;
      final lngPadding = lngRange * 0.20;


      const minPadding = 0.005;
      final finalLatPadding = latPadding < minPadding ? minPadding : latPadding;
      final finalLngPadding = lngPadding < minPadding ? minPadding : lngPadding;

      final bounds = LatLngBounds(
        southwest: LatLng(minLat - finalLatPadding, minLng - finalLngPadding),
        northeast: LatLng(maxLat + finalLatPadding, maxLng + finalLngPadding),
      );

      LoggerService.log(' Fitting to bounds:');
      LoggerService.log('   SW: ${bounds.southwest}');
      LoggerService.log('   NE: ${bounds.northeast}');

      await mapController.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 100),
      );

      LoggerService.log(' Bounds fit completed');
    } catch (e, stack) {
      LoggerService.log(' Aggressive bounds fit failed → $e');
    }
  }

  Future<void> _smoothCameraMove(LatLng target) async {
    try {
      if (!controllerCompleter.isCompleted) return;
      final mapController = await controllerCompleter.future;
      
      await mapController.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: target,
            zoom: 14.5,
          ),
        ),
      );
    } catch (e) {
      LoggerService.log(' Camera move error → $e');
    }
  }

  Future<void> fitBoundsToRoute() async {
    try {
      LoggerService.log(' Manual recenter requested');
      await _fitBoundsAggressively();
      LoggerService.log(' Manual recenter completed');
    } catch (e) {
      LoggerService.log(' fitBoundsToRoute error → $e');
    }
  }
}