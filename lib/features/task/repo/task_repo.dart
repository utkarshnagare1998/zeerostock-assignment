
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

  NetworkService _service = getIt<NetworkService>();
  
  Future<TaskDetailsModel?> getTaskData(
      {required Map<String, dynamic> data}) async {
    try {
      TaskDetailsModel? taskResponseData;
      final response = await _service.getRequest(EndPoint.taskDetailsUrl,
          queryParameters: data, baseUrl: EndPoint.appBaseUrl);
      taskResponseData = TaskDetailsModel.fromJson(response);
      print("Task Response Data: $taskResponseData");
      return taskResponseData;
    } catch (e) {
      return null;
    }
  }
}
