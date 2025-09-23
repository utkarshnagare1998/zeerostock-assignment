import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/background_service_helper.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/dependency_locator.dart';
import 'package:office_book_app/utils/logger_service.dart';
import 'package:office_book_app/utils/networks/network_service.dart';

import 'networks/end_point.dart';

class BackgroundLocationManger {
  final GetStorage storage = GetStorage();

  final NetworkService _service = getIt<NetworkService>();

  // Stores failed locations
  final List<Map<String, dynamic>> _pendingLocations = [];

  // Prevent concurrent API calls
  bool _isSending = false;

  // Stream subscription
  StreamSubscription<Position>? _locationSubscription;

  void startListening() {
    final BackgroundServiceHelper locationHelper = BackgroundServiceHelper();

    _locationSubscription = locationHelper.locationStream.listen((position) async {
      if (position == null) return;

      // Add to pending locations
      _pendingLocations.add({
        "coordinates": {"lat": position.latitude, "lng": position.longitude}
      });

      // Try sending immediately
      await _sendLocations();
    });

    // Optional: Periodic 5-minute retry for failed locations
    Timer.periodic(const Duration(minutes: 5), (timer) async {
      if (_pendingLocations.isNotEmpty) {
        await _sendLocations();
      }
    });
  }

  Future<void> _sendLocations() async {
    if (_isSending || _pendingLocations.isEmpty) return;

    _isSending = true;

    // Copy and clear the array only on success
    final List<Map<String, dynamic>> locationsToSend = List.from(_pendingLocations);

    try {
      String clientId = storage.read(LocalStorageKeyStrings.clientId.toString()) ?? "";
      Map<String, dynamic> data = {
        "locations": locationsToSend,
      };
      final tripId= GetStorage().read(LocalStorageKeyStrings.tripsId);
      // bool success = await tripRepo.updateActiveTripLocation(data: data, clientId: clientId, tripId:GetStorage().read(LocalStorageKeyStrings.tripsId));
       bool success = await  _service.postRequest("${EndPoint.updateActiveTripLocationUrl}$clientId/trip/$tripId", body: data);
      if (success) {
        LoggerService.log("✅ Locations sent successfully: $locationsToSend");
        _pendingLocations.clear();
      } else {
        LoggerService.log("❌ Failed to send locations, will retry later.");
      }
    } catch (e) {
      LoggerService.log("❌ Error sending locations: $e");
    } finally {
      _isSending = false;
    }
  }

  void stopListening() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
  }
}
