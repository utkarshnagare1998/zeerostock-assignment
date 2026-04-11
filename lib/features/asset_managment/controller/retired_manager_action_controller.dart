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
import '../model/repair_asset_request_detail_response.dart' as request_details;
import 'assets_requiest_controller.dart';
import 'new_assets_controller.dart';

class RetiredManagerActionController extends GetxController {
  final String retiredManagerActionKey = 'retired_manager_action_key';

  final INewAssetCheckoutRepo _checkoutRepo = NewAssetCheckoutRepo();
  final IManagerActionRepo _managerActionRepo = ManagerActionRepo();
  final NewAssetsController newAssetsController = Get.find<NewAssetsController>();
  final AssetsController assetsController = Get.find<AssetsController>();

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
  List<request_details.Detail> requestDetailsList = [];
  List<String> uniqueIdentifiers = [];
  String assetCategoryName = '';
    bool isSaved = false; 
     bool get isEditable => !isSaved && !isSaving;

  @override
  void onClose() {
    clearData();
    reasonController.dispose();
    assetConditionController.dispose();
    super.onClose();
  }

  static const String _retiredIdsKey = 'retired_manager_action_saved_ids';

  bool _isRequestRetired(String reqId) {
    final storage = GetStorage();
    final List<dynamic> savedIds = storage.read(_retiredIdsKey) ?? [];
    return savedIds.contains(reqId);
  }

  void _markRequestAsRetired(String reqId) {
    final storage = GetStorage();
    final List<dynamic> savedIds = storage.read(_retiredIdsKey) ?? [];
    if (!savedIds.contains(reqId)) {
      savedIds.add(reqId);
      storage.write(_retiredIdsKey, savedIds);
      LoggerService.log('Persisted retired requestId: $reqId');
    }
  }

