import 'package:get/get.dart';
import 'package:office_book_app/features/regulation_request/repo/regulation_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/logger_service.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/widgets/workflow/workflow_custom_widget.dart';
import 'package:office_book_app/features/regulation_request/model/leave_work_flow_model.dart';
class InvalidAttendanceWorkflowController extends GetxController {
  final String requestId;
  InvalidAttendanceWorkflowController(this.requestId);

  final RegulationRepo _regulationRepo = RegulationRepo();

  bool isLoading = true;
  String? errorMessage;
  List<WorkflowLevel> workflowLevels = [];

  @override
  void onInit() {
    super.onInit();
    fetchWorkflowData();
  }

  Future<void> fetchWorkflowData() async {
    try {
      isLoading = true;
      errorMessage = null;
      update();

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
      
      final result = await _regulationRepo.getWorkflowDetails(
        clientId: clientId,
        triggerId: requestId,
      );

      if (result != null &&
          result.success == true &&
          result.data != null &&
          result.data!.isNotEmpty) {
        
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
                    firstName:
                        approver.levelApprover?.approverUser?.firstName ?? '',
                  lastName: approver.levelApprover?.approverUser?.lastName ?? '',
                    recipientType: level.recipientType?.name,
                    status: approver.status ?? '',
                    canApprove: approver.canApprove ?? false,
                    reason: approver.reason?.toString(),
                    updatedAt: approver.updatedAt,
                    approvedByFirstName: approver.approvedBy?.firstName,
                    approvedByLastName: approver.approvedBy?.lastName,
                    currentUserId: userId,
                    userId: approverUserId);
              }).toList(),
            );
          }).toList();
          workflowLevels.sort((a, b) => a.placementOrder.compareTo(b.placementOrder));
        } else {
          workflowLevels = [];
        }

      } else {
        workflowLevels = [];
      }
    } catch (e) {
      LoggerService.log("Error fetching workflow data: $e");
      errorMessage = "An error occurred while loading workflow.";
      workflowLevels = [];
    } finally {
      isLoading = false;
      update();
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
