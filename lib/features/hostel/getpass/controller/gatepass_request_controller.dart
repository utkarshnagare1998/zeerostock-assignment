import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';

import '../model/getepass_reqeust_response.dart';
import '../repo/gatepass_repo.dart';

class GatepassRequestController extends GetxController {
  // Widget key for GetBuilder
  String gatepassRequestWidgetKey = 'gatepass_request_widget';

  // Loading state
  bool isLoading = false;

  // Response data
  GatepassRequestResponse? gatepassRequestResponse;

  @override
  void onInit() {
    super.onInit();
    getAllGatepassRequest();
  }

  final GatepassRepo _gatepassRepo = GatepassRepo();

  /// Fetch all gatepass requests
  Future<void> getAllGatepassRequest() async {
    try {
      isLoading = true;
      update([gatepassRequestWidgetKey]);

      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      gatepassRequestResponse =
          await _gatepassRepo.getAllGatepassesReqeust(clientId: clientId);
      ;
      isLoading = false;
      update([gatepassRequestWidgetKey]);
    } catch (e) {
      isLoading = false;
      update([gatepassRequestWidgetKey]);
      ToastServices.error('Error', 'Failed to fetch gatepass requests: $e');
    }
  }

  /// Approve or reject gatepass request
  Future<void> approveGatepass(String? gatepassId, String action,
      {String? reason}) async {
    if (gatepassId == null) return;
    try {
      showLoadingDialog();
      Map<String, dynamic> data = {"action": action};
      if (reason != null && reason.isNotEmpty) {
        data["reason"] = reason;
      }
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      await _gatepassRepo.approveRejectGatepass(
          clientId: clientId, data: data, gatepassId: gatepassId);
      ToastServices.success(
        'Success',
        'Gatepass ${action == "approved" ? "approved" : "rejected"} successfully',
      );
      await getAllGatepassRequest();
      hideLoadingDialog();
    } catch (e) {
      hideLoadingDialog();
      ToastServices.error('Error', 'Failed to $action gatepass: $e');
    }
  }
}
