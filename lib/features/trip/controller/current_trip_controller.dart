import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/current_trip_response_model.dart';
import '../model/get_next_stop_model.dart';
import '../model/get_statistics_model.dart';
import '../model/trip_participent_response_model.dart';
import '../repo/trip_repo.dart';

class CurrentTripController extends GetxController {
  final TripRepo tripRepo = TripRepo();

  // Widget keys for specific updates
  static const String getCurrentTripWidgetKey = 'getCurrentTripWidgetKey';
  static const String tripCardExpansionKey = 'trip_card_expansion';
  static const String getStatisticsWidgetKey = 'getStatisticsWidgetKey';
  static const String getNextStopWidgetKey = 'getNextStopWidgetKey';
  static const String activeTripParticipantsWidgetKey =
      'activeTripParticipantsWidgetKey';
  static const String tripsSectionToggleKey = 'trips_section_toggle';

  // Loading states
  bool _isMainLoading = false;
  bool _isRefreshing = false;
  bool _isCardExpanded = false;
  bool _isTripsSectionExpanded = false;
  // String type = "pick-up"; 

  // Data models
  CurrentTripResponseModel? _currentTripResponseModel;
  GetTripStaticsticsModel? _getTripStatisticsModel;
  GetNextStopModel? _getNextStopModel;
  TripParticipantsResponseModel? _tripParticipantsResponseModel;

  // Next stop management
  int _currentStopIndex = 0;

  // Getters
  bool get isMainLoading => _isMainLoading;
  bool get isRefreshing => _isRefreshing;
  bool get isCardExpanded => _isCardExpanded;
  bool get isTripsSectionExpanded => _isTripsSectionExpanded;
  CurrentTripResponseModel? get currentTripResponseModel =>
      _currentTripResponseModel;
  GetTripStaticsticsModel? get getTripStatisticsModel =>
      _getTripStatisticsModel;
  GetNextStopModel? get getNextStopModel => _getNextStopModel;
  TripParticipantsResponseModel? get tripParticipantsResponseModel =>
      _tripParticipantsResponseModel;
  int get currentStopIndex => _currentStopIndex;

  // Route ID getter
  String? get currentRouteId => _currentTripResponseModel?.data?.routeId;

  // Get current boarding point ID
  String? get currentBoardingPointId {
    if (_getNextStopModel?.route?.routeDetails != null &&
        _getNextStopModel!.route!.routeDetails!.isNotEmpty &&
        _currentStopIndex < _getNextStopModel!.route!.routeDetails!.length) {
      return _getNextStopModel!.route!.routeDetails![_currentStopIndex].id;
    }
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    _initializeData();
  }

  @override
  void onClose() {
    // Clear all data when controller is disposed
    _clearAllData();
    super.onClose();
  }

  // Initialize all trip data
  Future<void> _initializeData() async {
    _isMainLoading = true;
    update([getCurrentTripWidgetKey]);

    try {
      await _fetchCurrentTrip();

      if (currentRouteId != null) {
        await _fetchAllRelatedData(currentRouteId!);
      }
    } catch (e) {
      _handleError("Failed to initialize trip data", e);
    } finally {
      _isMainLoading = false;
      update([getCurrentTripWidgetKey]);
    }
  }

  // Fetch current trip data
  Future<void> _fetchCurrentTrip() async {
    try {
      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      final tripId =
          GetStorage().read(LocalStorageKeyStrings.tripsId.toString());

      if (clientId == null || tripId == null) {
        throw Exception("Missing client ID or trip ID");
      }

      _currentTripResponseModel =
          await tripRepo.getCurrentTripData(clientId: clientId, tripId: tripId);
    } catch (e) {
      rethrow;
    }
  }

  // Fetch all related data for a route
  Future<void> _fetchAllRelatedData(String routeId) async {
    try {
      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      if (clientId == null) {
        throw Exception("Missing client ID");
      }

      // First fetch next stop to get current boarding point ID
      await _fetchNextStop(clientId, routeId);

      // Then execute other API calls concurrently
      await Future.wait([
        _fetchStatistics(clientId, routeId),
        _fetchParticipants(clientId, routeId),
      ]);

      // Update all widgets after data is loaded
      _updateAllWidgets();
    } catch (e) {
      rethrow;
    }
  }

  // Individual fetch methods
  Future<void> _fetchStatistics(String clientId, String routeId) async {
    try {
      _getTripStatisticsModel =
          await tripRepo.getStaticstics(clientId: clientId, routeId: routeId);
    } catch (e) {
      LoggerService.log("Error fetching statistics: $e");
      rethrow;
    }
  }

