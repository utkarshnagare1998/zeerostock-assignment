import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/asset_allocation_response_model.dart';
import '../model/get_asset_allocation_response_model.dart';
import '../model/repair_asset_request_detail_response.dart';
import '../repo/allocate_assets_repo.dart';
import '../repo/asset_managment_repo.dart';
import '../repo/manager_action_repo.dart';
import 'new_assets_controller.dart';

class ReplacementManagerActionController extends GetxController {
  final String replacementManagerActionKey = 'replacement_manager_action_key';

  final IManagerActionRepo _managerActionRepo = ManagerActionRepo();
  final IAssetRepo _assetRepo = AssetRepo();
    final IAllocateAssetsRepo _allocateAssetsRepo = AllocateAssetsRepo();

  final NewAssetsController newAssetsController =
      Get.find<NewAssetsController>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController reasonController = TextEditingController();
  final TextEditingController assetConditionController =
      TextEditingController();
  final TextEditingController notesController = TextEditingController();
  final TextEditingController assignedDateController = TextEditingController();
  final ImagePicker imagePicker = ImagePicker();

  List<String?> selectedAssetIds = [null];
  
  List<String?> allocationSelectedAssetIds = [null];
  List<Map<String, dynamic>> allocationAssetDropdownItems = [];
  DateTime? selectedAssignedDate;
  File? selectedImageFile;
  String? allocationImageUrl;

  bool isSaving = false;
  bool isLoadingReplacementData = false;
  String? requestId;
  String? replacementRequestStatus;
  bool hasExistingData = false;
  bool _isInitializing = false;
  int dataLoadKey = 0;
  AssetAllocationResponseModel? assetAllocationResponseModel;
  RepairAssetRequestDetailResponse? repairData;
  GetAssetAllocationResponseModel? allocationDetailData; 
  List<Map<String, dynamic>> uniqueIdentifierDropdownItems = [];
  bool isLoadingUniqueIdentifiers = false;