  void initializeData(String requestId) async {
    if (_isInitialized && this.requestId == requestId) {
      LoggerService.log('Already initialized for request: $requestId');
      return;
    }

    this.requestId = requestId;

    if (_isRequestRetired(requestId)) {
      isSaved = true;
      LoggerService.log('Restored isSaved=true from local storage for: $requestId');
    }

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

      if (response == null) {
        ToastServices.error('Error', 'Failed to load asset details');
        isLoading = false;
        update([retiredManagerActionKey]);
        return;
      }

      requestDetails = response.request;
      
      final reqStatus = requestDetails!.status.toString().trim().toLowerCase();
      if (reqStatus == 'retired') {
        isSaved = true;
        LoggerService.log('Request already retired via status: $reqStatus');
      }

      final desc = requestDetails!.description?.toString().trim() ?? '';
      if (desc.isNotEmpty && desc != 'null') {
        reasonController.text = desc;
        LoggerService.log('Reason from checkout: $desc');
      }

      if (requestDetails!.items.isNotEmpty) {
        final item = requestDetails!.items.first;
        assetCategoryName = item.assetCategory.name.toString();
        final subType = item.assetCategory.subType?.toString().trim() ?? '';
        if (subType.isNotEmpty && subType != 'null') {
          assetCategoryName += ' - $subType';
        }
        LoggerService.log('Asset category: $assetCategoryName');
      }

      await loadExistingRetiredData(clientId);

      if (uniqueIdentifiers.isEmpty && requestDetails != null && requestDetails!.allocations.isNotEmpty) {
        LoggerService.log('Populating uniqueIdentifiers from checkout allocations');
        for (final allocation in requestDetails!.allocations) {
          final uniqueId = allocation.asset.uniqueIdentifier.trim();
          final serial = allocation.asset.serialNumber?.toString().trim() ?? '';
          final id = allocation.asset.id.trim();

          if (uniqueId.isNotEmpty && uniqueId != 'null') {
            uniqueIdentifiers.add(uniqueId);
          } else if (serial.isNotEmpty && serial != 'null') {
            uniqueIdentifiers.add(serial);
          } else if (id.isNotEmpty) {
            uniqueIdentifiers.add(id);
          }
        }
        LoggerService.log('Populated from allocations: $uniqueIdentifiers');
      }

      _isInitialized = true;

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

      LoggerService.log('loadExistingRetiredData response for $requestId: $response');

      if (response == null) {
        LoggerService.log('No existing retired data found in repair API');
        if (isSaved != true) isSaved = false;
        return;
      }

      final detail = response.detail;
      LoggerService.log('Found existing retired data, status: ${detail.status}');

      requestDetailsList = [detail];
      
      final detailStatus = detail.status.toString().trim().toLowerCase();
      final assetRequest = detail.assetRequest;
      final requestStatus = assetRequest.status.toString().trim().toLowerCase();
      final requestType = assetRequest.requestType.toString().trim().toLowerCase();
      
      
      if (detailStatus == 'retired' || requestStatus == 'retired') {
        isSaved = true;
        LoggerService.log('Found confirmed retired status in API, locking UI');
      } else {
        if (isSaved != true) {
           isSaved = false;
        }
      }

      final reason = detail.reason?.toString().trim() ?? '';
      if (reason.isNotEmpty && reason != 'null') {
        reasonController.text = reason;
        LoggerService.log('Reason from repair API: $reason');
      } else {
        final reqDesc = detail.assetRequest.description?.toString().trim() ?? '';
        if (reqDesc.isNotEmpty && reqDesc != 'null') {
          reasonController.text = reqDesc;
        }
      }

      final condition = detail.condition.trim();
      if (condition.isNotEmpty && condition != 'null') {
        assetConditionController.text = condition;
      }

      if (detail.asset.isNotEmpty) {
        uniqueIdentifiers.clear();
        for (final asset in detail.asset) {
          final uniqueId = asset.uniqueIdentifier.trim();
          final serial = asset.serialNumber?.toString().trim() ?? '';
          final id = asset.id.trim();

          if (uniqueId.isNotEmpty && uniqueId != 'null') {
            uniqueIdentifiers.add(uniqueId);
            LoggerService.log('Added uniqueIdentifier: $uniqueId');
          } else if (serial.isNotEmpty && serial != 'null') {
            uniqueIdentifiers.add(serial);
            LoggerService.log('Added serial as identifier: $serial');
          } else if (id.isNotEmpty) {
            uniqueIdentifiers.add(id);
            LoggerService.log('Added id as identifier: $id');
          }
        }
        LoggerService.log('All uniqueIdentifiers: $uniqueIdentifiers');
      }

      if (assetCategoryName.isEmpty && detail.asset.isNotEmpty) {
        final asset = detail.asset.first;
        assetCategoryName = asset.categoryName;
        final subType = asset.categorySubType?.toString().trim() ?? '';
        if (subType.isNotEmpty && subType != 'null') {
          assetCategoryName += ' - $subType';
        }
        LoggerService.log('Asset category from repair API: $assetCategoryName');
      }

      update([retiredManagerActionKey]);

    } catch (e) {
      LoggerService.log('No existing retired data (expected for new requests): $e');
      if (isSaved != true) {
        isSaved = false;
      }
    }
  }

 Future<void> submitRetiredAction() async {
  if (!formKey.currentState!.validate()) return;

  final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
  if (clientId == null || requestId == null) {
    ToastServices.error('Error', 'Missing Client ID or Request ID');
    return;
  }

  List<String> assetIds = [];
  if (requestDetails != null && requestDetails!.allocations.isNotEmpty) {
    for (var allocation in requestDetails!.allocations) {
      final assetId = allocation.assetId;
      if (assetId.isNotEmpty) {
        assetIds.add(assetId);
        LoggerService.log('Found asset ID: $assetId');
      }
    }
    LoggerService.log('Asset IDs to retire: $assetIds');
  }

  isSaving = true;
  update([retiredManagerActionKey]);
  showLoadingDialog();

  try {
    final detailId = requestDetailsList.isNotEmpty ? requestDetailsList.first.id : "";
    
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
      "detail_id": detailId, 
      "reason": reasonController.text.trim(),
      "status": "retired",
      "request_type": "retired"
    };

    final response = await _managerActionRepo.repairAssetRequestDetail(
      clientId: clientId,
      data: data,
    );

    hideLoadingDialog();

    if (response["success"] == true) {
      isSaved = true;
      isSaving = false;
      _markRequestAsRetired(requestId!); 
      update([retiredManagerActionKey]);
      
      ToastServices.success('Success',
          response["message"] ?? 'Asset retired successfully');
      
      await newAssetsController.getAssetRequestDetails(requestId!);
      await loadExistingRetiredData(clientId);
      
      isSaved = true; 
      try {
        await assetsController.getAllRequiest();
      } catch (e) {
        LoggerService.error('Error refreshing assets list: $e');
      }
      update([retiredManagerActionKey]); 
    } else {
      isSaving = false;
      update([retiredManagerActionKey]);
      ToastServices.error('Error',
          response["message"] ?? 'Failed to retire asset');
    }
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
                style: AppTextStyle.mediumHeader
                    .copyWith(color: AppColors.parentBgColor),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, ImageSource.gallery),
              child: Text(
                'Gallery',
                style: AppTextStyle.mediumHeader
                    .copyWith(color: AppColors.parentBgColor),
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
    uniqueIdentifiers.clear();
    assetCategoryName = '';
    isSaved = false;
    update([retiredManagerActionKey]);
  }
}