  Future<void> _fetchNextStop(String clientId, String routeId) async {
    try {
      _getNextStopModel =
          await tripRepo.getNextStop(clientId: clientId, routeId: routeId, type: GetStorage().read(LocalStorageKeyStrings.tripType).toString().toLowerCase());
      _currentStopIndex = 0;
    } catch (e) {
      LoggerService.log("Error fetching next stop: $e");
      rethrow;
    }
  }

  Future<void> _fetchParticipants(String clientId, String routeId) async {
    try {
      update([activeTripParticipantsWidgetKey]);

      // Use current boarding point ID instead of hardcoded boardingPointId
      final boardingPointId = currentBoardingPointId;

      if (boardingPointId == null) {
        LoggerService.log("No boarding point ID available");
        return;
      }

      Map<String, dynamic> data = {
        "trip_id": GetStorage().read(LocalStorageKeyStrings.tripsId).toString(),
        "boarding_point_id": boardingPointId
      };

      _tripParticipantsResponseModel = await tripRepo.getTripParticipants(
          clientId: clientId, routeId: routeId, data: data);
      update([activeTripParticipantsWidgetKey]);
    } catch (e) {
      update([activeTripParticipantsWidgetKey]);
      LoggerService.log("Error fetching participants: $e");
      rethrow;
    }
  }

  // Public refresh method
  Future<void> refreshAllData() async {
    if (_isRefreshing || currentRouteId == null) return;

    _isRefreshing = true;
    _updateAllWidgets();

    try {
      await _fetchAllRelatedData(currentRouteId!);
      ToastServices.success("Data Refreshed", "Trip data updated successfully");
    } catch (e) {
      _handleError("Failed to refresh data", e);
    } finally {
      _isRefreshing = false;
      _updateAllWidgets();
    }
  }

  // Refresh only current trip
  Future<void> refreshCurrentTrip() async {
    if (_isRefreshing) return;

    _isRefreshing = true;
    update([getCurrentTripWidgetKey]);

    try {
      await _fetchCurrentTrip();

      if (currentRouteId != null) {
        await _fetchAllRelatedData(currentRouteId!);
      }

      ToastServices.success("Trip Refreshed", "Current trip data updated");
    } catch (e) {
      _handleError("Failed to refresh current trip", e);
    } finally {
      _isRefreshing = false;
      update([getCurrentTripWidgetKey]);
    }
  }

  Future<void> onbaardParticipents(
      String boardingPointId, String routeParticipantId, String status) async {
    showLoadingDialog();
    update([getCurrentTripWidgetKey]);

    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      Map<String, dynamic> data = {
        "trips_id": GetStorage().read(LocalStorageKeyStrings.tripsId),
        "boarding_point_id": boardingPointId,
        "route_participant_id": routeParticipantId,
        "status": 'IN'
      };
      LoggerService.log('onboard');
      bool response = await tripRepo.onboard(data: data, clientId: clientId);
      if (response) {
        ToastServices.success("Success", "Participants onboarded!");
        // Refresh participants data for current stop
        await _fetchParticipants(clientId, currentRouteId.toString());
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to onboard participants!");
      _handleError("Failed to onboard participants", e);
    } finally {
      _isRefreshing = false;
      hideLoadingDialog();
      update([getCurrentTripWidgetKey]);
    }
  }

  Future<void> offBaardParticipents(
      String droppingPointId, String routeParticipantId) async {
    showLoadingDialog();
    update([getCurrentTripWidgetKey]);

    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      Map<String, dynamic> data = {
        "dropping_point_id": droppingPointId,
        "status": 'OUT'
      };
      LoggerService.log('offboarded');
      bool response = await tripRepo.offBoardParticipents(
          data: data, clientId: clientId, participentId: routeParticipantId);
      if (response) {
        ToastServices.success("Success", "Participants offboarded!");
        // Refresh participants data for current stop
        await _fetchParticipants(clientId, currentRouteId.toString());
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to offboard participants!");
      _handleError("Failed to offboard participants", e);
    } finally {
      _isRefreshing = false;
      hideLoadingDialog();
      update([getCurrentTripWidgetKey]);
    }
  }

  // Card expansion methods
  void toggleCardExpansion() {
    _isCardExpanded = !_isCardExpanded;
    update([tripCardExpansionKey]);
  }

  void collapseCard() {
    if (_isCardExpanded) {
      _isCardExpanded = false;
      update([tripCardExpansionKey]);
    }
  }

  void expandCard() {
    if (!_isCardExpanded) {
      _isCardExpanded = true;
      update([tripCardExpansionKey]);
    }
  }

  // Trips section toggle methods
  void toggleTripsSection() {
    _isTripsSectionExpanded = !_isTripsSectionExpanded;
    update([tripsSectionToggleKey]);
  }

