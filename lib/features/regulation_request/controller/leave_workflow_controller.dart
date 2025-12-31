import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../model/leave_work_flow_model.dart';
import '../repo/regulation_repo.dart';

class LeaveWorkflowController extends GetxController {
  final RegulationRepo _repo = RegulationRepo();
  
  bool isLoading = false;
  LeaveWorkFlowModel? workflowData;
  List<Level> levels = [];
  String? errorMessage;

  String? currentTriggerId;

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
        } else {
           levels = []; // No levels found but success is true
           errorMessage = "No workflow levels found for this request.";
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

  // Helper to determine if a level is active (i.e. currently pending approval)
  bool isLevelActive(Level level) {
    // A level is active if its status is 'pending' (or equivalent)
    // And previous levels are approved (which is implied if this one is pending in a sequential workflow, usually)
    // But we should check the status string from API.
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
  }) async {
    String? approverId;
    if (level.approvers != null) {
      for (var approver in level.approvers!) {
        if (approver.canApprove == true) {
            approverId = approver.id;
            break;
        }
      }
    }

    if (approverId == null) {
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
      approverId: approverId, 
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
