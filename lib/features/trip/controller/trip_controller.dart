import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/trip/model/recent_trip_model.dart';
import 'package:office_book_app/features/trip/repo/trip_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/get_next_stop_model.dart';
import '../model/get_statistics_model.dart';
import '../model/trip_participent_response_model.dart';

class TripController extends GetxController {
  List<Map<String, dynamic>> passengers = [];

  @override
  void onInit() {
    super.onInit();
    getAllRecentTrip();
    getNextStopTrip();
    getStaticsticsCountTrip();
  }

  final TripRepo tripRepo = TripRepo();

  final String recentTripWidgetKey = 'recentTripWidgetKey';
  final String activeTripParticipentsWidgetKey =
      'activeTripParticipentsWidgetKey';
  final String getNextStopWidgetKey = 'getNextStopWidgetKey';
  final String getStaticticsWidgetKey = 'getStaticticsWidgetKey';

  bool isLoading = true;

  RecentTripResponseModel? _recentTripResponseModel;

  RecentTripResponseModel? get recentTripResponseModel =>
      _recentTripResponseModel;

  Future getAllRecentTrip() async {
    try {
      isLoading = true;
      update([recentTripWidgetKey]);
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {"status": "completed"};
      _recentTripResponseModel =
          await tripRepo.getRecentTrip(data: data, clientId: clientId);
      isLoading = false;
      update([recentTripWidgetKey]);
    } catch (e) {
      ToastServices.error(
          "Error", "Somethings Went's Wrong Please Try After Some time !");
      update([recentTripWidgetKey]);
    }
  }

// get active trip participents
  TripParticipantsResponseModel? _tripParticipantsResponseModel;

  TripParticipantsResponseModel? get tripParticipantsResponseModel =>
      _tripParticipantsResponseModel;

  Future getAllActiveParticipents() async {
    try {
      update([activeTripParticipentsWidgetKey]);
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      _tripParticipantsResponseModel =
          await tripRepo.getTripParticipants(clientId: clientId);
      update([activeTripParticipentsWidgetKey]);
    } catch (e) {
      ToastServices.error(
          "Error", "Somethings Went's Wrong Please Try After Some time !");
      update([activeTripParticipentsWidgetKey]);
    }
  }

  GetNextStopModel? _getNextStopModel;
  int _currentStopIndex = 0;
  GetNextStopModel? get getNextStopModel => _getNextStopModel;
  int get currentStopIndex => _currentStopIndex;

  // Get current stop details
  RouteDetail? get currentStop {
    if (_getNextStopModel?.route?.routeDetails != null &&
        _getNextStopModel!.route!.routeDetails!.isNotEmpty &&
        _currentStopIndex < _getNextStopModel!.route!.routeDetails!.length) {
      return _getNextStopModel!.route!.routeDetails![_currentStopIndex];
    }
    return null;
  }

  // Get next stop details
  RouteDetail? get nextStop {
    if (_getNextStopModel?.route?.routeDetails != null &&
        _getNextStopModel!.route!.routeDetails!.isNotEmpty &&
        (_currentStopIndex + 1) <
            _getNextStopModel!.route!.routeDetails!.length) {
      return _getNextStopModel!.route!.routeDetails![_currentStopIndex + 1];
    }
    return null;
  }

  // Check if there's a next stop available
  bool get hasNextStop {
    if (_getNextStopModel?.route?.routeDetails != null &&
        _getNextStopModel!.route!.routeDetails!.isNotEmpty) {
      return (_currentStopIndex + 1) <
          _getNextStopModel!.route!.routeDetails!.length;
    }
    return false;
  }

  // Check if this is the last stop
  bool get isLastStop {
    if (_getNextStopModel?.route?.routeDetails != null &&
        _getNextStopModel!.route!.routeDetails!.isNotEmpty) {
      return _currentStopIndex ==
          (_getNextStopModel!.route!.routeDetails!.length - 1);
    }
    return false;
  }

  // Get display text for current stop
  String get currentStopDisplayText {
    if (currentStop != null) {
      if (_currentStopIndex == 0) {
        return "CURRENT STOP - ${currentStop!.boardingPoint?.toUpperCase() ?? 'UNKNOWN'}";
      } else {
        return "CURRENT STOP - ${currentStop!.boardingPoint?.toUpperCase() ?? 'UNKNOWN'}";
      }
    }
    return "NO STOP AVAILABLE";
  }

  // Get display text for next stop
  String get nextStopDisplayText {
    if (nextStop != null) {
      return "NEXT STOP - ${nextStop!.boardingPoint?.toUpperCase() ?? 'UNKNOWN'}";
    } else if (isLastStop) {
      return "FINAL DESTINATION REACHED";
    }
    return "NO NEXT STOP";
  }

  Future<void> getNextStopTrip() async {
    try {
      isLoading = true;
      update([getNextStopWidgetKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      _getNextStopModel = await tripRepo.getNextStop(
          clientId: clientId, routeId: "4ee435cb-9d11-499c-9fb3-ecae4f1c5d9e");

      // Reset to first stop when data is loaded
      _currentStopIndex = 0;
      isLoading = false;
      update([getNextStopWidgetKey]);
    } catch (e) {
      isLoading = false;
      ToastServices.error(
          "Error", "Something went wrong! Please try after some time.");
      update([getNextStopWidgetKey]);
    }
  }

  // Move to next stop
  void moveToNextStop() {
    if (hasNextStop) {
      _currentStopIndex++;
      update([getNextStopWidgetKey]);

      // Optional: Show toast for stop change
      ToastServices.success("Stop Updated",
          "Moved to ${currentStop?.boardingPoint ?? 'next stop'}");
    } else {
      ToastServices.warning(
          "Journey Complete", "You have reached the final destination!");
    }
  }

  // Reset to first stop
  void resetToFirstStop() {
    _currentStopIndex = 0;
    update([getNextStopWidgetKey]);
  }

  // Get total stops count
  int get totalStops {
    return _getNextStopModel?.route?.routeDetails?.length ?? 0;
  }

  // Get current stop number (1-based)
  int get currentStopNumber {
    return _currentStopIndex + 1;
  }

  GetTripStaticsticsModel? _getTripStaticsticsModel;

  GetTripStaticsticsModel? get getTripStaticsticsModel =>
      _getTripStaticsticsModel;

  Future<void> getStaticsticsCountTrip() async {
    try {
      isLoading = true;
      update([getStaticticsWidgetKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      _getTripStaticsticsModel = await tripRepo.getStaticstics(
          clientId: clientId, routeId: "4ee435cb-9d11-499c-9fb3-ecae4f1c5d9e");
      isLoading = false;
      update([getStaticticsWidgetKey]);
    } catch (e) {
      isLoading = false;
      ToastServices.error(
          "Error", "Something went wrong! Please try after some time.");
      update([getStaticticsWidgetKey]);
    }
  }
}