  @override
  void onClose() {
    reasonController.dispose();
    assetConditionController.dispose();
    notesController.dispose();
    assignedDateController.dispose();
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
      await loadAllocationData(); 
      
       await loadAllocationAssets(
      status: "available",
      isActive: true,
    );
            
      if (allocationSelectedAssetIds.isEmpty) {
        allocationSelectedAssetIds = [null];
      }
      
      final requestDetails = newAssetsController.selectedAssetDetails;
      if (requestDetails != null && !hasExistingData) {
        final requestStatus = requestDetails.status.toString().toLowerCase().trim();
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

Future<void> loadAllocationData() async {
  try {
    final requestDetails = newAssetsController.selectedAssetDetails;
    if (requestDetails == null || requestDetails.allocations.isEmpty) {
      LoggerService.info('No allocations found');
      if (allocationSelectedAssetIds.isEmpty) {
        allocationSelectedAssetIds = [null];
      }
      return;
    }

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    
    String? allocationId;
    try {
      final firstAllocation = requestDetails.allocations.first;
      if (firstAllocation is Map<String, dynamic>) {
        allocationId = firstAllocation.id.toString() ?? '';
      } else {
        allocationId = (firstAllocation as dynamic).id?.toString() ?? '';
      }
    } catch (e) {
      LoggerService.error('Error extracting allocation ID: $e');
      if (allocationSelectedAssetIds.isEmpty) {
        allocationSelectedAssetIds = [null];
      }
      return;
    }

    if (allocationId == null || allocationId.isEmpty) {
      LoggerService.error('Allocation ID is null or empty');
      if (allocationSelectedAssetIds.isEmpty) {
        allocationSelectedAssetIds = [null];
      }
      return;
    }

    final response = await _assetRepo.getAllocationsByRequestId(
      clientId: clientId,
      id: allocationId,
    );

    if (response != null && response.data != null) {
      allocationDetailData = response;
      
      try {
        notesController.text = response.data.notes?.toString().trim() ?? '';
      } catch (e) {
        LoggerService.error('Error setting notes: $e');
        notesController.text = '';
      }
      
      try {
        if (response.data.assignedDate != null) {
          selectedAssignedDate = response.data.assignedDate;
          final DateFormat dateFormatter = DateFormat('dd/MM/yyyy');
          assignedDateController.text = dateFormatter.format(response.data.assignedDate!);
        }
      } catch (e) {
        LoggerService.error('Error setting assigned date: $e');
      }
      
      try {
        if (response.data.presignedImageUrl != null && 
            response.data.presignedImageUrl.toString().trim().isNotEmpty &&
            response.data.presignedImageUrl.toString().trim() != 'null') {
          allocationImageUrl = response.data.presignedImageUrl.toString();
        } else if (response.data.imageUrl != null && 
                   response.data.imageUrl.toString().trim().isNotEmpty &&
                   response.data.imageUrl.toString().trim() != 'null') {
          allocationImageUrl = response.data.imageUrl.toString();
        }
      } catch (e) {
        LoggerService.error('Error setting image URL: $e');
      }
      
      // Handle asset with null safety
      try {
        if (response.data.asset != null) {
          allocationSelectedAssetIds = [response.data.asset!.id];
          
          String uniqueIdentifier = '';
          final uid = response.data.asset!.uniqueIdentifier?.toString().trim() ?? '';
          final serial = response.data.asset!.serialNumber?.toString().trim() ?? '';
          
          if (uid.isNotEmpty && uid != 'null') {
            uniqueIdentifier = uid;
          } else if (serial.isNotEmpty && serial != 'null') {
            uniqueIdentifier = serial;
          } else {
            uniqueIdentifier = response.data.asset!.id ?? '';
          }
          
          allocationAssetDropdownItems = [{
            "id": response.data.asset!.id ?? '',
            "name": uniqueIdentifier,
            "enable": true,
            "categoryId": response.data.asset!.category?.assetCategoryId?.toString() ?? "",
            "assetName": response.data.asset!.category?.name?.toString() ?? '',
          }];
        } else {
          if (allocationSelectedAssetIds.isEmpty) {
            allocationSelectedAssetIds = [null];
          }
        }
      } catch (assetError) {
        LoggerService.error('Error processing asset in allocation: $assetError');
        if (allocationSelectedAssetIds.isEmpty) {
          allocationSelectedAssetIds = [null];
        }
      }
      
      update([replacementManagerActionKey]);
    } else {
      if (allocationSelectedAssetIds.isEmpty) {
        allocationSelectedAssetIds = [null];
      }
    }
  } catch (e, stackTrace) {
    LoggerService.error('Error loading allocation data: $e');
    LoggerService.error('Stack trace: $stackTrace');
    if (allocationSelectedAssetIds.isEmpty) {
      allocationSelectedAssetIds = [null];
    }
  }
}

 
Future<void> loadAllocationAssets({
  String? status,
  bool? isActive,
}) async {
  final requestDetails = newAssetsController.selectedAssetDetails;
  if (requestDetails == null) return;

  final assetCategoryId = requestDetails.items.first.assetCategory.assetCategoryId;
  final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
  
  final payload = <String, dynamic>{
    if (assetCategoryId.toString().isNotEmpty) 'asset_category_id': assetCategoryId,
    'is_active': isActive ?? true,
    'status': status ?? "available",
  };

  try {
    LoggerService.info('Loading allocation assets with payload: $payload');
    
    final response = await _allocateAssetsRepo.assetAllocate(
      clientId: clientId,
      data: payload,
    );

    allocationAssetDropdownItems.clear();

    if (response.isNotEmpty) {
      final Map<String, Map<String, dynamic>> uniqueAssets = {};

      for (var asset in response) {
        final assetCatId = asset['asset_category_id']?.toString() ?? "";
        if (assetCategoryId.toString().isNotEmpty && assetCatId != assetCategoryId) {
          continue;
        }

        final id = asset['id']?.toString() ?? "";
        if (id.isEmpty) continue;

        String uniqueIdentifier = '';
        final uniqueIdFromAsset = asset['unique_identifier']?.toString() ?? "";
        final serialNumber = asset['serial_number']?.toString() ?? "";
        
        if (uniqueIdFromAsset.isNotEmpty && uniqueIdFromAsset != 'null') {
          uniqueIdentifier = uniqueIdFromAsset.trim();
        } else if (serialNumber.isNotEmpty && serialNumber != 'null') {
          uniqueIdentifier = serialNumber.trim();
        } else {
          uniqueIdentifier = id;
        }

        if (uniqueIdentifier.isNotEmpty && !uniqueAssets.containsKey(id)) {
          uniqueAssets[id] = {
            "id": id,
            "name": uniqueIdentifier,
            "enable": true,
            "categoryId": assetCatId,
            "assetName": asset['asset_name']?.toString() ?? '',
            "status": asset['status']?.toString() ?? 'available',
            "assetRequestId": asset['asset_request_id']?.toString() ?? '',
          };
        }
      }

      allocationAssetDropdownItems = uniqueAssets.values.toList();
    } else {
      allocationAssetDropdownItems.clear();
    }
  } catch (e) {
    LoggerService.error('Error loading allocation assets: $e');
    allocationAssetDropdownItems.clear();
  }
  
  update([replacementManagerActionKey]);
}

Future<void> loadReplacementData({bool forceReload = false}) async {
  final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
  if (clientId == null || requestId == null) {
    return;
  }

  if (!forceReload && hasExistingData && this.requestId == requestId && repairData != null) {
    return;
  }

  try {
    final response = await _managerActionRepo.getRepairAssetRequestDetail(
      clientId: clientId,
      requestId: requestId!,
    );

    if (response != null && response.detail != null) {
      repairData = response;
      final detail = response.detail;
      replacementRequestStatus = detail.status.toLowerCase().trim();
      hasExistingData = true;

      try {
        if (detail.reason != null) {
          final reasonValue = detail.reason.toString().trim();
          if (reasonValue.isNotEmpty && reasonValue != 'null') {
            reasonController.text = reasonValue;
          }
        }
      } catch (e) {
        LoggerService.error('Error setting reason: $e');
      }
      
      try {
        if (detail.condition != null) {
          final conditionValue = detail.condition.toString().trim();
          if (conditionValue.isNotEmpty && conditionValue != 'null') {
            assetConditionController.text = conditionValue;
          }
        }
      } catch (e) {
        LoggerService.error('Error setting condition: $e');
      }
      
      try {
        if (detail.asset != null && detail.asset.isNotEmpty) {
          selectedAssetIds = detail.asset
              .map((asset) {
                try {
                  return asset.id as String?;
                } catch (e) {
                  LoggerService.error('Error getting asset id: $e');
                  return null;
                }
              })
              .where((id) => id != null)
              .toList();

          final Map<String, Map<String, dynamic>> uniqueAssets = {};

          for (var item in uniqueIdentifierDropdownItems) {
            try {
              final id = item['id']?.toString();
              if (id != null) {
                uniqueAssets[id] = item;
              }
            } catch (e) {
              LoggerService.error('Error processing existing item: $e');
            }
          }

          for (var asset in detail.asset) {
            try {
              final assetId = asset.id;
              String uniqueIdentifier;
              
              if (asset.uniqueIdentifier != null && 
                  asset.uniqueIdentifier.toString().trim().isNotEmpty) {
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
            } catch (assetError) {
              LoggerService.error('Error processing asset: $assetError');
              continue;
            }
          }

          uniqueIdentifierDropdownItems = uniqueAssets.values.toList();
        } else {
          selectedAssetIds = [null];
        }
      } catch (assetListError) {
        LoggerService.error('Error processing asset list: $assetListError');
        selectedAssetIds = [null];
      }

      dataLoadKey++;
      update([replacementManagerActionKey]);
      return;
    }
  } catch (e, stackTrace) {
    LoggerService.error('Error loading data from repair API: $e');
    LoggerService.error('Stack trace: $stackTrace');
  }

  // Fallback logic
  try {
    final requestDetails = newAssetsController.selectedAssetDetails;
    if (requestDetails != null) {
      final requestStatus = requestDetails.status.toString().toLowerCase().trim();
      if (requestStatus == 'replaced') {
        if (requestDetails != null && requestDetails.allocations != null && requestDetails.allocations.isNotEmpty) {
          replacementRequestStatus = requestStatus;
          hasExistingData = true;

          reasonController.clear();
          assetConditionController.clear();

          try {
            final allocationAssetIds = requestDetails.allocations
                .map((allocation) {
                  try {
                    if (allocation is Map<String, dynamic>) {
                      return allocation.assetId.toString();
                    } else {
                      return (allocation as dynamic).assetId?.toString();
                    }
                  } catch (e) {
                    LoggerService.error('Error extracting asset ID from allocation: $e');
                    return null;
                  }
                })
                .where((id) => id != null)
                .cast<String?>()
                .toList();
            
            selectedAssetIds = allocationAssetIds.isNotEmpty 
                ? allocationAssetIds 
                : [null];

            final Map<String, Map<String, dynamic>> uniqueAssets = {};

            for (var item in uniqueIdentifierDropdownItems) {
              try {
                final id = item['id']?.toString();
                if (id != null) {
                  uniqueAssets[id] = item;
                }
              } catch (e) {
                LoggerService.error('Error processing dropdown item: $e');
              }
            }

            for (var allocation in requestDetails.allocations) {
              try {
                String? assetId;
                dynamic asset;
                
                if (allocation is Map<String, dynamic>) {
                  assetId = allocation.toString();
                  asset = allocation.asset;
                } else {
                  assetId = (allocation).assetId.toString();
                  asset = (allocation).asset;
                }

                if (asset != null && assetId != null && !uniqueAssets.containsKey(assetId)) {
                  String uniqueIdentifier;
                  String? categoryId;
                  String? categoryName;
                  
                  if (asset is Map<String, dynamic>) {
                    uniqueIdentifier = asset['unique_identifier']?.toString() ?? '';
                    if (uniqueIdentifier.isEmpty) {
                      uniqueIdentifier = asset['serial_number']?.toString() ?? assetId;
                    }
                    
                    final assetCategory = asset['asset_category'] as Map<String, dynamic>?;
                    categoryId = assetCategory?['asset_category_id']?.toString() ?? '';
                    categoryName = assetCategory?['name']?.toString() ?? '';
                  } else {
                    try {
                      final assetObj = asset as dynamic;
                      uniqueIdentifier = assetObj.uniqueIdentifier?.toString() ?? '';
                      if (uniqueIdentifier.isEmpty) {
                        uniqueIdentifier = assetObj.serialNumber?.toString() ?? assetId;
                      }
                      categoryId = assetObj.assetCategory?.assetCategoryId?.toString() ?? '';
                      categoryName = assetObj.assetCategory?.name?.toString() ?? '';
                    } catch (e) {
                      LoggerService.error('Error accessing asset object: $e');
                      uniqueIdentifier = assetId;
                      categoryId = '';
                      categoryName = '';
                    }
                  }

                  uniqueAssets[assetId] = {
                    "id": assetId,
                    "name": uniqueIdentifier.trim(),
                    "enable": true,
                    "categoryId": categoryId,
                    "assetName": categoryName,
                  };
                }
              } catch (allocationError) {
                LoggerService.error('Error processing allocation: $allocationError');
                continue;
              }
            }

            uniqueIdentifierDropdownItems = uniqueAssets.values.toList();

            if (repairData?.detail.reason != null) {
              final reasonValue = repairData!.detail.reason.toString().trim();
              if (reasonValue.isNotEmpty && reasonValue != 'null') {
                reasonController.text = reasonValue;
              }
            }
            
            if (repairData?.detail.condition != null) {
              final conditionValue = repairData!.detail.condition.toString().trim();
              if (conditionValue.isNotEmpty && conditionValue != 'null') {
                assetConditionController.text = conditionValue;
              }
            }

            dataLoadKey++;
            update([replacementManagerActionKey]);
            return;
          } catch (fallbackError) {
            LoggerService.error('Error in fallback logic: $fallbackError');
            selectedAssetIds = [null];
          }
        }
      }
    }
  } catch (outerError) {
    LoggerService.error('Error in outer fallback: $outerError');
  }

  hasExistingData = false;
  replacementRequestStatus = null;
  repairData = null;
  if (selectedAssetIds.isEmpty) {
    selectedAssetIds = [null];
  }
  update([replacementManagerActionKey]);
}
  void onAssetSelected(int index, String? value, int maxQuantity) {
  if (value != null) {
    selectedAssetIds[index] = value;

    final isLastField = index == selectedAssetIds.length - 1;
    final canAddMore = selectedAssetIds.length < maxQuantity;
    
    if (isLastField && canAddMore) {
      selectedAssetIds.add(null);
    }
    
    update([replacementManagerActionKey]);
  }
}
void addAssetField({int? maxQuantity}) {
  if (maxQuantity != null && selectedAssetIds.length >= maxQuantity) {
    ToastServices.error('Error', 'Cannot add more assets than requested quantity');
    return;
  }
  selectedAssetIds.add(null);
  update([replacementManagerActionKey]);
}


  Future<void> loadUniqueIdentifiers() async {
    final requestDetails = newAssetsController.selectedAssetDetails;
    if (requestDetails == null || requestDetails.items.isEmpty) {
      uniqueIdentifierDropdownItems.clear();
      return;
    }
    final assetcategoryId =
        requestDetails.items.first.assetCategory.assetCategoryId;
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

    isLoadingUniqueIdentifiers = true;
    update([replacementManagerActionKey]);

    try {
      assetAllocationResponseModel =
          await _assetRepo.getAssetAllocationsByRequestId(
              assetCategoryId: assetcategoryId.toString(),
              clientId: clientId,
              page: 1,
              limit: 100,
                            status: 'allocated');

      uniqueIdentifierDropdownItems.clear();

      if (assetAllocationResponseModel != null &&
          assetAllocationResponseModel!.data != null &&
          assetAllocationResponseModel!.data.isNotEmpty) {
        final Map<String, Map<String, dynamic>> uniqueAssets = {};

        for (var datum in assetAllocationResponseModel!.data) {
          final asset = datum.asset;
          if (asset != null) {
            String uniqueIdentifier;
            if (asset.uniqueIdentifier != null && asset.uniqueIdentifier.isNotEmpty) {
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
                "categoryId": asset.assetCategory?.assetCategoryId?.toString() ?? '',
                "assetName": asset.assetCategory?.name ?? '',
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



  void removeAssetField(int index) {
    if (selectedAssetIds.length > 1) {
      selectedAssetIds.removeAt(index);
      update([replacementManagerActionKey]);
    }
  }
  bool validateAssetSelection(int requiredQuantity) {
  final selectedCount = selectedAssetIds.where((id) => id != null && id.toString().isNotEmpty).length;
  
  if (selectedCount < requiredQuantity) {
    ToastServices.error(
      'Incomplete Selection', 
      'Please select $requiredQuantity asset(s). Currently selected: $selectedCount'
    );
    return false;
  }
  
  return true;
}

Future<bool> saveReplacementAssetRequestDetail({int? requiredQuantity, int? allocationQuantity}) async {
  if (!formKey.currentState!.validate()) {
    return false;
  }

  final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

  final selectedAssets =
      selectedAssetIds.where((id) => id != null && id.toString().isNotEmpty).toList();

  if (reasonController.text.trim().isEmpty) {
    ToastServices.error('Error', 'Please enter reason');
    return false;
  }

  if (requiredQuantity != null && !validateAssetSelection(requiredQuantity)) {
    return false;
  }

  if (allocationQuantity != null && !validateAllocationAssets(allocationQuantity)) {
    return false;
  }

  final hasAllocationAssets = allocationSelectedAssetIds
      .any((id) => id != null && id.toString().isNotEmpty);
  if (hasAllocationAssets && selectedAssignedDate == null) {
    ToastServices.error('Error', 'Please select assigned date for allocation');
    return false;
  }

  final savedReason = reasonController.text.trim();
  final savedCondition = assetConditionController.text.trim();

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
      "condition": savedCondition,
      "warranty_status": "",
      "assigned_to": "",
      "reason": savedReason,
      "status": "in_progress",
      "request_type": "replacement"
    };
    
    final response = await _managerActionRepo.repairAssetRequestDetail(
      clientId: clientId,
      data: data,
    );

    if (response["success"] == true) {
      final hasAllocationData = allocationSelectedAssetIds
          .any((id) => id != null && id.toString().isNotEmpty) &&
          selectedAssignedDate != null;

      if (hasAllocationData) {
        final allocationSuccess = await assignAllocationAssets();
        if (!allocationSuccess) {
          hideLoadingDialog();
          isSaving = false;
          update([replacementManagerActionKey]);
          return false; 
        }
      }

      repairData = null;
      allocationDetailData = null;
      
      try {
        await newAssetsController.getAssetRequestDetails(requestId!);
        await Future.delayed(const Duration(milliseconds: 300));
      } catch (e) {
        LoggerService.error('Error refreshing request details: $e');
      }
      
      try {
        await loadReplacementData(forceReload: true);
      } catch (e) {
        LoggerService.error('Error loading replacement data after save: $e');
      }
      
      reasonController.text = savedReason;
      assetConditionController.text = savedCondition;
      
      try {
        await loadAllocationData();
      } catch (e) {
        LoggerService.error('Error loading allocation data after save: $e');
      }
      
      if (replacementRequestStatus == null) {
        replacementRequestStatus = "in_progress";
      }
      hasExistingData = true;
      dataLoadKey++; 
      update([replacementManagerActionKey]);
      
      hideLoadingDialog();
      isSaving = false;
      
      ToastServices.success('Success',
          response["message"] ?? 'Replacement request saved successfully');
      return true;
    } else {
      hideLoadingDialog();
      isSaving = false;
      update([replacementManagerActionKey]);
      ToastServices.error('Error',
          response["message"] ?? 'Failed to save replacement request');
      return false;
    }
  } catch (e) {
    hideLoadingDialog();
    isSaving = false;
    update([replacementManagerActionKey]);
    LoggerService.error('Failed to save replacement request: $e');
    ToastServices.error('Error', 'Failed to save replacement request: $e');
    return false;
  }
}
  Future<void> pickImage(BuildContext context) async {
    try {
      final ImageSource? source = await showDialog<ImageSource>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.backgroundColor,
          title: Text(
            'Select Image Source',
            style: AppTextStyle.largeHeader.copyWith(color: AppColors.white),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, ImageSource.camera),
              child: Text(
                'Camera',
                style: AppTextStyle.mediumHeader.copyWith(
                  color: AppColors.parentBgColor,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, ImageSource.gallery),
              child: Text(
                'Gallery',
                style: AppTextStyle.mediumHeader.copyWith(
                  color: AppColors.parentBgColor,
                ),
              ),
            ),
          ],
        ),
      );

      if (source == null) return;

      final XFile? pickedFile = await imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (pickedFile != null) {
        selectedImageFile = File(pickedFile.path);
        update([replacementManagerActionKey]);
      }
    } catch (e) {
      ToastServices.error('Error', 'Failed to pick image: $e');
    }
  }

  void clearImage() {
    selectedImageFile = null;
    update([replacementManagerActionKey]);
  }

  void setAssignedDate(DateTime date) {
    selectedAssignedDate = date;
    final DateFormat dateFormatter = DateFormat('MM/dd/yyyy');
    assignedDateController.text = dateFormatter.format(date);
    update([replacementManagerActionKey]);
  }

  void addAllocationAssetField(int quantity) {
    if (allocationSelectedAssetIds.length < quantity) {
      allocationSelectedAssetIds.add(null);
      update([replacementManagerActionKey]);
    }
  }

  void removeAllocationAssetField(int index) {
    if (allocationSelectedAssetIds.length > 1) {
      allocationSelectedAssetIds.removeAt(index);
      update([replacementManagerActionKey]);
    }
  }

  void selectAllocationAsset(int index, String? value, int quantity) {
    if (value != null && value != "NA") {
      allocationSelectedAssetIds[index] = value;

      if (quantity > 1 &&
          index == allocationSelectedAssetIds.length - 1 &&
          allocationSelectedAssetIds.length < quantity) {
        allocationSelectedAssetIds.add(null);
      }
    } else {
      allocationSelectedAssetIds[index] = null;
    }
    update([replacementManagerActionKey]);
  }

  bool validateAllocationAssets(int requiredQuantity) {
    final selectedCount = allocationSelectedAssetIds
        .where((id) => id != null && id.isNotEmpty)
        .length;
    
    if (selectedCount < requiredQuantity) {
      ToastServices.error(
        'Incomplete Selection',
        'Please select all $requiredQuantity asset(s) for allocation. Currently selected: $selectedCount'
      );
      return false;
    }
    
    return true;
  }

  Future<bool> assignAllocationAssets() async {
    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
      
      if (clientId == null || userId == null) {
        ToastServices.error('Error', 'Client ID or User ID not found');
        return false;
      }

      final validAllocationAssets = allocationSelectedAssetIds
          .where((id) => id != null && id.isNotEmpty)
          .toList();

      if (validAllocationAssets.isEmpty) {
        LoggerService.info('No allocation assets selected, skipping assignment');
        return true; 
      }

      if (selectedAssignedDate == null) {
        ToastServices.error('Error', 'Please select assigned date for allocation');
        return false;
      }

      final requestDetails = newAssetsController.selectedAssetDetails;
      if (requestDetails == null || requestDetails.items.isEmpty) {
        ToastServices.error('Error', 'Request details not available');
        return false;
      }

      final assetCategoryId = requestDetails.items.first.assetCategory.assetCategoryId;
      if (assetCategoryId.toString().isEmpty) {
        ToastServices.error('Error', 'Asset category ID not found');
        return false;
      }

      final firstAssetId = validAllocationAssets.first;
      final firstAssetData = allocationAssetDropdownItems.firstWhere(
        (asset) => asset['id']?.toString() == firstAssetId,
        orElse: () => {},
      );

      if (firstAssetData.isEmpty) {
        ToastServices.error('Error', 'Invalid asset selection');
        return false;
      }

      final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');
      final assignedDateStr = dateFormatter.format(selectedAssignedDate!);

      final requestStatus = requestDetails.status.toString().toLowerCase();
      final isUpdate = requestStatus == 'allocated' || requestStatus == 'replaced';

      final Map<String, dynamic> assignAllocationData = {
        "asset_category_id": assetCategoryId,
        "asset_id": validAllocationAssets, 
        "asset_request_id": requestId,
        "assigned_date": assignedDateStr,
        "client_id": clientId,
        "is_active": true,
        "notes": notesController.text.trim().isEmpty
            ? null
            : notesController.text.trim(),
        "return_date": null,
        "user_id": userId,
      };


      final response = await _allocateAssetsRepo.assignAsset(
        clientId: clientId,
        data: assignAllocationData,
        imageFile: selectedImageFile,
        isUpdate: isUpdate,
      );

      if (!response) {
        ToastServices.error('Error', 'Failed to assign allocation assets');
        return false;
      }

      return true;
    } catch (e) {
      LoggerService.error('Error assigning allocation assets: $e');
      ToastServices.error('Error', 'Failed to assign allocation assets: $e');
      return false;
    }
  }

  void clearData() {
    reasonController.clear();
    assetConditionController.clear();
    notesController.clear();
    assignedDateController.clear();
    uniqueIdentifierDropdownItems.clear();
    allocationAssetDropdownItems.clear();
    selectedAssetIds = [null];
    allocationSelectedAssetIds = [null];
    selectedAssignedDate = null;
    selectedImageFile = null;
    replacementRequestStatus = null;
    hasExistingData = false;
    repairData = null;
    allocationImageUrl = null;
    allocationDetailData = null;
    dataLoadKey = 0;
    update([replacementManagerActionKey]);
  }
}