  void collapseTripsSection() {
    if (_isTripsSectionExpanded) {
      _isTripsSectionExpanded = false;
      update([tripsSectionToggleKey]);
    }
  }

  void expandTripsSection() {
    if (!_isTripsSectionExpanded) {
      _isTripsSectionExpanded = true;
      update([tripsSectionToggleKey]);
    }
  }

  // Next stop management
  RouteDetail? get currentStop {
    if (_getNextStopModel?.route?.routeDetails != null &&
        _getNextStopModel!.route!.routeDetails!.isNotEmpty &&
        _currentStopIndex < _getNextStopModel!.route!.routeDetails!.length) {
      return _getNextStopModel!.route!.routeDetails![_currentStopIndex];
    }
    return null;
  }

  RouteDetail? get nextStop {
    if (_getNextStopModel?.route?.routeDetails != null &&
        _getNextStopModel!.route!.routeDetails!.isNotEmpty &&
        (_currentStopIndex + 1) <
            _getNextStopModel!.route!.routeDetails!.length) {
      return _getNextStopModel!.route!.routeDetails![_currentStopIndex + 1];
    }
    return null;
  }

  bool get hasNextStop {
    if (_getNextStopModel?.route?.routeDetails != null &&
        _getNextStopModel!.route!.routeDetails!.isNotEmpty) {
      return (_currentStopIndex + 1) <
          _getNextStopModel!.route!.routeDetails!.length;
    }
    return false;
  }

  bool get isLastStop {
    if (_getNextStopModel?.route?.routeDetails != null &&
        _getNextStopModel!.route!.routeDetails!.isNotEmpty) {
      return _currentStopIndex ==
          (_getNextStopModel!.route!.routeDetails!.length - 1);
    }
    return false;
  }

  String get currentStopDisplayText {
    if (currentStop != null) {
      return "CURRENT STOP - ${currentStop!.boardingPoint?.toUpperCase() ?? 'UNKNOWN'}";
    }
    return "NO STOP AVAILABLE";
  }

  String get nextStopDisplayText {
    if (nextStop != null) {
      return "NEXT STOP - ${nextStop!.boardingPoint?.toUpperCase() ?? 'UNKNOWN'}";
    } else if (isLastStop) {
      return "FINAL DESTINATION REACHED";
    }
    return "NO NEXT STOP";
  }

  int get totalStops => _getNextStopModel?.route?.routeDetails?.length ?? 0;
  int get currentStopNumber => _currentStopIndex + 1;

  // Updated moveToNextStop method to refresh participants
  void moveToNextStop() async {
    if (hasNextStop) {
      _currentStopIndex++;
      update([getNextStopWidgetKey]);

      // Refresh participants data for the new current stop
      if (currentRouteId != null) {
        try {
          final clientId =
              GetStorage().read(LocalStorageKeyStrings.clientId.toString());
          if (clientId != null) {
            await _fetchParticipants(clientId, currentRouteId!);
          }
        } catch (e) {
          LoggerService.log(
              "Error refreshing participants after moving to next stop: $e");
        }
      }

      ToastServices.success("Stop Updated",
          "Moved to ${currentStop?.boardingPoint ?? 'next stop'}");
    } else {
      ToastServices.warning(
          "Journey Complete", "You have reached the final destination!");
    }
  }

  void resetToFirstStop() async {
    _currentStopIndex = 0;
    update([getNextStopWidgetKey]);

    // Refresh participants data for the first stop
    if (currentRouteId != null) {
      try {
        final clientId =
            GetStorage().read(LocalStorageKeyStrings.clientId.toString());
        if (clientId != null) {
          await _fetchParticipants(clientId, currentRouteId!);
        }
      } catch (e) {
        LoggerService.log("Error refreshing participants after reset: $e");
      }
    }

    ToastServices.warning("Reset", "Moved back to first stop");
  }

  // Helper methods
  void _updateAllWidgets() {
    update([
      getCurrentTripWidgetKey,
      getStatisticsWidgetKey,
      getNextStopWidgetKey,
      activeTripParticipantsWidgetKey,
    ]);
  }

  void _handleError(String message, dynamic error) {
    LoggerService.log("$message: $error");
    ToastServices.error(
        "Error", "Something went wrong! Please try after some time.");
  }

  void _clearAllData() {
    _currentTripResponseModel = null;
    _getTripStatisticsModel = null;
    _getNextStopModel = null;
    _tripParticipantsResponseModel = null;
    _currentStopIndex = 0;
    _isMainLoading = false;
    _isRefreshing = false;
    _isCardExpanded = false;
    _isTripsSectionExpanded = false;
  }

  // Public method to clear data (if needed externally)
  void clearCurrentTripData() {
    _clearAllData();
    _updateAllWidgets();
  }
}
