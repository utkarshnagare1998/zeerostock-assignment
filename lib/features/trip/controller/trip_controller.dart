import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/trip/model/recent_trip_model.dart';
import 'package:office_book_app/features/trip/repo/trip_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';

import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/route_response_model.dart';
import '../model/trip_participent_response_model.dart';
import '../service/location_service.dart';

class TripController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    getAllRecentTrip();
  }

  final TripRepo tripRepo = TripRepo();

  final String recentTripWidgetKey = 'recentTripWidgetKey';
  final String activeTripParticipentsWidgetKey =
      'activeTripParticipentsWidgetKey';
  final String getAllRouteWidgetKey = 'getAllRouteTripWidgetKey';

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

  // start trip
  Future StartTrip(Map<String, dynamic>? data) async {
    try {
      showLoadingDialog();
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {
        "start_date": "2025-06-10",
        "end_date": "2025-06-12",
        "start_time": "09:30:00",
        "type": "Pick-up",
        "end_time": "12:00:00",
        "route_id": "7708b585-d4d9-46e0-8c4e-606dca94d8fa",
        "driver_id": "d24eb98f-25cf-4ffb-b0a4-4c07373f1760",
        "vehicle_id": "0b873b9f-5382-44af-bb15-231ee7c1dde2",
        "caretaker_id": "32e09c47-dff7-48f0-93b8-60b3a559da13"
      };
      await tripRepo.startTrip(data: data, clientId: clientId);
      onTripStart();
            ToastServices.success(
          "Success", "Trip created successfully");

    } catch (e) {
      ToastServices.error(
          "Error", "Somethings Went's Wrong Please Try After Some time !");
    } finally {
      hideLoadingDialog();
    }
  }

  void onTripStart() {
    LocationTrackerService.startTracking((lat, lon) {
      print("Sending location: $lat, $lon");
      sendLocationToServer(lat, lon);
    });
  }

  void onTripEnd() {
    LocationTrackerService.stopTracking();
  }

  Future sendLocationToServer(double lat, double lon) async {
    try {
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {
        "trip_id":GetStorage().read(LocalStorageKeyStrings.tripsId).toString(),
        "coordinates": {"lat": lat, "lng": lon}
      };
      await tripRepo.updateActiveTripLocation(data: data, clientId: clientId);
    } catch (e) {
      ToastServices.error(
          "Error", "Somethings Went's Wrong Please Try After Some time !");
    }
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
        "user_id":GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString(),
      };

      _routeResponseModel =
          await tripRepo.getDriverRoutes(data: data, clientId: clientId);

      if (_routeResponseModel == null) {
        ToastServices.error(
            "Error", "Failed to fetch routes. Please try again.");
      } else if (_routeResponseModel!.data == null ||
          _routeResponseModel!.data!.isEmpty) {
        ToastServices.warning("Info", "No routes available at the moment.");
      }

      isLoading = false;
      update([getAllRouteWidgetKey]);
    } catch (e) {
      isLoading = false;
      print("Error in getAllAvalaibleRoute: $e");
      ToastServices.error(
          "Error", "Something went wrong. Please try after some time!");
      update([getAllRouteWidgetKey]);
    }
  }

  // Helper method to get route by ID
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
}
