import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/asset_managment/controller/assets_requiest_controller.dart';
import 'package:office_book_app/features/asset_managment/model/assets_approved_requiest_model.dart';
import 'package:office_book_app/features/asset_managment/repo/allocate_assets_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';

class AddAllocationController extends GetxController {
  final AssetsController assetsController = Get.find<AssetsController>();
  // Widget Key
  final String assetWidgetKey = "assetWidgetKey";
  final String assetKey = "assetKey";
  final String applyButtonKey = "applyButtonKey";
  final String createAllocatedKey = 'createAllocatedKey';

  final TextEditingController userNameController = TextEditingController();
  final TextEditingController assetNameController = TextEditingController();
  final TextEditingController assignDateController = TextEditingController();
  final TextEditingController returnDateController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  String? selectAsset;
  String? memberName;
  String? assetType;
  bool isActive = true;
  String? assetCalegoryId;
  bool isCreating = false;
  bool formSubmitted = false;
  String? userId;
  String? assetRequestId;

  DateTime? selectedAssignDate;
  DateTime? selectedReturnDate;

  Map<String, String> assetIdByName = {};

  final IAllocateAssetsRepo _allocateAssetsRepo = AllocateAssetsRepo();

  void setReturnDate(DateTime date) {
    selectedReturnDate = date;
    returnDateController.text = formatDate(date);
    update([assetKey]);
  }

  String formatDate(DateTime date) {
    return DateFormat('dd-MM-yyyy').format(date);
  }

  void setAssignedDate(DateTime date) {
    selectedAssignDate = date;
    assignDateController.text = formatDate(date);
    if (selectedReturnDate != null && selectedReturnDate!.isBefore(date)) {
      selectedReturnDate = null;
      returnDateController.clear();
    }
    update([assetKey]);
  }

  void allocationActive(bool value) {
    isActive = value;
    update([assetKey]);
  }

  @override
  void onInit() {
    allocateAssetSerialNo();
    super.onInit();
  }

  @override
  void dispose() {
    userNameController.dispose();
    assetNameController.dispose();
    assignDateController.dispose();
    returnDateController.dispose();
    notesController.dispose();
    super.dispose();
  }

  void initData(
      {String? memberName, String? assetType, String? assetRequestId}) {
    this.memberName = memberName;
    this.assetType = assetType;
    this.assetRequestId = assetRequestId;

    if (memberName != null) {
      userNameController.text = memberName;
    }
    if (assetType != null) {
      assetNameController.text = assetType;
    }
  }

  List<Map<String, String>> assetDropdownItems = [];

  Future<void> allocateAssetSerialNo({
    String? assetCategoryId,
    String? status,
    bool? isActive,
  }) async {
    try {
      final payload = <String, dynamic>{
        if (assetCategoryId != null && assetCategoryId.isNotEmpty)
          'asset_category_id': assetCategoryId,
        'is_active': isActive ?? true,
        'status': status ?? "available",
      };

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      final response = await _allocateAssetsRepo.assetAllocate(
        clientId: clientId,
        data: payload,
      );

      assetDropdownItems.clear();

      if (response.isNotEmpty) {
        for (var asset in response) {
          if (assetCategoryId != null &&
              asset['asset_category_id'] != assetCategoryId) {
            continue;
          }

          final id = asset['id']?.toString() ?? "";
          final uniqueIdentifier = asset['unique_identifier']?.toString() ?? "";
          final categoryId = asset['asset_category_id']?.toString() ?? "";
          final assetName = asset['asset_name']?.toString() ?? "";
          final assetRequestId = asset['asset_request_id']?.toString() ?? "";

          if (uniqueIdentifier.isNotEmpty) {
            assetDropdownItems.add({
              "id": id,
              "name": uniqueIdentifier,
              "categoryId": categoryId,
              "assetName": assetName,
              "assetRequestId": assetRequestId,
            });
          }
        }
      }

      update([assetWidgetKey]);
    } catch (e) {
      ToastServices.error('Error', 'Failed to load assets');
    }
  }

  Request? request;

  Future<void> assignAllocationRequest() async {
    try {
      if (selectAsset == null) {
        ToastServices.error('Error', 'Please select an asset');
        return;
      }
      if (selectedAssignDate == null) {
        ToastServices.error('Error', 'Please select assign date');
        return;
      }

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
      if (clientId == null) {
        ToastServices.error('Error', 'Client ID not found');
        return;
      }

      showLoadingDialog();
      isCreating = true;
      update([applyButtonKey]);

      final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');

      final selectedAssetData = assetDropdownItems.firstWhere(
        (asset) => asset['id'] == selectAsset,
        orElse: () => {},
      );

      if (selectedAssetData.isEmpty) {
        ToastServices.error('Error', 'Invalid asset selection');
        return;
      }

      final Map<String, dynamic> assignAllocationData = {
        "asset_category_id": selectedAssetData['categoryId'],
        "asset_id": selectedAssetData['id'],
        "asset_request_id": assetRequestId,
        "assigned_date": dateFormatter.format(selectedAssignDate!),
        "client_id": clientId,
        "is_active": isActive,
        "notes": notesController.text.trim().isEmpty
            ? null
            : notesController.text.trim(),
        "return_date": selectedReturnDate != null
            ? dateFormatter.format(selectedReturnDate!)
            : null,
        "user_id": userId,
      };

      LoggerService.log("Payload Data: $assignAllocationData");
      print("Payload Dataaa: $assignAllocationData");

      final response = await _allocateAssetsRepo.assignAsset(
        clientId: clientId,
        data: assignAllocationData,
      );

      if (response) {
        ToastServices.success('Success', "Asset assigned to user successfully");
        await assetsController.getAllRequiest();
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        await assetsController.getApprovedRequiest();
        clearData();
      } else {
        ToastServices.error('Error', 'Failed to assign asset');
      }
    } catch (e) {
      isCreating = false;
      update([applyButtonKey]);
      ToastServices.error('Error', 'Failed to assign asset: $e');
    } finally {
      hideLoadingDialog();
      isCreating = false;
      update([applyButtonKey]);
    }
  }

  void clearData() {
    isActive = true;
    assignDateController.clear();
    returnDateController.clear();
    selectedAssignDate = null;
    selectedReturnDate = null;
    notesController.clear();
    selectAsset = null;
  }
}
