import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/trip/model/trip_particepents_module.dart';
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


abstract class ITripRepo {
  Future<RecentTripResponseModel?> getRecentTrip({
    required Map<String, dynamic> data,
    String? clientId,
  });

  Future<bool> onboard({
    required Map<String, dynamic> data,
    required String clientId,
  });

  Future<bool> offBoardParticipents({
    required Map<String, dynamic> data,
    required String clientId,
    required String participentId,
  });

  Future<TripParticipantsResponseModel?> getTripParticipants({
    String? clientId,
    String? routeId,
    Map<String, dynamic>? data,
  });

  Future<bool> startTrip({
    required Map<String, dynamic> data,
    required String clientId,
  });

  Future<bool> endTrip({
    required Map<String, dynamic> data,
    required String clientId,
    required String tripId,
  });

  Future<bool> updateActiveTripLocation({
    required Map<String, dynamic> data,
    required String clientId,
    required String tripId,
  });

  Future<GetNextStopModel?> getNextStop({
    required String clientId,
    required String routeId,
    required String type,
  });

  Future<RouteResponseModel?> getDriverRoutes({
    required Map<String, dynamic> data,
    String? clientId,
  });

  Future<GetTripStaticsticsModel?> getStaticstics({
    String? clientId,
    String? routeId,
  });

  Future<CurrentTripResponseModel?> getCurrentTripData({
    String? clientId,
    String? tripId,
  });
  Future<TripParticepentsModule?> getTripParticepents({
    String? clientId,
    String? tripId,
  }); 
}



class TripRepo implements ITripRepo {
  static final TripRepo _instance = TripRepo._internal();
  TripRepo._internal();
  factory TripRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  // ✅ Implement all methods from ITripRepo...
  @override
  Future<RecentTripResponseModel?> getRecentTrip({required Map<String, dynamic> data, String? clientId}) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getAllRecentTripsUrl}/$clientId",
        queryParameters: data,
      );
      return RecentTripResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> onboard({required Map<String, dynamic> data, required String clientId}) async {
    try {
      await _service.postRequest("${EndPoint.onboardTripStatusParticipents}/$clientId", body: data);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> offBoardParticipents({
    required Map<String, dynamic> data,
    required String clientId,
    required String participentId,
  }) async {
    try {
      await _service.putRequest(
        "${EndPoint.onboardTripStatusParticipents}/$clientId/participants/$participentId",
        body: data,
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<TripParticipantsResponseModel?> getTripParticipants({
    String? clientId,
    String? routeId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getTripParticipantsUrl}/$clientId/route/$routeId",
        queryParameters: data,
      );
      return TripParticipantsResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> startTrip({required Map<String, dynamic> data, required String clientId}) async {
    try {
      final response = await _service.postRequest(
        "${EndPoint.getAllRecentTripsUrl}/$clientId",
        body: data,
      );
      if (response != null && response['success'] == true) {
        final tripId = response['id'];
        if (tripId != null) {
          GetStorage().write(LocalStorageKeyStrings.tripsId, tripId);
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> endTrip({
    required Map<String, dynamic> data,
    required String clientId,
    required String tripId,
  }) async {
    try {
      final response = await _service.putRequest(
        "${EndPoint.getAllRecentTripsUrl}/$clientId/trip/$tripId",
        body: data,
      );
      if (response != null && response['success'] == true) {
        GetStorage().remove(LocalStorageKeyStrings.tripsId);
        GetStorage().remove(LocalStorageKeyStrings.tripType);
        GetStorage().remove(LocalStorageKeyStrings.currentRouteStopIndex);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

    @override
    Future<bool> updateActiveTripLocation({required Map<String, dynamic> data, required String clientId,required String tripId}) async {
      try {
        await _service.postRequest("${EndPoint.updateActiveTripLocationUrl}$clientId/trip/$tripId", body: data);
        return true;
      } catch (e) {
        return false;
      }
    }

  @override
  Future<GetNextStopModel?> getNextStop({
    required String clientId,
    required String routeId,
    required String type,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getNextStopUrl}/$clientId/route/$routeId",
        queryParameters: {"type": type},
      );
      return GetNextStopModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<RouteResponseModel?> getDriverRoutes({
    required Map<String, dynamic> data,
    String? clientId,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getAllRouteUrl}/$clientId",
        queryParameters: data,
      );
      return RouteResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<GetTripStaticsticsModel?> getStaticstics({
    String? clientId,
    String? routeId,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getStaticsticsUrl}/$clientId/route/$routeId/statistics",
      );
      return GetTripStaticsticsModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<CurrentTripResponseModel?> getCurrentTripData({
    String? clientId,
    String? tripId,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getAllRecentTripsUrl}/$clientId/trip/$tripId",
      );
      return CurrentTripResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }
  
  @override
  Future<TripParticepentsModule?> getTripParticepents({String? clientId, String? tripId}) async{
    try {
      final response = await _service.getRequest(
        "${EndPoint.onboardTripStatusParticipents}/$clientId/trip/$tripId",
      );
      return TripParticepentsModule.fromJson(response);
    } catch (e) {
      return null;
    }
  }
}
