import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/current_trip_response_model.dart';
import '../model/get_next_stop_model.dart';
import '../model/get_statistics_model.dart';
import '../model/recent_trip_model.dart';
import '../model/route_response_model.dart';
import '../model/trip_participent_response_model.dart';

class TripRepo {
  static final _instance = TripRepo._internal();
  TripRepo._internal();
  factory TripRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

// get all recent trip
  Future<RecentTripResponseModel?> getRecentTrip(
      {required Map<String, dynamic> data, String? clientId}) async {
    try {
      RecentTripResponseModel? recentTripResponseModel;
      final response = await _service.getRequest(
        "${EndPoint.getAllRecentTripsUrl}/$clientId",
        queryParameters: data,
      );
      recentTripResponseModel = RecentTripResponseModel.fromJson(response);
      return recentTripResponseModel;
    } catch (e) {
      return null;
    }
  }

  // Add this method to your TripRepo class
  Future<bool> onboard(
      {required Map<String, dynamic> data, required String clientId}) async {
    try {
      await _service.postRequest("${EndPoint.onboardTripStatusParticipents}/$clientId",
          body: data);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> offBoardParticipents(
      {required Map<String, dynamic> data, required String clientId,required String participentId}) async {
    try {
      await _service.putRequest("${EndPoint.onboardTripStatusParticipents}/$clientId/participants/$participentId",
          body: data);
      return true;
    } catch (e) {
      return false;
    }
  }

//get all active trip Participents
  Future<TripParticipantsResponseModel?> getTripParticipants(
      {String? clientId, String? routeId,Map<String,dynamic>? data}) async {
    try {
      TripParticipantsResponseModel? tripParticipantsResponseModel;
      final response = await _service.getRequest(
        "${EndPoint.getTripParticipantsUrl}/$clientId/route/$routeId",
        queryParameters: data
        // queryParameters: data,
      );
      tripParticipantsResponseModel =
          TripParticipantsResponseModel.fromJson(response);
      return tripParticipantsResponseModel;
    } catch (e) {
      return null;
    }
  }

// start trip
  Future<bool> startTrip({
    required Map<String, dynamic> data,
    required String clientId,
  }) async {
    try {
      final response = await _service.postRequest(
        "${EndPoint.getAllRecentTripsUrl}/$clientId",
        body: data,
      );

      if (response != null && response['success'] == true) {
        final tripId = response['data']?['trips_id'];
        if (tripId != null) {
          GetStorage().write(LocalStorageKeyStrings.tripsId, tripId);
        }
        return true;
      }
      return false;
    } catch (e) {
      // Optionally log or handle the exception
      return false;
    }
  }

// end Trip
  Future<bool> endTrip(
      {required Map<String, dynamic> data,
      required String clientId,
      required String tripId}) async {
    try {
      final response = await _service.putRequest(
        "${EndPoint.getAllRecentTripsUrl}/$clientId/trip/$tripId",
        body: data,
      );

      if (response != null && response['success'] == true) {
        final tripId = response['data']?['trips_id'];
        if (tripId != null) {
          GetStorage().remove(LocalStorageKeyStrings.tripsId.toString());
          GetStorage().remove(LocalStorageKeyStrings.tripType);
          GetStorage().remove(LocalStorageKeyStrings.currentRouteStopIndex);
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// update active trip locaiton
  Future<bool> updateActiveTripLocation(
      {required Map<String, dynamic> data, required String clientId}) async {
    try {
      await _service.postRequest(
          "${EndPoint.updateActiveTripLocationUrl}$clientId",
          body: data);
      return true;
    } catch (e) {
      return false;
    }
  }

// next
Future<GetNextStopModel?> getNextStop({
  required String clientId,
  required String routeId,
  required String type, 
}) async {
  try {
    final response = await _service.getRequest(
      "${EndPoint.getNextStopUrl}/$clientId/route/$routeId",
      queryParameters: {
        "type": type, 
      },
    );
    return GetNextStopModel.fromJson(response);
  } catch (e) {
    return null;
  }
}


// get driver routes
  Future<RouteResponseModel?> getDriverRoutes(
      {required Map<String, dynamic> data, String? clientId}) async {
    try {
      RouteResponseModel? routeResponseModel;
      final response = await _service.getRequest(
        "${EndPoint.getAllRouteUrl}/$clientId",
        queryParameters: data,
      );
      routeResponseModel = RouteResponseModel.fromJson(response);
      return routeResponseModel;
    } catch (e) {
      return null;
    }
  }

  // statictics count
  Future<GetTripStaticsticsModel?> getStaticstics(
      {String? clientId, String? routeId}) async {
    try {
      GetTripStaticsticsModel? getTripStaticsticsModel;
      final response = await _service.getRequest(
        "${EndPoint.getStaticsticsUrl}/$clientId/route/$routeId/statistics",
      );
      getTripStaticsticsModel = GetTripStaticsticsModel.fromJson(response);
      return getTripStaticsticsModel;
    } catch (e) {
      return null;
    }
  }

  // statictics count
  Future<CurrentTripResponseModel?> getCurrentTripData(
      {String? clientId, String? tripId}) async {
    try {
      CurrentTripResponseModel? currentTripResponseModel;
      final response = await _service.getRequest(
        "${EndPoint.getAllRecentTripsUrl}/$clientId/trip/$tripId",
      );
      currentTripResponseModel = CurrentTripResponseModel.fromJson(response);
      return currentTripResponseModel;
    } catch (e) {
      return null;
    }
  }
}
