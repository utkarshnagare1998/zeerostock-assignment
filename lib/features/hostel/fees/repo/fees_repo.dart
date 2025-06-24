
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/hostel/fees/model/fees_model_int.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/end_point.dart';

import '../../../../utils/dependency_locator.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/networks/network_service.dart';


class HostelFeesRepository {
  static final HostelFeesRepository _instance = HostelFeesRepository._internal();
  factory HostelFeesRepository() => _instance;
  HostelFeesRepository._internal();

  final NetworkService _service = getIt<NetworkService>();

  
  Future<HostelFeeModel?> fetchHostelFees(String acdamicSeationId) async {
    try {
      HostelFeeModel? model;

    
       Map<String,dynamic> queryParams = {
        'client_id': GetStorage().read(LocalStorageKeyStrings.clientId).toString(),
        'addmission_id': GetStorage().read(LocalStorageKeyStrings.admissionId).toString(),
        'academic_session': acdamicSeationId,
      };  
      
      final response = await _service.getRequest(
        EndPoint.getAllHostelFeesUrl, queryParameters: queryParams,  
      );

      LoggerService.info("✅ Hostel Fees API Response: $response");

      model = HostelFeeModel.fromJson(response);
      return model;
    } catch (e) {
      LoggerService.error("❌ Error fetching hostel fees: $e");
      return null;
    }
  }
}
