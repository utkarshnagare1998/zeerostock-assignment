import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/trip/controller/current_trip_controller.dart';
import 'package:office_book_app/utils/background_service_helper.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/recent_trip_model.dart';
import '../model/route_response_model.dart';
import '../repo/trip_repo.dart';

class TripController extends GetxController {

  final ITripRepo tripRepo = TripRepo();
  final BackgroundServiceHelper _backgroundServiceHelper = BackgroundServiceHelper();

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

  // Start trip with background location tracking
  Future startTrip({required Map<String, dynamic> data}) async {
    try {
      showLoadingDialog();
      LoggerService.log("🚀 Starting trip with data: $data");
      
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString()) ?? "";
      
      if (clientId.isEmpty) {
        ToastServices.error("Error", "Client ID not found. Please login again.");
        return;
      }

      // Call API to start trip
      final response = await tripRepo.startTrip(data: data, clientId: clientId);
      
      if (response) {
        LoggerService.log("✅ Trip started successfully via API");
        
        // Start background service only after API success
        bool serviceStarted = await _startBackgroundService();
        
        if (serviceStarted) {
          LoggerService.log("✅ Background service started successfully after trip start");
          ToastServices.success("Success", "Trip created and tracking started successfully");
        } else {
          LoggerService.log("⚠️ Trip created but background service failed to start");
          ToastServices.success("Success", "Trip created successfully, but location tracking may not work");
        }
        
        update([updateMainUiLayoutWidgetKey]);
        // Refresh recent trips after starting a new trip
        await refreshRecentTrips();
        
      } else {
        LoggerService.log("❌ Failed to start trip via API");
        ToastServices.error("Error", "Failed to start trip. Please try again.");
      }
    } catch (e) {
      LoggerService.error("❌ Error in startTrip: $e");
      ToastServices.error("Error", "Something went wrong. Please try after some time!");
    } finally {
      hideLoadingDialog();
    }
  }

  // End trip and stop background service
  Future endTrip() async {
    try {
      showLoadingDialog();
      LoggerService.log("🛑 Ending trip...");
      
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString()) ?? "";
      String tripId = GetStorage().read(LocalStorageKeyStrings.tripsId.toString()) ?? "";
      
      if (clientId.isEmpty || tripId.isEmpty) {
        ToastServices.error("Error", "Trip information not found. Please try again.");
        return;
      }

      final now = DateTime.now();
      final formattedDate = DateFormat('yyyy-MM-dd').format(now);
      final formattedTime = DateFormat('HH:mm:ss').format(now);

      Map<String, dynamic> data = {
        "end_date": formattedDate,
        "end_time": formattedTime,
        "status": "completed"
      };

      // Call API to end trip
      final response = await tripRepo.endTrip(data: data, clientId: clientId, tripId: tripId);
      
      if (response) {
        LoggerService.log("✅ Trip ended successfully via API");
        
        // Stop background service after API success
        bool serviceStopped = await _stopBackgroundService();
        
        if (serviceStopped) {
          LoggerService.log("✅ Background service stopped successfully after trip end");
        } else {
          LoggerService.log("⚠️ Trip ended but failed to stop background service");
        }
        
        update([updateMainUiLayoutWidgetKey]);
        ToastServices.success("Success", "Trip ended successfully");
        CurrentTripController().clearstoreRouteData();
        
        // Refresh recent trips after ending a trip
        await refreshRecentTrips();
        
      } else {
        LoggerService.log("❌ Failed to end trip via API");
        update([updateMainUiLayoutWidgetKey]);
        ToastServices.error("Error", "Failed to end trip. Please try again.");
      }
    } catch (e) {
      LoggerService.error("❌ Error in endTrip: $e");
      ToastServices.error("Error", "Something went wrong. Please try after some time!");
    } finally {
      hideLoadingDialog();
    }
  }

  // Private method to start background service with retry logic
  Future<bool> _startBackgroundService() async {
    try {
      LoggerService.log("🔄 Attempting to start background service...");
      
      // Check if service is already running
      bool isRunning = await _backgroundServiceHelper.isServiceRunning();
      if (isRunning) {
        LoggerService.log("ℹ️ Background service is already running");
        return true;
      }

      // Initialize service first (if not already done)
      await _backgroundServiceHelper.initializeService();
      
      // Start the service
      await _backgroundServiceHelper.startService();
      
      // Verify service started with a small delay and retry logic
      await Future.delayed(const Duration(milliseconds: 500));
      
      for (int attempt = 1; attempt <= 3; attempt++) {
        bool started = await _backgroundServiceHelper.isServiceRunning();
        if (started) {
          LoggerService.log("✅ Background service verified running after attempt $attempt");
          return true;
        }
        
        if (attempt < 3) {
          LoggerService.log("⏳ Service not running, retrying attempt ${attempt + 1}...");
          await Future.delayed(Duration(milliseconds: 500 * attempt));
          await _backgroundServiceHelper.startService();
        }
      }
      
      LoggerService.log("❌ Failed to start background service after 3 attempts");
      return false;
      
    } catch (e) {
      LoggerService.error("❌ Error starting background service: $e");
      return false;
    }
  }

  // Private method to stop background service
  Future<bool> _stopBackgroundService() async {
    try {
      LoggerService.log("🔄 Attempting to stop background service...");
      
      // Check if service is running
      bool isRunning = await _backgroundServiceHelper.isServiceRunning();
      if (!isRunning) {
        LoggerService.log("ℹ️ Background service is not running");
        return true;
      }

      // Stop the service
      await _backgroundServiceHelper.stopService();
      
      // Verify service stopped with a small delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      bool stopped = !(await _backgroundServiceHelper.isServiceRunning());
      if (stopped) {
        LoggerService.log("✅ Background service stopped successfully");
        return true;
      } else {
        LoggerService.log("⚠️ Background service may still be running");
        return false;
      }
      
    } catch (e) {
      LoggerService.error("❌ Error stopping background service: $e");
      return false;
    }
  }

  // Check current background service status
  Future<bool> checkBackgroundServiceStatus() async {
    try {
      bool isRunning = await _backgroundServiceHelper.isServiceRunning();
      LoggerService.log("🔍 Background service status: ${isRunning ? 'RUNNING' : 'STOPPED'}");
      return isRunning;
    } catch (e) {
      LoggerService.error("❌ Error checking background service status: $e");
      return false;
    }
  }

  // Method to manually restart background service (for debugging/recovery)
  Future<bool> restartBackgroundService() async {
    try {
      LoggerService.log("🔄 Manually restarting background service...");
      
      // First stop if running
      await _stopBackgroundService();
      
      // Wait a bit
      await Future.delayed(const Duration(seconds: 1));
      
      // Then start
      bool started = await _startBackgroundService();
      
      if (started) {
        LoggerService.log("✅ Background service restarted successfully");
        ToastServices.success("Success", "Location tracking restarted");
      } else {
        LoggerService.log("❌ Failed to restart background service");
        ToastServices.error("Error", "Failed to restart location tracking");
      }
      
      return started;
    } catch (e) {
      LoggerService.error("❌ Error restarting background service: $e");
      return false;
    }
  }

  // Legacy methods for compatibility (kept but not actively used)
  Future<bool> onTripStart() async {
    // This method is kept for compatibility but the main logic is now in startTrip()
    LoggerService.log("⚠️ Legacy onTripStart called - main logic is now in startTrip()");
    return await checkBackgroundServiceStatus();
  }

  void onTripEnd() {
    // This method is kept for compatibility but the main logic is now in endTrip()
    LoggerService.log("⚠️ Legacy onTripEnd called - main logic is now in endTrip()");
  }

  Future sendLocationToServer(double lat, double lon) async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString()) ?? "";
      String tripId = GetStorage().read(LocalStorageKeyStrings.tripsId.toString()) ?? "";
      
      Map<String, dynamic> data = {
        "coordinates": {"lat": lat, "lng": lon}
      };
      
      await tripRepo.updateActiveTripLocation(data: data, clientId: clientId, tripId: tripId);
      LoggerService.log("✅ Location sent to server successfully: $lat, $lon");
    } catch (e) {
      LoggerService.error("❌ Error sending location to server: $e");
      ToastServices.error("Error", "Failed to update location. Will retry automatically.");
    }
  }

  // Check if trip is currently active based on background service status
  bool get isTripActive {
    // This is now based on background service status rather than external service
    return _backgroundServiceHelper.isServiceRunning() as bool? ?? false;
  }

  RouteResponseModel? _routeResponseModel;
  RouteResponseModel? get routeResponseModel => _routeResponseModel;

  Future<void> getAllAvalaibleRoute() async {
    try {
      isLoading = true;
      update([getAllRouteWidgetKey]);

      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      if (clientId == null) {
        ToastServices.error("Error", "Client ID not found. Please login again.");
        isLoading = false;
        update([getAllRouteWidgetKey]);
        return;
      }

      Map<String, dynamic> data = {
        "user_id": GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString(),
      };

      _routeResponseModel = await tripRepo.getDriverRoutes(data: data, clientId: clientId);

      if (_routeResponseModel == null) {
        LoggerService.log("No route response received");
      } else if (_routeResponseModel!.data == null || _routeResponseModel!.data!.isEmpty) {
        LoggerService.log("No routes found in response");
      }

      isLoading = false;
      update([getAllRouteWidgetKey]);
    } catch (e) {
      isLoading = false;
      LoggerService.error("Error in getAllAvalaibleRoute: $e");
      update([getAllRouteWidgetKey]);
    }
  }

  RouteData? getRouteById(String routeId) {
    if (_routeResponseModel?.data == null) return null;
    try {
      return _routeResponseModel!.data!.firstWhere((route) => route.route?.id == routeId);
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
    // Ensure background service is stopped when controller is disposed
    _stopBackgroundService();
    super.onClose();
  }
}