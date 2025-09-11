import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../repo/comp_off_repo.dart';

class CompOffController extends GetxController {
  final ICompOffRepo _repo = CompOffRepo();

  final String uiKey = 'compOffUi';
  static const String reasonErrorKey = 'reasonError';
  static const String managerErrorKey = 'managerError';

  DateTime selectedDate = DateTime.now();
  final TextEditingController reasonController = TextEditingController();

  String reasonError = '';
  String managerError = '';

  @override
  void onInit() {
    super.onInit();
    resetForm();
  }

  @override
  void onClose() {
    reasonController.dispose();
    super.onClose();
  }

  String? get managerName =>
      GetStorage().read(LocalStorageKeyStrings.searchManagerName);

  String? get managerId =>
      GetStorage().read(LocalStorageKeyStrings.searchManagerId);

  String? get clientId =>
      GetStorage().read(LocalStorageKeyStrings.clientId);

  bool validate() {
    bool isValid = true;
    if (reasonController.text.trim().isEmpty) {
      reasonError = 'Please enter reason';
      isValid = false;
    } else {
      reasonError = '';
    }

    if ((managerId ?? '').isEmpty) {
      managerError = 'Manager not assigned';
      isValid = false;
    } else {
      managerError = '';
    }

    update([reasonErrorKey, managerErrorKey]);
    return isValid;
  }

  void clearReasonError() {
    if (reasonError.isNotEmpty) {
      reasonError = '';
      update([reasonErrorKey]);
    }
  }

  void resetForm() {
    selectedDate = DateTime.now();
    reasonController.clear();
    reasonError = '';
    managerError = '';
    update([uiKey, reasonErrorKey, managerErrorKey]);
  }

  Future<void> submit() async {
    if (!validate()) return;
    final payload = {
      'client_id': clientId,
      'approver_by': [managerId],
      'date': DateFormat('yyyy-MM-dd').format(selectedDate),
      'type': 'comp-off',
      'reason': reasonController.text.trim(),
    };

    showLoadingDialog();
    try {
      final ok = await _repo.applyCompOff(data: payload);
      if (ok) {
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        ToastServices.success('Success', 'Comp Off requested');
      } else {
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        ToastServices.error('Error', 'Failed to submit');
      }
    } on DioException catch (dioError) {
      final data = dioError.response?.data;
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      ToastServices.error(
          'Error', data?['message'] ?? dioError.message ?? 'Failed');
    } catch (_) {
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      ToastServices.error('Error', 'Something went wrong');
    } finally {
      hideLoadingDialog();
    }
  }
}


