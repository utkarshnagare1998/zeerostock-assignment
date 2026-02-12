
import 'package:office_book_app/features/fees/model/fees_details_total_count_model.dart';
import 'package:office_book_app/utils/dependency_locator.dart';
import 'package:office_book_app/utils/networks/end_point.dart';
import 'package:office_book_app/utils/networks/network_service.dart';

class AcadamicFeesRepo {
  static final _instance = AcadamicFeesRepo._internal();
  AcadamicFeesRepo._internal();
  factory AcadamicFeesRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

 
  Future<FeesDetailsTotalResponceModel?> getFeesTotalDetails({required String? clientId, String? addmitionId, String? academicSessionId}) async {
    try {
       Map<String,dynamic> queryParameters = {};
        if(academicSessionId!=null && academicSessionId.isNotEmpty){
          queryParameters["academic_session_id"] = academicSessionId;
        }
      final response = await _service.getRequest("${EndPoint.getFeesTotalDetailsUrl}$clientId/admission/$addmitionId/fees/summary",queryParameters: queryParameters);
      if (response != null && response["success"] == true) {
        return FeesDetailsTotalResponceModel.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<FeesDetailsTotalResponceModel?> getPendingFeesSummary({required String clientId, required String admissionId}) async {
    try {
      final response = await _service.getRequest("${EndPoint.getFeesTotalDetailsUrl}$clientId/admission/$admissionId/fees/summary");
      if (response != null && response["success"] == true) {
        return FeesDetailsTotalResponceModel.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }

}
