import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../model/my_asset_response_model.dart';
import '../repo/asset_managment_repo.dart';

class MyAssetsController extends GetxController {
  
  final IAssetRepo _assetRepo = AssetRepo();

  List<Datum> myAssetsList = [];
  bool isMyAssetsLoading = false;

  String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }
    final TextEditingController searchController = TextEditingController();
  Timer? debounce;


  void onSearchChanged(String query) {
    if (debounce?.isActive ?? false) debounce!.cancel();
    debounce = Timer(const Duration(milliseconds: 500), () {
    myAssetList(query: query);
    });
  }

  Future<void> myAssetList({String? query}) async {
    try {
      isMyAssetsLoading = true;
      update(['myAssetsKey']);
      
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      if (userId == null) {
        ToastServices.error("Error", "User ID not found");
        return;
      }

      final response = await _assetRepo.myAssetList(
        clientId: clientId,
        page: 1,
        limit: 100,
        userId: userId,
        status: 'allocated', 
        search: query,
      );

      if (response != null) {
        myAssetsList = response.data;
      } else {
        myAssetsList = [];
      }
    } catch (e) {
      LoggerService.error("Error fetching my assets: $e");
      myAssetsList = [];
    } finally {
      isMyAssetsLoading = false;
      update(['myAssetsKey']);
    }
  }
}
