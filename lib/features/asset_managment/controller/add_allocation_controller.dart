import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/asset_managment/repo/asset_managment_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

class AddAllocationController extends GetxController {
  // Widget Key
  final String assetWidgetKey = "assetWidgetKey";

  final TextEditingController userNameController = TextEditingController();
  final TextEditingController assetNameController = TextEditingController();

  String? selectAsset;
  String? memberName;
  String? assetType;
  Map<String, String> assetIdByName = {};

List<Map<String, String>> get assetDropdownItems =>
    assetIdByName.entries
        .map((e) => {"id": e.key, "name": e.value})
        .toList();


  final IAssetRepo _assetRepo = AssetRepo();

  @override
  void dispose() {
    userNameController.clear();
    assetNameController.clear();
    super.dispose();
  }

  void initData({String? memberName, String? assetType}) {
    this.memberName = memberName;
    this.assetType = assetType;

    if (memberName != null) {
      userNameController.text = memberName;
    }
    if (assetType != null) {
      assetNameController.text = assetType;
    }
  }

  Future<void> getAssets({
    String? assetCategoryId,
    bool? isActive,
    String? status,
  }) async {
    final data = {
      "asset_category_id": assetCategoryId,
      "is_active": isActive,
      "status": status
    };
    String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

    final assets = await _assetRepo.fetchAssets(data, clientId);

    assetIdByName.clear();
    assetDropdownItems.clear();

    for (var asset in assets) {
    final id = asset['id']?.toString() ?? '';
    final serial = asset['serial_number'] ?? '';
    final name = asset['name'] ?? '';
    final display = "$serial - $name";

    assetIdByName[id] = display;
   
  }
    update([assetWidgetKey]);
  }
}