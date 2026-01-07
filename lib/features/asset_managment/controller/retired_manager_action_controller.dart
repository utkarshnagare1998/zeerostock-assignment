


import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/repair_asset_request_detail_response.dart';
import '../repo/asset_checkout_repo.dart';
import '../model/asset_request_details_model.dart';
import '../repo/manager_action_repo.dart';

class RetiredManagerActionController extends GetxController {
  final String retiredManagerActionKey = 'retired_manager_action_key';

  final INewAssetCheckoutRepo _checkoutRepo = NewAssetCheckoutRepo();
  final IManagerActionRepo _managerActionRepo = ManagerActionRepo();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController reasonController = TextEditingController();
  final TextEditingController assetConditionController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();
  File? selectedImageFile;

  bool isLoading = false;
  bool isSaving = false;
  bool _isInitialized = false;
  String? requestId;
  Request? requestDetails;
  String uniqueIdentifier = '';
  String assetCategoryName = '';

  @override
  void onClose() {
    clearData(); 
    reasonController.dispose();
    assetConditionController.dispose();
    _isInitialized = false;
    super.onClose();
  }

  void initializeData(String requestId) async {
  if (_isInitialized && this.requestId == requestId) {
    LoggerService.log('RetiredManagerActionController already initialized for request: $requestId');
    return;
  }

  this.requestId = requestId;
  isLoading = true;
  update([retiredManagerActionKey]);

  try {
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null) {
      ToastServices.error('Error', 'Missing Client ID');
      isLoading = false;
      update([retiredManagerActionKey]);
      return;
    }

    final response = await _checkoutRepo.getAssetDetailsData(
      clientId: clientId,
      requestId: requestId,
    );

    if (response != null && response.request != null) {
      requestDetails = response.request;
      if (requestDetails!.description != null && 
          requestDetails!.description.toString().trim().isNotEmpty &&
          requestDetails!.description.toString().trim() != 'null') {
        reasonController.text = requestDetails!.description.toString();
        LoggerService.log('Populated reason from request: ${reasonController.text}');
      }
      if (requestDetails!.allocations.isNotEmpty) {
        try {
          final allocationData = requestDetails!.allocations.first;
          
          if (allocationData is Map<String, dynamic>) {
            final assetData = allocationData.asset;
            
            if (assetData != null && assetData is Map<String, dynamic>) {
              
              final categoryData = assetData.assetCategory;
              if (categoryData != null && categoryData is Map<String, dynamic>) {
                assetCategoryName = categoryData.name.toString() ?? '';
                final subType = categoryData.subType.toString() ?? '';
                
                if (subType.isNotEmpty && subType != 'null') {
                  assetCategoryName += ' - $subType';
                }
                
                LoggerService.log('Extracted asset category: $assetCategoryName');
              }
            }
          }
        } catch (e) {
          LoggerService.error('Error parsing allocation data: $e');
        }
      }
        final item = requestDetails!.items.first;
        assetCategoryName = item.assetCategory.name.toString();
        
        if (item.assetCategory.subType != null && 
            item.assetCategory.subType.toString().isNotEmpty &&
            item.assetCategory.subType.toString() != 'null') {
          assetCategoryName += ' - ${item.assetCategory.subType}';
        }
        
        if (uniqueIdentifier.isEmpty && requestDetails!.allocations.isNotEmpty) {
          try {
            final allocationData = requestDetails!.allocations.first;
            
            if (allocationData is Map<String, dynamic>) {
              final assetData = allocationData.asset;
              
              if (assetData != null && assetData is Map<String, dynamic>) {
                String? uniqueId = assetData.uniqueIdentifier.toString();
                String? serialNumber = assetData.serialNumber.toString();
                String? assetId = assetData.id.toString();
                
                if (uniqueId != null && uniqueId.isNotEmpty && uniqueId != 'null') {
                  uniqueIdentifier = uniqueId;
                } else if (serialNumber != null && serialNumber.isNotEmpty && serialNumber != 'null') {
                  uniqueIdentifier = serialNumber;
                } else if (assetId != null) {
                  uniqueIdentifier = assetId;
                }
              }
            } else {
              dynamic asset = allocationData.asset;
              if (asset != null) {
                String? uniqueId = asset.uniqueIdentifier;
                String? serialNumber = asset.serialNumber;
                String? assetId = asset.id;
                
                if (uniqueId != null && uniqueId.isNotEmpty && uniqueId != 'null') {
                  uniqueIdentifier = uniqueId;
                } else if (serialNumber != null && serialNumber.isNotEmpty && serialNumber != 'null') {
                  uniqueIdentifier = serialNumber;
                } else if (assetId != null) {
                  uniqueIdentifier = assetId;
                }
              }
            }
          } catch (e) {
            LoggerService.error('Error extracting unique identifier from main response: $e');
          }
        }
      
      await loadExistingRetiredData(clientId);
      
      _isInitialized = true;
    } else {
      LoggerService.error('No data received for retired request: $requestId');
      ToastServices.error('Error', 'Failed to load asset details');
    }
    
    } catch (e) {
    LoggerService.error('Error initializing retired manager action: $e');
    ToastServices.error('Error', 'Failed to load asset details: $e');
  } finally {
    isLoading = false;
    update([retiredManagerActionKey]);
  }
}

