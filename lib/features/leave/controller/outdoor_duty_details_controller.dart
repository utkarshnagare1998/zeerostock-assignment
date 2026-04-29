import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart' hide Data;
import '../model/get_cancel_outdoor_requests_model.dart';
import '../repo/leave_repo.dart';
import '../../regulation_request/model/leave_work_flow_model.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/widgets/workflow/workflow_custom_widget.dart';

class OutdoorDutyDetailsController extends GetxController {
  final String requestId;
  OutdoorDutyDetailsController(this.requestId);

  final LeaveRepo _leaveRepo = LeaveRepo();

  bool isLoading = true;
  String? errorMessage;
  Data? outdoorDutyRequest;
  List<WorkflowLevel> workflowLevels = [];

  @override
  void onInit() {
    super.onInit();
    fetchOutdoorDutyDetails();
  }

  Future<void> fetchOutdoorDutyDetails() async {
    try {
      isLoading = true;
      errorMessage = null;
      update();

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();

      final detailsResult = await _leaveRepo.getOutdoorDutyDetails(
        clientId: clientId,
        requestId: requestId,
      );

      if (detailsResult != null && detailsResult.data != null) {
        outdoorDutyRequest = detailsResult.data;
      }

      await _fetchWorkflowData(clientId, requestId, userId);

      if (outdoorDutyRequest == null) {
        errorMessage = "Failed to load outdoor duty details.";
      }
    } catch (e) {
      LoggerService.error("Error fetching outdoor duty details: $e");
      errorMessage = "An error occurred while loading details.";
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> _fetchWorkflowData(String clientId, String triggerId, String userId) async {
    try {
      final response = await _leaveRepo.getOutdoorDutyWorkflow(
        clientId: clientId,
        triggerId: triggerId,
      );

      if (response != null && response is Map<String, dynamic>) {
        final result = LeaveWorkFlowModel.fromJson(response);
        if (result.success == true && result.data != null && result.data!.isNotEmpty) {
          final levels = result.data!.first.levels;
          if (levels != null) {
            workflowLevels = levels.map((level) {
              return WorkflowLevel(
                id: level.id ?? '',
                placementOrder: level.placementOrder ?? 0,
                roleName: level.recipientType?.name,
                status: level.status ?? '',
                approvers: (level.approvers ?? []).map((approver) {
                  String? approverUserId = _getApproverUserId(approver);
                  return WorkflowApprover(
                    id: approver.id ?? '',
                    firstName: approver.levelApprover?.approverUser?.firstName ?? '',
                    lastName: approver.levelApprover?.approverUser?.lastName ?? '',
                    recipientType: level.recipientType?.name,
                    status: approver.status ?? '',
                    canApprove: approver.canApprove ?? false,
                    reason: approver.reason?.toString(),
                    updatedAt: approver.updatedAt,
                    approvedByFirstName: approver.approvedBy?.firstName,
                    approvedByLastName: approver.approvedBy?.lastName,
                    currentUserId: userId,
                    userId: approverUserId,
                  );
                }).toList(),
              );
            }).toList();
            workflowLevels.sort((a, b) => a.placementOrder.compareTo(b.placementOrder));
          }
        }
      }
    } catch (e) {
      LoggerService.error("Error fetching outdoor duty workflow: $e");
    }
  }

  String? _getApproverUserId(Approver approver) {
    if (approver.approvedBy?.id?.isNotEmpty == true) {
      return approver.approvedBy!.id;
    }
    if (approver.userId?.isNotEmpty == true) {
      return approver.userId;
    }
    if (approver.levelApprover?.approverUser?.id?.isNotEmpty == true) {
      return approver.levelApprover!.approverUser!.id;
    }
    if (approver.levelApprover?.value?.isNotEmpty == true) {
      return approver.levelApprover!.value;
    }
    return null;
  }
}
