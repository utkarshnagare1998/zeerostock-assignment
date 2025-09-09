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

  DateTime selectedDate = DateTime.now();
  final TextEditingController reasonController = TextEditingController();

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
    if (reasonController.text.trim().isEmpty) {
      ToastServices.error('Error', 'Please enter reason');
      return false;
    }
    if ((managerId ?? '').isEmpty) {
      ToastServices.error('Error', 'Manager not assigned');
      return false;
    }
    return true;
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


