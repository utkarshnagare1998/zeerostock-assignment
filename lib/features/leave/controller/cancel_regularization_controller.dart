import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/leave/controller/leave_controller.dart';
import 'package:office_book_app/features/leave/model/regularization_response_model.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';

class CancelRegularizationController extends GetxController {
  static const String cancelReasonWidgetKey = 'cancelReasonWidgetKey';
  
  final TextEditingController cancelReasonController = TextEditingController();
  String? cancelReasonError;
  
  @override
  void onInit() {
    super.onInit();
    cancelReasonController.addListener(_onReasonChanged);
  }

  @override
  void onClose() {
    cancelReasonController.removeListener(_onReasonChanged);
    cancelReasonController.dispose();
    super.onClose();
  }

  void _onReasonChanged() {
    if (cancelReasonError != null && cancelReasonController.text.trim().isNotEmpty) {
      cancelReasonError = null;
      update([cancelReasonWidgetKey]);
    }
  }

  void resetForm() {
    cancelReasonController.clear();
    cancelReasonError = null;
    update([cancelReasonWidgetKey]);
  }

  String getUserFullName() {
    try {
      final storage = GetStorage();
      final userName = storage.read(LocalStorageKeyStrings.userName.toString());
      if (userName != null && userName.toString().isNotEmpty) {
        String name = userName.toString();
        return name
            .split(' ')
            .map((word) => word.isNotEmpty
                ? word[0].toUpperCase() + word.substring(1).toLowerCase()
                : '')
            .join(' ');
      }
    } catch (e) {
      return 'User';
    }
    return 'User';
  }

  bool _validateForm() {
    if (cancelReasonController.text.trim().isEmpty) {
      cancelReasonError = 'Please enter cancel reason';
      update([cancelReasonWidgetKey]);
      return false;
    }
    return true;
  }

  Future<void> cancelRegularization(
    RegularizationData regularizationData,
    BuildContext context,
  ) async {
    if (!_validateForm()) return;

    try {
      showLoadingDialog();
      final leaveController = Get.find<LeaveController>();

      final payload = {
        "ids": [regularizationData.id],
        "status": "cancelled",
        "cancel_reason": cancelReasonController.text.trim(),
      };

      final success = await leaveController.cancelRegularization(data: payload);

      hideLoadingDialog();

      if (success) {
        ToastServices.success("Success", "Regularization cancelled successfully");
        resetForm();
        if (context.mounted) {
          Navigator.of(context).pop();
        }
        await leaveController.refreshRegularizationData();
      } else {
        ToastServices.error("Error", "Failed to cancel regularization");
      }
    } catch (e) {
      hideLoadingDialog();
      ToastServices.error("Error", "Failed to cancel regularization: $e");
    }
  }

  void closeBottomsheet(BuildContext context) {
    resetForm();
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }
}
