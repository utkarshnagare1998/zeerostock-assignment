import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../model/leave_work_flow_model.dart';
import '../repo/regulation_repo.dart';
import '../../leave/repo/leave_repo.dart';

class LeaveWorkflowController extends GetxController {
  final RegulationRepo _repo = RegulationRepo();
  final LeaveRepo _leaveRepo = LeaveRepo();

  static const String shiftUpdate = 'shiftUpdate';

  bool isLoading = false;
  LeaveWorkFlowModel? workflowData;
  List<Level> levels = [];
  String? errorMessage;

  String? currentTriggerId;
  String? shiftName;

  Set<int> expandedLevels = {};
  bool isReasonExpanded = false;

  void toggleLevelExpand(int index) {
    if (expandedLevels.contains(index)) {
      expandedLevels.remove(index);
    } else {
      expandedLevels.add(index);
    }
    update();
  }

  void toggleReasonExpand() {
    isReasonExpanded = !isReasonExpanded;
    update([shiftUpdate]); 
  }

  Future<void> fetchLeaveDetails(String leaveId) async {
    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
      if (clientId.isEmpty) return;
      final result = await _leaveRepo.fetchLeaveDetails(
        leaveId: leaveId,
        clientId: clientId,
      );
      final fetchedShift = result?.leaveRequest?.shift.shiftType;
      if (fetchedShift != null && fetchedShift.isNotEmpty) {
        shiftName = fetchedShift;
        update([shiftUpdate]);
      }
    } catch (e) {
    }
  }

  Future<void> fetchWorkflowDetails(String triggerId) async {
    currentTriggerId = triggerId; 
    isLoading = true;
    errorMessage = null;
    update();

    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
      
      if (clientId.isEmpty) {
        errorMessage = "Client ID not found. Please relogin.";
        return;
      }

      final response = await _repo.getWorkflowDetails(
        clientId: clientId,
        triggerId: triggerId,
      );

      if (response != null && response.success == true) {
        workflowData = response;
        if (response.data != null && response.data!.isNotEmpty) {
           levels = response.data!.first.levels ?? [];
           // Sort levels by placement order if needed
           levels.sort((a, b) => (a.placementOrder ?? 0).compareTo(b.placementOrder ?? 0));
           
           _autoExpandPendingLevel();
        } else {
           levels = []; // No levels found but success is true
           // errorMessage = "No workflow levels found for this request.";
        }
      } else {
        errorMessage = response?.message ?? "Failed to load workflow details (Unknown error).";
      }
    } catch (e, stackTrace) {
      print("Error fetching workflow: $e\n$stackTrace");
      errorMessage = "An error occurred: $e";
    } finally {
      isLoading = false;
      update();
    }
  }

  void _autoExpandPendingLevel() {
    int currentPendingIndex = -1;
    for (int i = 0; i < levels.length; i++) {
      final l = levels[i];
      final status = l.status?.toLowerCase() ?? '';
      final approvers = l.approvers ?? [];
      
      final bool isRejected = status == 'rejected' || approvers.any((a) => a.status?.toLowerCase() == 'rejected');
      final bool isCancelled = status == 'cancelled' || approvers.any((a) => a.status?.toLowerCase() == 'cancelled');
      
      if (isRejected || isCancelled) {
         currentPendingIndex = -1; 
         break;
      }

      bool lAllApproved = approvers.isNotEmpty && approvers.every((a) {
        final as = a.status?.toLowerCase() ?? '';
        return as == 'approved' || as == 'completed';
      });

      if (!lAllApproved) {
        currentPendingIndex = i;
        break;
      }
    }

    if (currentPendingIndex != -1) {
      expandedLevels.clear();
      expandedLevels.add(currentPendingIndex);
    }
  }

  bool isLevelActive(Level level) {

    return (level.status?.toLowerCase() == 'pending');
  }

  // Helper to get status color
  String getStatusDisplay(String? status) {
    if (status == null) return "Unknown";
    switch (status.toLowerCase()) {
      case 'approved': return "Approved";
      case 'rejected': return "Rejected";
      case 'pending': return "Pending";
      case 'not_started': return "Not Started";
      case 'cancelled': return "Cancelled";
      default: return status;
    }
  }
  Future<void> takeAction({
    required Level level,
    required String status, 
    String? reason,
    String? approverId,
  }) async {
    String? finalApproverId = approverId;
    
    if (finalApproverId == null && level.approvers != null) {
      for (var approver in level.approvers!) {
        if (approver.canApprove == true) {
            finalApproverId = approver.id;
            break;
        }
      }
    }

    if (finalApproverId == null) {
      Get.snackbar("Error", "No valid approver found for this level.");
      return;
    }

    isLoading = true;
    update();

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
    if (clientId.isEmpty) {
        isLoading = false;
        update();
        Get.snackbar("Error", "Client ID missing.");
        return; 
    }

    final success = await _repo.updateWorkflowApproverStatus(
      clientId: clientId, 
      approverId: finalApproverId, 
      status: status,
      reason: reason,
    );

    if (success) {
      Get.snackbar("Success", "Request has been $status successfully.");
      if (currentTriggerId != null) {
          await fetchWorkflowDetails(currentTriggerId!);
      }
    } else {
       Get.snackbar("Error", "Failed to update status.");
    }
    
    isLoading = false;
    update();
  }
}
