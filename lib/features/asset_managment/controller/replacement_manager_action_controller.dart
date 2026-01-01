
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

class ReplacementManagerActionController extends GetxController {
  final String replacementManagerActionKey = 'replacement_manager_action_key';

  final IManagerActionRepo _managerActionRepo = ManagerActionRepo();
  final IAssetRepo _assetRepo = AssetRepo();
  final NewAssetsController newAssetsController = Get.find<NewAssetsController>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController reasonController = TextEditingController();
  final TextEditingController assetConditionController = TextEditingController();

  List<String?> selectedAssetIds = [null];
  
  bool isSaving = false;
  bool isLoadingReplacementData = false;
  String? requestId;
  String? replacementRequestStatus;
  bool hasExistingData = false; 
  bool _isInitializing = false; 
  int dataLoadKey = 0;
  AssetAllocationResponseModel? assetAllocationResponseModel;
  List<Map<String, dynamic>> uniqueIdentifierDropdownItems = [];
  bool isLoadingUniqueIdentifiers = false;

  @override
  void onClose() {
    reasonController.dispose();
    assetConditionController.dispose();
    super.onClose();
  }

  void initializeData(String requestId, {bool forceReload = false}) async {
    if (this.requestId != requestId) {
      clearData();
    }
    this.requestId = requestId;
    
    _isInitializing = true;
    isLoadingReplacementData = true;
    update([replacementManagerActionKey]);

    try {
      
      await loadUniqueIdentifiers();
      await loadReplacementData(forceReload: forceReload);
      final requestDetails = newAssetsController.selectedAssetDetails;
      if (requestDetails != null && !hasExistingData) {
        final requestStatus = requestDetails.status.toLowerCase().trim();
        if (requestStatus == 'replaced') {
          hasExistingData = true;
          replacementRequestStatus = 'replaced';
        }
      }
      
    } catch (e, stackTrace) {
      LoggerService.error('Stack trace: $stackTrace');
    } finally {
      _isInitializing = false;
      isLoadingReplacementData = false;
      update([replacementManagerActionKey]);
    }
  }
  
  Future<void> loadReplacementData({bool forceReload = false}) async {
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null || requestId == null) {
      return;
    }

    final requestDetails = newAssetsController.selectedAssetDetails;
    if (requestDetails != null) {
      final requestStatus = requestDetails.status.toLowerCase().trim();
      if (requestStatus == 'replaced') {
        if (requestDetails.allocations.isNotEmpty) {
          replacementRequestStatus = requestStatus;
          hasExistingData = true;
          
          reasonController.clear();
          assetConditionController.clear();
          
          final allocationAssetIds = requestDetails.allocations.map((allocation) => allocation.assetId).toList();
          selectedAssetIds = allocationAssetIds.isNotEmpty ? allocationAssetIds : [null];
          
          final Map<String, Map<String, dynamic>> uniqueAssets = {};
          
          for (var item in uniqueIdentifierDropdownItems) {
            final id = item['id']?.toString();
            if (id != null) {
              uniqueAssets[id] = item;
            }
          }
          
          for (var allocation in requestDetails.allocations) {
            final assetId = allocation.assetId;
            final asset = allocation.asset;
            
            if (!uniqueAssets.containsKey(assetId) && asset != null) {
              String uniqueIdentifier;
              if (asset.uniqueIdentifier.isNotEmpty) {
                uniqueIdentifier = asset.uniqueIdentifier.trim();
              } else if (asset.serialNumber.isNotEmpty) {
                uniqueIdentifier = asset.serialNumber.trim();
              } else {
                uniqueIdentifier = assetId;
              }
              
              uniqueAssets[assetId] = {
                "id": assetId,
                "name": uniqueIdentifier,
                "enable": true,
                "categoryId": asset.assetCategory.assetCategoryId,
                "assetName": asset.assetCategory.name ?? '',
              };
            }
          }
          
          uniqueIdentifierDropdownItems = uniqueAssets.values.toList();
          
          if (requestDetails.resolutionNotes != null && requestDetails.resolutionNotes.toString().trim().isNotEmpty) {
            reasonController.text = requestDetails.resolutionNotes.toString();
          }
          
          dataLoadKey++;
          update([replacementManagerActionKey]);
          
          return; 
        }
      }
    }

