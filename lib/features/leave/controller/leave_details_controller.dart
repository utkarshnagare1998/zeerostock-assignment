import 'package:get/get.dart';
import 'package:office_book_app/features/leave/model/get_leave_request_details_model.dart';
import 'package:office_book_app/features/leave/repo/leave_repo.dart';
import 'package:office_book_app/features/regulation_request/model/leave_work_flow_model.dart';
import 'package:office_book_app/features/regulation_request/repo/regulation_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/logger_service.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/widgets/workflow/workflow_custom_widget.dart';

class LeaveDetailsController extends GetxController {
  final String leaveId;
  LeaveDetailsController(this.leaveId);

  final LeaveRepo _leaveRepo = LeaveRepo();
  final RegulationRepo _regulationRepo = RegulationRepo();

  bool isLoading = true;
  String? errorMessage;
  LeaveRequest? leaveRequest;
  List<WorkflowLevel> workflowLevels = [];

  @override
  void onInit() {
    super.onInit();
    fetchLeaveDetails();
  }

  Future<void> fetchLeaveDetails() async {
    try {
      isLoading = true;
      errorMessage = null;
      update();

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
      await _fetchLeaveRequest(clientId);
       await fetchWorkflowData(clientId, leaveId, userId);


      if (leaveRequest == null) {
          errorMessage = "Failed to load leave details.";
      }
      
    } catch (e) {
      LoggerService.log("Error fetching leave details: $e");
      errorMessage = "An error occurred while loading details.";
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> _fetchLeaveRequest(String clientId) async {
      try {
        final leaveResult = await _leaveRepo.fetchLeaveDetails(
            leaveId: leaveId,
            clientId: clientId,
        );
        if (leaveResult != null && leaveResult.leaveRequest != null) {
            leaveRequest = leaveResult.leaveRequest;
        }
      } catch (e) {
          LoggerService.log("Error fetching leave request: $e");
      }
  }

  Future<void> fetchWorkflowData(String clientId, String triggerId, String userId) async {
    try {
      final result = await _regulationRepo.getWorkflowDetails(
        clientId: clientId,
        triggerId: triggerId,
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
      workflowLevels = [];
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
