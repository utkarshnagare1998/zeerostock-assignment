import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/trip/controller/current_trip_controller.dart';
import 'package:office_book_app/utils/background_service_helper.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/recent_trip_model.dart';
import '../model/route_response_model.dart';
import '../repo/trip_repo.dart';
// Import your new background location service
import '../service/location_service.dart';

class TripController extends GetxController {

  final ITripRepo tripRepo = TripRepo();

  final String getNextStopWidgetKey = 'getNextStopWidgetKey';
  final String recentTripWidgetKey = 'recentTripWidgetKey';
  final String activeTripParticipentsWidgetKey =
      'activeTripParticipentsWidgetKey';
  final String getStaticticsWidgetKey = 'getStaticticsWidgetKey';
  final String getAllRouteWidgetKey = 'getAllRouteTripWidgetKey';
  final String updateMainUiLayoutWidgetKey = 'updateMainUiLayoutWidgetKey';

  bool isLoading = true;
  bool isPaginationLoading = false;

  // Pagination properties for recent trips
  int currentPage = 1;
  int pageSize = 10;
  int totalRecords = 0;
  bool hasMoreData = true;

  // Date filtering properties
  DateTime? selectedStartDate;
  DateTime? selectedEndDate;
  String get dateRangeText {
    if (selectedStartDate != null && selectedEndDate != null) {
      final formatter = DateFormat('dd MMM yyyy');
      return '${formatter.format(selectedStartDate!)} - ${formatter.format(selectedEndDate!)}';
    }
    return 'Select Date Range';
  }

  RecentTripResponseModel? _recentTripResponseModel;
  RecentTripResponseModel? get recentTripResponseModel =>
      _recentTripResponseModel;

  // List to accumulate all recent trips across pages
  List<Datum> allRecentTrips = [];

  /// Set date range for filtering
  void setDateRange(DateTime? startDate, DateTime? endDate) {
    selectedStartDate = startDate;
    selectedEndDate = endDate;
    
    // Log the selected dates
    if (startDate != null && endDate != null) {
      LoggerService.log("Date range selected: ${DateFormat('yyyy-MM-dd').format(startDate)} to ${DateFormat('yyyy-MM-dd').format(endDate)}");
    } else {
      LoggerService.log("Date range cleared");
    }
    
    // Refresh trips with new date filter
    getAllRecentTrip();
  }

  /// Clear date filter
  void clearDateFilter() {
    selectedStartDate = null;
    selectedEndDate = null;
    LoggerService.log("Date filter cleared");
    getAllRecentTrip();
  }

  /// Fetch all recent trips (initial load)
  Future getAllRecentTrip() async {
    try {
      isLoading = true;
      currentPage = 1;
      allRecentTrips.clear();
      hasMoreData = true;
      update([recentTripWidgetKey]);

      await _fetchRecentTrips(page: currentPage, pageSize: pageSize);
      
      isLoading = false;
      update([recentTripWidgetKey]);
    } catch (e) {
      isLoading = false;
      update([recentTripWidgetKey]);
      ToastServices.error(
          "Error", "Something went wrong. Please try after some time!");
      LoggerService.error("Error in getAllRecentTrip: $e");
    }
  }

  /// Fetch recent trips for pagination
  Future<void> fetchRecentTripsPaginated(int page, int limit) async {
    if (isPaginationLoading || !hasMoreData) return;

    try {
      isPaginationLoading = true;
      await _fetchRecentTrips(page: page, pageSize: limit);
      isPaginationLoading = false;
    } catch (e) {
      isPaginationLoading = false;
      ToastServices.error('Error', 'Failed to fetch more trips: $e');
      LoggerService.error("Error in fetchRecentTripsPaginated: $e");
    }
  }

  /// Private method to fetch recent trips from API
  Future<void> _fetchRecentTrips({required int page, required int pageSize}) async {
    String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
    String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());

    Map<String, dynamic> queryParams = {
      "status": "completed",
      "page": page.toString(),
      "limit": pageSize.toString(),
    };

    // Add user_id if available
    if (userId != null && userId.isNotEmpty) {
      queryParams["user_id"] = userId;
    }

    // Add date filters if selected
    if (selectedStartDate != null && selectedEndDate != null) {
      queryParams["start_date"] = DateFormat('yyyy-MM-dd').format(selectedStartDate!);
      queryParams["end_date"] = DateFormat('yyyy-MM-dd').format(selectedEndDate!);
      
      LoggerService.log("📅 Filtering trips from ${queryParams["start_date"]} to ${queryParams["end_date"]}");
    }

    LoggerService.log("📞 Fetching recent trips - Page: $page, Limit: $pageSize");
    LoggerService.log("Query Params: $queryParams");

    final response = await tripRepo.getRecentTrip(
      data: queryParams,
      clientId: clientId,
    );