Future<void> loadExistingRetiredData(String clientId) async {
  try {
    final response = await _managerActionRepo.getRepairAssetRequestDetail(
      clientId: clientId,
      requestId: requestId!,
    );

    if (response != null && response.detail != null) {
      final detail = response.detail;
      LoggerService.log('Found existing retired data with status: ${detail.status}');
      
      if (detail.reason != null && 
          detail.reason.toString().trim().isNotEmpty &&
          detail.reason.toString().trim() != 'null') {
        reasonController.text = detail.reason.toString();
        LoggerService.log('Loaded reason from repair API: ${reasonController.text}');
      }
      else if (detail.assetRequest.description != null && 
          detail.assetRequest.description.toString().trim().isNotEmpty &&
          detail.assetRequest.description.toString().trim() != 'null') {
        reasonController.text = detail.assetRequest.description.toString();
      }
      
      if (detail.condition != null && 
          detail.condition.trim().isNotEmpty &&
          detail.condition.trim() != 'null') {
        assetConditionController.text = detail.condition;
      }
            if (uniqueIdentifier.isEmpty && detail.asset.isNotEmpty) {
        final asset = detail.asset.first;
        if (asset.uniqueIdentifier.isNotEmpty) {
          uniqueIdentifier = asset.uniqueIdentifier;
        } else if (asset.serialNumber != null &&
                   asset.serialNumber.toString().trim().isNotEmpty &&
                   asset.serialNumber.toString().trim() != 'null') {
          uniqueIdentifier = asset.serialNumber.toString();
        } else {
          uniqueIdentifier = asset.id;
        }
      }
      
      if (assetCategoryName.isEmpty && detail.asset.isNotEmpty) {
        final asset = detail.asset.first;
        assetCategoryName = asset.categoryName;
        
        if (asset.categorySubType.isNotEmpty && asset.categorySubType != 'null') {
          assetCategoryName += ' - ${asset.categorySubType}';
        }
        LoggerService.log('Loaded asset category from repair data: $assetCategoryName');
      }
      
      update([retiredManagerActionKey]);
      
    } else {
      LoggerService.log('No existing retired data found in repair API');
            if (uniqueIdentifier.isNotEmpty) {
        update([retiredManagerActionKey]);
      }
    }
    } catch (e) {
      LoggerService.log('No existing retired data (expected for new requests): $e');
  }
}

  Future<void> submitRetiredAction() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null || requestId == null) {
      ToastServices.error('Error', 'Missing Client ID or Request ID');
      return;
    }


    List<String> assetIds = [];
    if (requestDetails != null && requestDetails!.allocations.isNotEmpty) {
      try {
        for (var allocation in requestDetails!.allocations) {
          if (allocation is Map<String, dynamic>) {
            String? assetId = allocation.assetId.toString();
            
            if (assetId == null || assetId.isEmpty) {
              final assetData = allocation.asset;
              if (assetData != null && assetData is Map<String, dynamic>) {
                assetId = assetData.id.toString();
              }
            }
            
            if (assetId != null && assetId.isNotEmpty) {
              assetIds.add(assetId);
              LoggerService.log('Found asset ID: $assetId');
            }
          }
        }
      } catch (e) {
        LoggerService.error('Error extracting asset IDs: $e');
      }
      
      LoggerService.log('Asset IDs to retire: $assetIds');
    }

    if (assetIds.isEmpty) {
      ToastServices.error('Error', 'No assets found to retire');
      return;
    }

    isSaving = true;
    update([retiredManagerActionKey]);
    showLoadingDialog();

    try {
      final Map<String, dynamic> data = {
        "asset_request_id": requestId,
        "asset_ids": assetIds,
        "description": "",
        "estimate_time": "",
        "estimate_cost": "0",
        "parts_required": [],
        "condition": assetConditionController.text.trim(),
        "warranty_status": "",
        "assigned_to": "",
        "reason": reasonController.text.trim(),
        "status": "retired",
        "request_type": "retired"
      };

      final response = await _managerActionRepo.repairAssetRequestDetail(
        clientId: clientId,
        data: data,
      );

      hideLoadingDialog();
      isSaving = false;
      update([retiredManagerActionKey]);

      if (response["success"] == true) {
        ToastServices.success('Success', 
          response["message"] ?? 'Asset retired successfully');
        
          LocalStorageKeyStrings.appNavKey.currentContext!.pop();
      } else {
        ToastServices.error('Error', 
          response["message"] ?? 'Failed to retire asset');
      }

    } catch (e, stackTrace) {
      hideLoadingDialog();
      isSaving = false;
      update([retiredManagerActionKey]);
      LoggerService.error('Error submitting retired action: $e');
      ToastServices.error('Error', 'Failed to submit action: $e');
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
        update([retiredManagerActionKey]);
      }
    } catch (e) {
      ToastServices.error('Error', 'Failed to pick image: $e');
    }
  }

  void clearImage() {
    selectedImageFile = null;
    update([retiredManagerActionKey]);
  }
  
  void clearData() {
    reasonController.clear();
    assetConditionController.clear();
    selectedImageFile = null;
    _isInitialized = false;
    requestId = null;
    requestDetails = null;
    uniqueIdentifier = '';
    assetCategoryName = '';
    update([retiredManagerActionKey]);
  }
}