import 'dart:async';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/regulation_request_response_model.dart';
import '../repo/regulation_repo.dart';

class RegulationController extends GetxController {
  // widget rebuild key - USE SINGLE KEY FOR CONSISTENCY
  final String uiUpdate = 'regulationUpdate';

  bool isLoading = true;

  @override
  void onInit() {
    super.onInit();
  }

  final RegulationRepo regulationRepo = RegulationRepo();
  RegulationRequestResponseModel? _requestResponseModelData;

  RegulationRequestResponseModel? get regulationResponseData =>
      _requestResponseModelData;

  Future getAllRegulizationRequest() async {
    try {
      isLoading = true;
      update([uiUpdate]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {"client_id": clientId};
      
      _requestResponseModelData =
          await regulationRepo.getAllRegulizationRequests(data: data);
      
      isLoading = false;
      update([uiUpdate]); 
      
    } catch (e) {
      isLoading = false; 
      update([uiUpdate]);
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    }
  }

  // Add approve leave functionality
  Future<void> updateRegulizationRequest(String? regulizationId, String status,
      {String? reason}) async {
    if (regulizationId == null) {
      ToastServices.error("Error", "Regularization ID is missing");
      return;
    }
    
    try {
      showLoadingDialog();
      
      Map<String, dynamic> data = {"status": status};
      if (reason != null && reason.isNotEmpty) {
        data["reason"] = reason;
      }
      
      final response = await regulationRepo.updateRegulizationRequest(
          data: data, regulizationId: regulizationId.toString());
          
      if (response) {
        await getAllRegulizationRequest();
        ToastServices.success(
            "Success", "Regularization request $status successfully");
      } else {
        ToastServices.error("Error", "Failed to $status regularization request");
      }
      
    } catch (e) {
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    } finally {
      hideLoadingDialog();
    }
  }
}