    if (response != null) {
      _recentTripResponseModel = response;
      
      // Update pagination info
      totalRecords = response.pagination?.total ?? 0;
      currentPage = response.pagination?.currentPage ?? page;
      
      // Add new items to the list
      if (response.data != null) {
        if (page == 1) {
          // First page - replace all data
          allRecentTrips = List<Datum>.from(response.data!);
        } else {
          // Subsequent pages - append data
          allRecentTrips.addAll(response.data!);
        }
      }
      
      // Check if there's more data
      hasMoreData = allRecentTrips.length < totalRecords;
      
      LoggerService.log("✅ Fetched ${response.data?.length ?? 0} trips. Total loaded: ${allRecentTrips.length}/$totalRecords");
      
      update([recentTripWidgetKey]);
    }
  }

  /// Refresh recent trips (for pull-to-refresh)
  Future<void> refreshRecentTrips() async {
    await getAllRecentTrip();
  }

  // start trip with background location tracking
  Future startTrip({required Map<String, dynamic> data}) async {
    try {
      showLoadingDialog();
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      final response = await tripRepo.startTrip(data: data, clientId: clientId);
      if (response) {
        // onTripStart();
        BackgroundServiceHelper().initializeService();
        ToastServices.success("Success", "Trip created successfully");
        update([updateMainUiLayoutWidgetKey]);
        // Refresh recent trips after starting a new trip
        await refreshRecentTrips();
      } else {
        ToastServices.error(
            "Error", "Something went wrong. Please try after some time!");
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Something went wrong. Please try after some time!");
    } finally {
      hideLoadingDialog();
    }
  }

  Future endTrip() async {
    try {
      showLoadingDialog();
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String tripId =
          GetStorage().read(LocalStorageKeyStrings.tripsId.toString());
      final now = DateTime.now();
      final formattedDate = DateFormat('yyyy-MM-dd').format(now);
      final formattedTime = DateFormat('HH:mm:ss').format(now);

      Map<String, dynamic> data = {
        "end_date": formattedDate,
        "end_time": formattedTime,
        "status": "completed"
      };
      final response = await tripRepo.endTrip(
          data: data, clientId: clientId, tripId: tripId);
      if (response) {
        // onTripEnd();
        BackgroundServiceHelper().stopService();
        update([updateMainUiLayoutWidgetKey]);
        ToastServices.success("Success", "Trip ended successfully");
        CurrentTripController().clearstoreRouteData();
        // Refresh recent trips after ending a trip
        await refreshRecentTrips();
      } else {
        update([updateMainUiLayoutWidgetKey]);
        ToastServices.error(
            "Error", "Something went wrong. Please try after some time!");
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Something went wrong. Please try after some time!");
    } finally {
      hideLoadingDialog();
    }
  }

  Future<bool> onTripStart() async {
    try {
      // Get trip data from storage
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString()) ?? '';
      String tripId =
          GetStorage().read(LocalStorageKeyStrings.tripsId.toString()) ?? '';

      if (clientId.isEmpty || tripId.isEmpty) {
        LoggerService.log(
            "Error: Missing trip data - clientId=$clientId, tripId=$tripId");
        return false;
      }

      // Start background location tracking with trip data for direct API calls
      final success = await LocationTrackerService.startTrackingWithTripData(
        onLocationUpdate: (lat, lon) {
          LoggerService.log("Location update received: $lat, $lon");
          sendLocationToServer(lat, lon);
        },
        clientId: clientId,
        tripId: tripId,
        baseUrl:
            "https://${EndPoint.appBaseUrl}", // Replace with your actual API base URL
      );

      if (success) {
        LoggerService.log("Trip started successfully with background tracking");
        return true;
      } else {
        LoggerService.log("Failed to start background tracking");
        return false;
      }
    } catch (e) {
      LoggerService.log("Error in onTripStart: $e");
      return false;
    }
  }

  void onTripEnd() {
    // Clear trip data from background service
    BackgroundLocationService.clearTripData();
    // Stop background location tracking
    LocationTrackerService.stopTracking();
  }

  Future sendLocationToServer(double lat, double lon) async {
    try {
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {
        "trip_id": GetStorage().read(LocalStorageKeyStrings.tripsId).toString(),
        "coordinates": {"lat": lat, "lng": lon}
      };
      await tripRepo.updateActiveTripLocation(data: data, clientId: clientId,tripId: '34553534');
      LoggerService.log("Location sent to server successfully: $lat, $lon");
    } catch (e) {
      LoggerService.log("Error sending location to server: $e");
      ToastServices.error(
          "Error", "Failed to update location. Will retry automatically.");
    }
  }

  // Check if trip is currently active
  bool get isTripActive {
    return LocationTrackerService.isTracking;
  }

  // Method to check background service status
  Future<bool> checkBackgroundServiceStatus() async {
    return await BackgroundLocationService.isBackgroundServiceRunning();
  }

  RouteResponseModel? _routeResponseModel;
  RouteResponseModel? get routeResponseModel => _routeResponseModel;

  Future<void> getAllAvalaibleRoute() async {
    try {
      isLoading = true;
      update([getAllRouteWidgetKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      if (clientId == null) {
        ToastServices.error(
            "Error", "Client ID not found. Please login again.");
        isLoading = false;
        update([getAllRouteWidgetKey]);
        return;
      }

      Map<String, dynamic> data = {
        "user_id":
            GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString(),
      };

      _routeResponseModel =
          await tripRepo.getDriverRoutes(data: data, clientId: clientId);

      if (_routeResponseModel == null) {
      } else if (_routeResponseModel!.data == null ||
          _routeResponseModel!.data!.isEmpty) {
      }

      isLoading = false;
      update([getAllRouteWidgetKey]);
    } catch (e) {
      isLoading = false;
      LoggerService.log("Error in getAllAvalaibleRoute: $e");
      update([getAllRouteWidgetKey]);
    }
  }

  RouteData? getRouteById(String routeId) {
    if (_routeResponseModel?.data == null) return null;
    try {
      return _routeResponseModel!.data!
          .firstWhere((route) => route.route?.id == routeId);
    } catch (e) {
      return null;
    }
  }

  // Helper method to get all route IDs
  List<String> getAllRouteIds() {
    if (_routeResponseModel?.data == null) return [];

    return _routeResponseModel!.data!
        .where((route) => route.route?.id != null)
        .map((route) => route.route!.id!)
        .toList();
  }

  @override
  void onClose() {
    // Ensure tracking is stopped when controller is disposed
    LocationTrackerService.stopTracking();
    super.onClose();
  }
}