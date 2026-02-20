import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../model/employee_pip_model.dart';
import '../repo/employee_pip_repo.dart';

class PipController extends GetxController {
  final String assetWidgetKey = "assetWidgetKey";
  final EmployeePipRepo _repo = EmployeePipRepo();
  final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

  List<Pip> pipList = [];
  String? errorMessage;

  bool isLoading = false;

  bool get hasValidClientId => clientId != null && clientId!.isNotEmpty;
  bool get hasInvalidClientId => !hasValidClientId;
  bool get hasErrorState => errorMessage != null && pipList.isEmpty;
  bool get hasEmptyState => pipList.isEmpty;
  
  String get resolvedErrorMessage => errorMessage ?? "";

  void initializeScreenData() {
    if (hasValidClientId) {
      fetchPip(clientId: clientId!);
    }
  }

  Future<void> onRefreshRequested() async {
    if (hasValidClientId) {
      await refreshData(clientId!);
    }
  }

  Future<void> fetchPip({required String clientId}) async {
    isLoading = true;
    errorMessage = null;
    update([assetWidgetKey]);

    final response = await _repo.getAllPip(
      clientId: clientId,
    );

    if (response != null && response.success) {
      pipList = response.pip;
      errorMessage = null;
    } else {
      pipList = [];
      errorMessage =
          response?.message.isNotEmpty == true ? response!.message : null;
    }

    isLoading = false;
    update([assetWidgetKey]);
  }

  Future<void> refreshData(String clientId) async {
    await fetchPip(clientId: clientId);
  }
}