    try {
      final response = await _managerActionRepo.getRepairAssetRequestDetail(
        clientId: clientId,
        requestId: requestId!,
      );

      if (response != null && response.detail != null) {
        final detail = response.detail;
        replacementRequestStatus = detail.status.toLowerCase().trim();
        hasExistingData = true;
        
        reasonController.clear();
        assetConditionController.clear();
        
        final reasonText = detail.reason?.toString() ?? '';
        final conditionText = detail.condition ?? '';
        
        reasonController.text = reasonText;
        assetConditionController.text = conditionText;
        
        if (detail.asset.isNotEmpty) {
          selectedAssetIds = detail.asset.map((asset) => asset.id).toList();

          final Map<String, Map<String, dynamic>> uniqueAssets = {};
          
          for (var item in uniqueIdentifierDropdownItems) {
            final id = item['id']?.toString();
            if (id != null) {
              uniqueAssets[id] = item;
            }
          }
          
          for (var asset in detail.asset) {
            final assetId = asset.id;
            if (!uniqueAssets.containsKey(assetId)) {
              String uniqueIdentifier;
              if (asset.uniqueIdentifier.isNotEmpty) {
                uniqueIdentifier = asset.uniqueIdentifier.trim();
              } else if (asset.serialNumber != null &&
                  asset.serialNumber.toString().trim().isNotEmpty &&
                  asset.serialNumber.toString().trim() != 'null') {
                uniqueIdentifier = asset.serialNumber.toString().trim();
              } else {
                uniqueIdentifier = assetId;
              }
              
              uniqueAssets[assetId] = {
                "id": assetId,
                "name": uniqueIdentifier,
                "enable": true,
                "categoryId": "",
                "assetName": asset.categoryName ?? '',
              };
            }
          }
          
          uniqueIdentifierDropdownItems = uniqueAssets.values.toList();
        } else {
          selectedAssetIds = [null];
        }
        
        dataLoadKey++;
        update([replacementManagerActionKey]);
              } else {
        hasExistingData = false;
        replacementRequestStatus = null;
        update([replacementManagerActionKey]);
      }
    } catch (e) {
      LoggerService.error('Error loading replacement data: $e');
      hasExistingData = false;
    }
  }

  Future<void> loadUniqueIdentifiers() async {
    final requestDetails = newAssetsController.selectedAssetDetails;
    final assetcategoryId = requestDetails!.items.first.assetCategory.assetCategoryId;
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

    isLoadingUniqueIdentifiers = true;
    update([replacementManagerActionKey]);

    try {
      assetAllocationResponseModel = await _assetRepo.getAssetAllocationsByRequestId(
        assetCategoryId: assetcategoryId,
        clientId: clientId,
        page: 1,
        limit: 100,
        userId: userId,
        status: 'allocated'
      );
      

      uniqueIdentifierDropdownItems.clear();

      if (assetAllocationResponseModel != null && assetAllocationResponseModel!.data.isNotEmpty) {
        final Map<String, Map<String, dynamic>> uniqueAssets = {};

        for (var datum in assetAllocationResponseModel!.data) {
          final asset = datum.asset;
          if (asset != null) {
            String uniqueIdentifier;
            if (asset.uniqueIdentifier.isNotEmpty) {
              uniqueIdentifier = asset.uniqueIdentifier.trim();
            } else if (asset.serialNumber != null &&
                asset.serialNumber.toString().trim().isNotEmpty &&
                asset.serialNumber.toString().trim() != 'null') {
              uniqueIdentifier = asset.serialNumber.toString().trim();
            } else {
              uniqueIdentifier = datum.assetId;
            }

            if (!uniqueAssets.containsKey(datum.assetId)) {
              uniqueAssets[datum.assetId] = {
                "id": datum.assetId,
                "name": uniqueIdentifier,
                "enable": true,
                "categoryId": asset.assetCategory.assetCategoryId,
                "assetName": asset.assetCategory.name ?? '',
              };
            }
          }
        }

        uniqueIdentifierDropdownItems = uniqueAssets.values.toList();
      }
    } catch (e) {
      LoggerService.error('Failed to load unique identifiers: $e');
      uniqueIdentifierDropdownItems.clear();
    } finally {
      isLoadingUniqueIdentifiers = false;
      update([replacementManagerActionKey]);
    }
  }

  void addAssetField() {
    selectedAssetIds.add(null);
    update([replacementManagerActionKey]);
  }

  void removeAssetField(int index) {
    if (selectedAssetIds.length > 1) {
      selectedAssetIds.removeAt(index);
      update([replacementManagerActionKey]);
    }
  }

  Future<bool> saveReplacementAssetRequestDetail() async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

    final selectedAssets = selectedAssetIds.where((id) => id != null && id.isNotEmpty).toList();

    if (reasonController.text.trim().isEmpty) {
      ToastServices.error('Error', 'Please enter reason');
      return false;
    }

    isSaving = true;
    update([replacementManagerActionKey]);
    showLoadingDialog();

    try {
      final Map<String, dynamic> data = {
        "asset_request_id": requestId,
        "asset_ids": selectedAssets, 
        "description": "",
        "estimate_time": "",
        "estimate_cost": "0",
        "parts_required": [],
        "condition": assetConditionController.text.trim(),
        "warranty_status": "unknown",
        "assigned_to": "",
        "reason": reasonController.text.trim(),
        "status": "in_progress"
      };

      final response = await _managerActionRepo.repairAssetRequestDetail(
        clientId: clientId,
        data: data,
      );

      if (response["success"] == true) {
        hideLoadingDialog();
        isSaving = false;
      
        await loadReplacementData(forceReload: true);
        if (replacementRequestStatus == null) {
          replacementRequestStatus = "in_progress";
        }
        hasExistingData = true;
        update([replacementManagerActionKey]);
        ToastServices.success('Success',
            response["message"] ?? 'Replacement request saved successfully');
        return true;
      } else {
        hideLoadingDialog();
        isSaving = false;
        update([replacementManagerActionKey]);
        ToastServices.error(
            'Error', response["message"] ?? 'Failed to save replacement request');
        return false;
      }
    } catch (e) {
      hideLoadingDialog();
      isSaving = false;
      update([replacementManagerActionKey]);
      ToastServices.error('Error', 'Failed to save replacement request: $e');
      return false;
    }
  }

  void clearData() {
    reasonController.clear();
    assetConditionController.clear();
    uniqueIdentifierDropdownItems.clear();
    selectedAssetIds = [null];
    replacementRequestStatus = null;
    hasExistingData = false;
    update([replacementManagerActionKey]);
  }
}




