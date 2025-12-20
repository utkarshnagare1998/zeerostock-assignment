import 'package:dio/dio.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';

abstract class ICompOffRepo {
  Future<bool> applyCompOff({required Map<String, dynamic> data , required String clientId});
  Future<bool> updateCompOffRequest({
    required Map<String, dynamic> data,
    required String clientId,
    required List<String> ids,
  });
}

class CompOffRepo implements ICompOffRepo {
  static final CompOffRepo _instance = CompOffRepo._internal();
  CompOffRepo._internal();
  factory CompOffRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<bool> applyCompOff({required Map<String, dynamic> data,required String clientId}) async {
    try {
      await _service.postRequest("${EndPoint.compOffUrl}/client/$clientId", body: data);
      return true;
    } on DioException catch (e) {
      rethrow;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> updateCompOffRequest({
    required Map<String, dynamic> data,
    required String clientId,
    required List<String> ids,
  }) async {
    try {
      await _service.putRequest(
        "${EndPoint.compOffApproveRejectUrl}$clientId/approve",
        body: {
          "ids": ids,
          "status": data["status"],
        },
      );
      return true;
    } on DioException catch (e) {
      rethrow;
    } catch (_) {
      return false;
    }
  }
}


