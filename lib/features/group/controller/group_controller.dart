import 'package:flutter/material.dart';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/group/model/group_reponse_model.dart';
import 'package:office_book_app/features/group/repo/group_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/end_point.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';

class GroupController extends GetxController {
  /// Widget Id
  static const String groupDataWidgetKey = 'groupDataWidgetKey';
  static const String checkApplyScreen = 'checkApplyScreen';

  /// Network Service
  final GroupRepo groupRepo = GroupRepo();

  @override
  void onInit() {
    getAllGroupData();
    super.onInit();
  }

  GroupResponseModel? _groupResopnsedata;
  bool isLoading = false; // Add loading state

  /// Getter for _groupResopnsedata
  GroupResponseModel? get groupDataResponse => _groupResopnsedata;

  Future getAllGroupData() async {
    try {
      isLoading = true;
      update([groupDataWidgetKey]);
      String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());
      _groupResopnsedata = await groupRepo.getGroupData(userId: userId);
      isLoading = false;
      update([groupDataWidgetKey]);
    } catch (e) {
      ToastServices.error(
          "Error ", "Somethings Went's Wrong Please Try Aftersome Time !");
    }
  }

  Future<void> fetchUserRole(String clientId) async {
    await groupRepo.getUserRole(clientId: clientId);
  }

  Future<void> saveFirebaseToken(String token) async {
    Map<String, dynamic> data = {
      "client_id":
          GetStorage().read(LocalStorageKeyStrings.clientId).toString(),
      "userId":
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString(),
      "appId": EndPoint.appId,
      "firebaseToken": token,
    };
    final response = await groupRepo.saveFirebaseToken(data);
    if (response) {
      debugPrint("hellos sucaslkjdfoasfd");
    } else {
      ToastServices.error("error", "Notification Token Is Not Set !");
    }
  }
}
