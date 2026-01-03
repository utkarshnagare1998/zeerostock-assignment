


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

  @override
  void onClose() {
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
        LoggerService.log('Successfully loaded asset details for retired request');
        
        if (requestDetails!.details.isNotEmpty) {
          final asset = requestDetails!.details.first.asset;
          if (asset.uniqueIdentifier.isNotEmpty) {
            uniqueIdentifier = asset.uniqueIdentifier;
          } else if (asset.serialNumber != null && asset.serialNumber.toString().isNotEmpty) {
            uniqueIdentifier = asset.serialNumber.toString();
          } else {
            uniqueIdentifier = asset.id;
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
        LoggerService.log('Found existing retired data');
        
        if (detail.reason != null && 
            detail.reason.toString().trim().isNotEmpty) {
          reasonController.text = detail.reason.toString();
          LoggerService.log('Loaded reason: ${reasonController.text}');
        }
        
        if (detail.condition.isNotEmpty) {
          assetConditionController.text = detail.condition;
          LoggerService.log('Loaded condition: ${assetConditionController.text}');
        }
        
        if (detail.asset.isNotEmpty && detail.asset.first.uniqueIdentifier.isNotEmpty) {
          uniqueIdentifier = detail.asset.first.uniqueIdentifier;
          LoggerService.log('Loaded unique identifier: $uniqueIdentifier');
        }
        
        update([retiredManagerActionKey]);
        
      } else {
        LoggerService.log('No existing retired data found, fields will remain empty');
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
      assetIds = requestDetails!.allocations.map((e) => e.assetId).toList();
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
        "condition": assetConditionController.text.trim(),
        "reason": reasonController.text.trim(),
        "status": "retired",
        "request_type": "retired"
      };

      // final response = await _managerActionRepo.submitRetiredAction(
      //   clientId: clientId,
      //   data: data,
      // );

      hideLoadingDialog();
      isSaving = false;
      update([retiredManagerActionKey]);
      ToastServices.success('Success', 'Retired action processed successfully');
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();

    } catch (e) {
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
}