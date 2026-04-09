
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/asset_allocation_response_model.dart';
import '../repo/asset_managment_repo.dart';
import '../repo/manager_action_repo.dart';
import 'new_assets_controller.dart';

class ReturnManagerActionController extends GetxController {
  final String returnManagerActionKey = 'return_manager_action_key';

  final IManagerActionRepo _managerActionRepo = ManagerActionRepo();
  final IAssetRepo _assetRepo = AssetRepo();
  final NewAssetsController newAssetsController = Get.find<NewAssetsController>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController reasonController = TextEditingController();
  final TextEditingController assetConditionController = TextEditingController();

  List<String?> selectedAssetIds = [null];
  
  bool isSaving = false;
  bool isLoadingReturnData = false;
  String? requestId;
  String? returnRequestStatus; 
  bool hasExistingData = false;
  bool _isInitializing = false; 

  AssetAllocationResponseModel? assetAllocationResponseModel;
  List<Map<String, dynamic>> uniqueIdentifierDropdownItems = [];
  bool isLoadingUniqueIdentifiers = false;

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    reasonController.dispose();
    assetConditionController.dispose();
    super.onClose();
  }

  void initializeData(String requestId) async {
    if (_isInitializing && this.requestId == requestId) {
      return;
    }
    

    
    if (this.requestId != requestId) {
      clearData();
    }
    this.requestId = requestId;
    
    _isInitializing = true;
    isLoadingReturnData = true;
    update([returnManagerActionKey]);

    try {
      final requestDetails = newAssetsController.selectedAssetDetails;
      final requestStatus = requestDetails?.status.toString().toLowerCase() ?? '';
      
      await loadUniqueIdentifiers();
      
      await loadReturnData(forceReload: true);
      
      
    } catch (e, stackTrace) {
      LoggerService.error('Stack trace: $stackTrace');
    } finally {
      _isInitializing = false;
      isLoadingReturnData = false;
      update([returnManagerActionKey]);
    }
  }
  
  Future<void> loadReturnData({bool forceReload = false}) async {
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null || requestId == null) {
      return;
    }

    if (!forceReload && hasExistingData && this.requestId == requestId) {
      return;
    }

    try {
      final response = await _managerActionRepo.getRepairAssetRequestDetail(
        clientId: clientId,
        requestId: requestId!,
      );

      if (response != null) {
        final detail = response.detail;
        returnRequestStatus = detail.status.toLowerCase().trim();
        hasExistingData = true;
        
        reasonController.text = detail.reason.toString().trim() ;
        assetConditionController.text = detail.condition.trim() ;
        
        
        if (detail.asset.isNotEmpty) {
          selectedAssetIds = detail.asset.map((asset) {
            if (asset is Map) {
              return asset.id.toString() ;
            }
            try {
              return asset.id.toString();
            } catch (e) {
              return '';
            }
          }).where((id) => id.isNotEmpty).toList();

          final Map<String, Map<String, dynamic>> uniqueAssets = {};

          for (var item in uniqueIdentifierDropdownItems) {
            final id = item['id']?.toString();
            if (id != null) {
              uniqueAssets[id] = item;
            }
          }

          for (var asset in detail.asset) {
            final assetId = asset.id.toString();
            String uniqueIdentifier = '';
            String categoryName = asset.categoryName;

            try {
              if (asset.uniqueIdentifier != null &&
                  asset.uniqueIdentifier.toString().isNotEmpty) {
                uniqueIdentifier = asset.uniqueIdentifier.trim();
              } else if (asset.serialNumber != null &&
                  asset.serialNumber.toString().trim().isNotEmpty &&
                  asset.serialNumber.toString().trim() != 'null') {
                uniqueIdentifier = asset.serialNumber.toString().trim();
              } else {
                uniqueIdentifier = assetId;
              }
            } catch (e) {
              uniqueIdentifier = assetId;
            }

            if (assetId.isNotEmpty && !uniqueAssets.containsKey(assetId)) {
              final String? subType = asset.categorySubType?.toString();
                  
              final assetTypeName = (subType != null &&
                      subType.isNotEmpty &&
                      subType != 'null')
                  ? '$categoryName - $subType'
                  : categoryName;

              uniqueAssets[assetId] = {
                "id": assetId,
                "name": uniqueIdentifier,
                "enable": true,
                "categoryId": "",
                "assetName": assetTypeName,
              };
            }
          }

          uniqueIdentifierDropdownItems = uniqueAssets.values.toList();
        }
        
        update([returnManagerActionKey]);
      } else {
        hasExistingData = false;
      }
    } catch (e) {
      LoggerService.error('Error loading return data: $e');
      hasExistingData = false;
    }
  }

  Future<void> loadUniqueIdentifiers() async {
    final requestDetails = newAssetsController.selectedAssetDetails;
    if (requestDetails == null || requestDetails.items.isEmpty) {
      LoggerService.error('Request details not available for loading unique identifiers');
      return;
    }

    final assetcategoryId = requestDetails.items.first.assetCategory.assetCategoryId;
    if (assetcategoryId.toString().isEmpty) {
      LoggerService.error('Asset category ID is empty');
      return;
    }

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

    if (clientId == null) {
      LoggerService.error('Client ID is null');
      return;
    }

    if (userId == null) {
      LoggerService.error('User ID is null');
      return;
    }

    isLoadingUniqueIdentifiers = true;
    update([returnManagerActionKey]);

    try {
      LoggerService.info('Loading unique identifiers for asset category: $assetcategoryId');
      assetAllocationResponseModel = await _assetRepo.getAssetAllocationsByRequestId(
        assetCategoryId: assetcategoryId.toString(),
        clientId: clientId,
        page: 1,
        limit: 100,
        status: 'allocated',
        userId: requestDetails.userId
      );
      
      LoggerService.info('Unique identifiers API response: ${assetAllocationResponseModel != null ? "Success" : "Null"}');

      uniqueIdentifierDropdownItems.clear();

      if (assetAllocationResponseModel != null && assetAllocationResponseModel!.data.isNotEmpty) {
        final Map<String, Map<String, dynamic>> uniqueAssets = {};

        for (var datum in assetAllocationResponseModel!.data) {
          final asset = datum.asset;
          String uniqueIdentifier;
          if ((asset.uniqueIdentifier?.isNotEmpty ?? false) &&
              asset.uniqueIdentifier!.trim() != 'null') {
            uniqueIdentifier = asset.uniqueIdentifier!.trim();
          } else if (asset.serialNumber != null &&
              asset.serialNumber.toString().trim().isNotEmpty &&
              asset.serialNumber.toString().trim() != 'null') {
            uniqueIdentifier = asset.serialNumber.toString().trim();
          } else {
            uniqueIdentifier = datum.assetId;
          }

          if (!uniqueAssets.containsKey(datum.assetId)) {
            final assetCat = asset.assetCategory;
            final assetTypeName = assetCat == null
                ? datum.assetId
                : ((assetCat.subType?.toString().isNotEmpty ?? false) &&
                        assetCat.subType.toString() != 'null')
                    ? '${assetCat.name} - ${assetCat.subType}'
                    : assetCat.name;

            uniqueAssets[datum.assetId] = {
              "id": datum.assetId,
              "name": uniqueIdentifier,
              "enable": true,
              "categoryId": assetCat?.assetCategoryId ?? "",
              "assetName": assetTypeName,
            };
          }
                }

        uniqueIdentifierDropdownItems = uniqueAssets.values.toList();
        LoggerService.info('Loaded ${uniqueIdentifierDropdownItems.length} unique identifiers');
      }
    } catch (e) {
      LoggerService.error('Failed to load unique identifiers: $e');
      uniqueIdentifierDropdownItems.clear();
    } finally {
      isLoadingUniqueIdentifiers = false;
      update([returnManagerActionKey]);
    }
  }

  void onAssetSelected(int index, String? value, int maxQuantity) {
    if (value != null) {
      selectedAssetIds[index] = value;

      final isLastField = index == selectedAssetIds.length - 1;
      final canAddMore = selectedAssetIds.length < maxQuantity;
      
      if (isLastField && canAddMore) {
        selectedAssetIds.add(null);
      }
      
      update([returnManagerActionKey]);
    }
  }

  void addAssetField({int? maxQuantity}) {
    if (maxQuantity != null && selectedAssetIds.length >= maxQuantity) {
      return;
    }
    selectedAssetIds.add(null);
    update([returnManagerActionKey]);
  }

  void removeAssetField(int index) {
    if (selectedAssetIds.length > 1) {
      selectedAssetIds.removeAt(index);
      update([returnManagerActionKey]);
    }
  }

  Future<bool> saveReturnAssetRequestDetail() async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null) {
      ToastServices.error('Error', 'Client ID not found');
      return false;
    }

    final selectedAssets = selectedAssetIds.where((id) => id != null && id.isNotEmpty).toList();
    if (selectedAssets.isEmpty) {
      ToastServices.error('Error', 'Please select at least one asset');
      return false;
    }

    if (reasonController.text.trim().isEmpty) {
      ToastServices.error('Error', 'Please enter reason');
      return false;
    }

    isSaving = true;
    update([returnManagerActionKey]);
    showLoadingDialog();

    try {
      final Map<String, dynamic> data = {
        "asset_request_id": requestId,
        "asset_id": selectedAssets, 
        "condition": assetConditionController.text.trim(),
        "assigned_to": "",
        "reason": reasonController.text.trim(),
        "request_type": "return"
      };

      final response = await _managerActionRepo.repairAssetRequestDetail(
        clientId: clientId,
        data: data,
      );

      if (response["success"] == true) {
        hideLoadingDialog();
        returnRequestStatus = "in_progress";
        hasExistingData = true;
        
        await newAssetsController.getAssetRequestDetails(requestId!);
        
        await loadReturnData(forceReload: true);
        
        isSaving = false;
        update([returnManagerActionKey]);
        ToastServices.success('Success',
            response["message"] ?? 'Return request saved successfully');
        return true;
      } else {
        hideLoadingDialog();
        isSaving = false;
        update([returnManagerActionKey]);
        ToastServices.error(
            'Error', response["message"] ?? 'Failed to save return request');
        return false;
      }
    } catch (e) {
      hideLoadingDialog();
      isSaving = false;
      update([returnManagerActionKey]);
      ToastServices.error('Error', 'Failed to save return request: $e');
      return false;
    }
  }

  void clearData() {
    reasonController.clear();
    assetConditionController.clear();
    uniqueIdentifierDropdownItems.clear();
    selectedAssetIds = [null];
    returnRequestStatus = null;
    hasExistingData = false;
    update([returnManagerActionKey]);
  }
}

