import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/recent_trip_model.dart';

class TripRepo {
  static final _instance = TripRepo._internal();
  TripRepo._internal();
  factory TripRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  Future<RecentTripResponseModel?> getRecentTrip(
      {required Map<String, dynamic> data,String? clientId}) async {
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
Future<bool> onboard({required Map<String, dynamic> data,required String clientId}) async {
  try {
    await _service.putRequest("${EndPoint.leaveApproveRejectUrl}/$clientId",body: data);
    return true;
  } catch (e) {
    return false;
  }
}
}
