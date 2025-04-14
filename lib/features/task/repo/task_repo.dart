
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/task_details_model.dart';

class TaskRepo {
  static final _instance = TaskRepo._internal();
  TaskRepo._internal();
  factory TaskRepo() {
    return _instance;
  }

 final NetworkService _service = getIt<NetworkService>();

  Future<TaskDetailsModel?> getTaskData(
      {required Map<String, dynamic> data}) async {
    try {
      TaskDetailsModel? taskResponseData;
      final response = await _service.getRequest(EndPoint.taskDetailsUrl,
          queryParameters: data,);
      taskResponseData = TaskDetailsModel.fromJson(response);
      return taskResponseData;
    } catch (e) {
      return null;
    }
  }

  // Future<GetManagerResponseModel?> getManagerResponse() async {
  //   try {
  //     String? clientId =
  //         GetStorage().read(LocalStorageKeyStrings.clientId.toString());
  //     GetManagerResponseModel? getManagerResponseData;
  //     final response = await _service.getRequest(
  //       "${EndPoint.getManagerResponseUrl}$clientId",
  //     );
  //     getManagerResponseData = GetManagerResponseModel.fromJson(response);
  //     return getManagerResponseData;
  //   } catch (e) {
  //     return null;
  //   }
  // }
}
