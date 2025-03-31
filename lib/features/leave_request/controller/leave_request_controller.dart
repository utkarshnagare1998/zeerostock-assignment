import 'dart:async';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/leave_approve_reject_model.dart';
import '../repo/leave_request_repo.dart';

class LeaveRequestController extends GetxController {
  // widget rebuild key
  final String leaveRequestShimmerKey = 'leaveRequestShimmerKey';
  final String leaveRequestWidgetKey = 'leaveRequestWidgetKey';

  bool isLoading = true;

  @override
  void onInit() {
    getAllLeaveRequest();
    super.onInit();
    Timer(const Duration(seconds: 2), () {
      isLoading = false;
      update([leaveRequestShimmerKey]);
    });
  }

  final LeaveRequestRepo leaveRequestRepo = LeaveRequestRepo();
  LeaveApproveRejectModel? _leaveRequestResponse;

  LeaveApproveRejectModel? get leaveRequestResponse => _leaveRequestResponse;

  Future getAllLeaveRequest() async {
    try {
      isLoading = true;
      update([leaveRequestWidgetKey]);
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {"client_id": clientId};
      _leaveRequestResponse =
          await leaveRequestRepo.getLeaveRequestData(data: data);
      isLoading = false;
      update([leaveRequestWidgetKey]);
    } catch (e) {
      ToastServices.error(
          "Error", "Somethings Went's Wrong Please Try After Some time !");
    }
  }

  // Add approve leave functionality
  Future<void> approveLeave(String? leaveId, String status,
      {String? reason}) async {
    if (leaveId == null) {
      ToastServices.error("Error", "Leave ID is missing");
      return;
    }
    try {
      showLoadingDialog();
      update([leaveRequestWidgetKey]);
      Map<String, dynamic> data = {"status": status};
      if (reason != null && reason.isNotEmpty) {
        data["reason"] = reason;
      }
      final response = await leaveRequestRepo.updateLeaveStatus(
          data: data, clientId: leaveId.toString());
      if (response == true) {
        await getAllLeaveRequest();
        ToastServices.success("Success", "Leave request $status successfully");
      } else {
        ToastServices.error("Error", "Failed to $status leave");
      }
    } catch (e) {
      isLoading = false;
      update([leaveRequestWidgetKey]);
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    } finally {
      hideLoadingDialog();
    }
  }
}
