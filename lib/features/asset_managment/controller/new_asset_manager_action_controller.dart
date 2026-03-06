import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/environment_config/env_paths.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../controller/add_allocation_controller.dart';
import '../controller/assets_requiest_controller.dart';
import '../controller/new_assets_controller.dart';
import '../model/asset_request_details_model.dart';
import '../model/get_asset_allocation_response_model.dart';
import '../repo/allocate_assets_repo.dart';
import '../repo/asset_managment_repo.dart' as asset_repo;

class NewAssetManagerActionController extends GetxController {
  final String managerActionKey = 'manager_action_key';

  final AddAllocationController addAllocationController =
      Get.find<AddAllocationController>();
  final AssetsController assetsController = Get.find<AssetsController>();
  final NewAssetsController newAssetsController =
      Get.find<NewAssetsController>();
  final IAllocateAssetsRepo _allocateAssetsRepo = AllocateAssetsRepo();
  final asset_repo.AssetRepo _assetRepo = asset_repo.AssetRepo();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController notesController = TextEditingController();
  final TextEditingController assignedDateController = TextEditingController();
  final ImagePicker imagePicker = ImagePicker();

  DateTime? selectedAssignedDate;
  List<String?> selectedAssets = [];
  List<Map<String, dynamic>> assetDropdownItems = [];
  bool isLoadingAssets = false;
  String? assetCategoryId;
  bool isSaving = false;
  String? requestId;
  File? selectedImageFile;

  GetAssetAllocationResponseModel? allocationData;
  bool isLoadingAllocation = false;

  AssetCategory? allocationId;
  String _normalizeNotes(String? value) {
    if (value == null) return '';
    final text = value.trim();
    if (text.isEmpty) return '';
    final lower = text.toLowerCase();
    if (lower == 'n/a' || lower == 'na') return '';
    return text;
  }

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    notesController.dispose();
    assignedDateController.dispose();
    super.onClose();
  }

  void initializeData(String requestId) async {
    if (this.requestId != requestId) {
      clearData();
      allocationData = null;
    } else {
      notesController.clear();
      assignedDateController.clear();
      selectedAssignedDate = null;
      selectedImageFile = null;
      selectedAssets = [];
      assetDropdownItems = [];
    }

    this.requestId = requestId;

    final requestDetails = newAssetsController.selectedAssetDetails;
    if (requestDetails == null) {
      update([managerActionKey]);
      return;
    }

    final requestStatus = requestDetails.status.toLowerCase();

    if (requestStatus == 'allocated' &&
        requestDetails.allocations != null &&
        requestDetails.allocations.isNotEmpty) {
      await fetchAllocationData();

      if (allocationData != null) {
        update([managerActionKey]);
        return;
      }
    }

    if (requestDetails.items.isEmpty) {
      update([managerActionKey]);
      return;
    }

    final item = requestDetails.items.first;
    assetCategoryId = item.assetCategory.assetCategoryId;

    if (requestStatus == 'allocated' && requestDetails.allocations.isNotEmpty) {
      final allocations = requestDetails.allocations;

      if (allocations.isNotEmpty) {
        try {
          final allocationMap = allocations.first;

          if (allocationMap.assignedDate != null) {
          selectedAssignedDate = DateTime.parse(allocationMap.assignedDate.toString());
            final DateFormat dateFormatter = DateFormat('MM/dd/yyyy');
          assignedDateController.text = dateFormatter.format(selectedAssignedDate!);
          }

        } catch (e) {
          LoggerService.error('Error occur to allocation data: $e');
        }
      }

      if (requestDetails.resolutionNotes != null &&
          requestDetails.resolutionNotes.toString().trim().isNotEmpty &&
          notesController.text.isEmpty) {
        notesController.text =
            _normalizeNotes(requestDetails.resolutionNotes.toString());
      }

      final allocationAssetIds = allocations
          .map((allocation) {
            try {
              final allocationMap = allocation;
              return allocationMap.assetId.toString();
            } catch (e) {
              LoggerService.error('Error extracting asset_id: $e');
              return null;
            }
          })
          .where((id) => id != null)
          .cast<String?>()
          .toList();

      loadAssets().then((_) {
        final Map<String, Map<String, dynamic>> uniqueAssets = {};

        for (var item in assetDropdownItems) {
          final id = item['id']?.toString();
          if (id != null) {
            uniqueAssets[id] = item;
          }
        }

        for (var allocation in allocations) {
          try {
            final assetId = allocation.assetId;
            final asset = allocation.asset;

            if (assetId.isNotEmpty) {
              final assetCategory = asset.assetCategory;

              String displayName;
              final uniqueId = asset.uniqueIdentifier;
              final serialNo = asset.serialNumber ?? '';

              if (uniqueId!.isNotEmpty && uniqueId != 'null') {
                displayName = uniqueId;
              } else if (serialNo.isNotEmpty && serialNo != 'null') {
                displayName = serialNo;
              } else {
                displayName = assetId;
              }

              uniqueAssets[assetId] = {
                "id": assetId,
                "name": displayName,
                "categoryId": assetCategory.assetCategoryId,
                "assetName": assetCategory.name,
                "assetRequestId": requestId,
              };
            }
          } catch (e) {
            LoggerService.error('Error processing allocation: $e');
          }
        }

        assetDropdownItems = uniqueAssets.values.toList();

        selectedAssets = allocationAssetIds
            .where((id) => id != null)
            .cast<String?>()
            .toList();

        if (selectedAssets.isEmpty) {
          selectedAssets = [null];
        }

        update([managerActionKey]);
      });
    } else {
      selectedAssets = [null];
      loadAssets();
    }
}  void loadAssetsFromAllocationData() {

    if (allocationData == null) {
      assetDropdownItems = [];
      update([managerActionKey]);
      return;
    }

    if (allocationData!.data.asset == null) {
      assetDropdownItems = [];
      update([managerActionKey]);
      return;
    }

    final asset = allocationData!.data.asset;
    String uniqueIdentifier;

    if (asset.uniqueIdentifier != null && asset.uniqueIdentifier.isNotEmpty) {
      uniqueIdentifier = asset.uniqueIdentifier.trim();
    } else if (asset.serialNumber != null &&
        asset.serialNumber.toString().trim().isNotEmpty &&
        asset.serialNumber.toString().trim() != 'null') {
      uniqueIdentifier = asset.serialNumber.toString().trim();
    } else {
      uniqueIdentifier = asset.id;
    }

    assetDropdownItems = [
      {
        "id": asset.id,
        "name": uniqueIdentifier,
        "enable": true,
        "categoryId": asset.category.assetCategoryId ?? '',
        "assetName": asset.category.name ?? '',
      }
    ];

    selectedAssets = [asset.id];
    update([managerActionKey]);
  }

  Future<void> loadAssets() async {
    if (allocationData != null && allocationData!.data.asset != null) {
      loadAssetsFromAllocationData();
      update([managerActionKey]);
      return;
    }

    if (assetCategoryId == null || assetCategoryId!.isEmpty) return;

    isLoadingAssets = true;
    update([managerActionKey]);

    try {
      await addAllocationController.allocateAssetSerialNo(
        assetCategoryId: assetCategoryId,
        status: 'available',
        isActive: true,
      );

      final Map<String, Map<String, dynamic>> uniqueAssets = {};

      for (var item in addAllocationController.assetDropdownItems) {
        final id = item['id']?.toString();
        if (id != null && !uniqueAssets.containsKey(id)) {
          uniqueAssets[id] = Map<String, dynamic>.from(item);
        }
      }

      assetDropdownItems = uniqueAssets.values.toList();
    } catch (e) {
      // ToastServices.error('Error', 'Failed to load assets');
    } finally {
      isLoadingAssets = false;
      update([managerActionKey]);
    }
  }

  bool areAllLevelsCompleted() {
    final workflowData = assetsController.workflowTriggerResponseModel;
    if (workflowData == null || workflowData.data!.isEmpty) {
      return false;
    }

    final levels = workflowData.data!.first.levels;
    for (var level in levels!) {
      final status = level.status?.toLowerCase();

      final hasRejectedApprover = level.approvers!
          .any((approver) => approver.status?.toLowerCase() == 'rejected');

      if (hasRejectedApprover) {
        return false;
      }

      final allApproversCompleted = level.approvers!.every((approver) =>
          approver.status!.toLowerCase() == 'approved' ||
          approver.status!.toLowerCase() == 'completed');

      if (status != 'completed' && !allApproversCompleted) {
        return false;
      }
    }
    return true;
  }

  void setAssignedDate(DateTime date) {
    selectedAssignedDate = date;
    assignedDateController.text = DateTimeConversion.formatDateTime(date);
    update([managerActionKey]);
  }

  void addAssetDropdown(int quantity) {
    if (selectedAssets.length < quantity) {
      selectedAssets.add(null);
      update([managerActionKey]);
    }
  }

  void removeAssetDropdown(int index) {
    if (selectedAssets.length > 1) {
      selectedAssets.removeAt(index);
      update([managerActionKey]);
    }
  }

  void selectAsset(int index, String? value, int quantity) {
    if (value != null && value != "NA") {
      selectedAssets[index] = value;

      if (quantity > 1 &&
          index == selectedAssets.length - 1 &&
          selectedAssets.length < quantity) {
        selectedAssets.add(null);
      }
    } else {
      selectedAssets[index] = null;
    }
    update([managerActionKey]);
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
        update([managerActionKey]);
      }
    } catch (e) {
      ToastServices.error('Error', 'Failed to pick image');
    }
  }

  void clearImage() {
    selectedImageFile = null;
    update([managerActionKey]);
  }

  Future<void> saveAllocations() async {
    final requestDetails = newAssetsController.selectedAssetDetails;
    if (requestDetails == null || requestDetails.items.isEmpty) return;

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

    if (clientId == null || userId == null) {
      ToastServices.error('Error', 'Client ID or User ID not found');
      return;
    }

    if (selectedAssignedDate == null) {
      ToastServices.error('Error', 'Please select assigned date');
      return;
    }

    if (requestDetails == null || requestDetails.items.isEmpty) {
      ToastServices.error('Error', 'Request details not found');
      return;
    }

    final quantity = requestDetails.items.first.quantity;

    final validAssets = selectedAssets
        .where((asset) => asset != null && asset != "NA")
        .toList();

    if (validAssets.length != quantity) {
      ToastServices.error('Error', 'Please select all $quantity assets');
      formKey.currentState?.validate();
      return;
    }

    if (validAssets.isEmpty) {
      ToastServices.error('Error', 'Please select at least one asset');
      return;
    }

    isSaving = true;
    update([managerActionKey]);

    showLoadingDialog();

    try {
      final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');
      final assignedDateStr = dateFormatter.format(selectedAssignedDate!);

      final firstAssetData = assetDropdownItems.firstWhere(
        (asset) => asset['id'] == validAssets.first,
        orElse: () => {},
      );

      if (firstAssetData.isEmpty) {
        hideLoadingDialog();
        isSaving = false;
        update([managerActionKey]);
        ToastServices.error('Error', 'Invalid asset selection');
        return;
      }

      final List<String> assetIdArray = validAssets
          .map((assetId) {
            final assetData = assetDropdownItems.firstWhere(
              (asset) => asset['id'] == assetId,
              orElse: () => {},
            );
            return assetData['id'] as String?;
          })
          .where((id) => id != null)
          .cast<String>()
          .toList();

      final requestStatus = requestDetails.status.toLowerCase();
      final isUpdate = requestStatus == 'allocated';

      final Map<String, dynamic> assignAllocationData = {
        "asset_category_id": firstAssetData['categoryId'],
        "asset_id": assetIdArray,
        "asset_request_id": requestId,
        "assigned_date": assignedDateStr,
        "client_id": clientId,
        "is_active": true,
        "notes": notesController.text
            .trim(),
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
        hideLoadingDialog();
        isSaving = false;
        update([managerActionKey]);
        ToastServices.error('Error', 'Failed to assign asset');
        return;
      }

      await newAssetsController.getAssetRequestDetails(requestId ?? '');
      await assetsController.getAllRequiest();
      allocationData = null;
      await fetchAllocationData();

      hideLoadingDialog();
      ToastServices.dismissProgress();
      isSaving = false;
      update([managerActionKey]);
      ToastServices.success('Success', 'Assets allocated successfully');
    } catch (e) {
      hideLoadingDialog();
      ToastServices.dismissProgress();
      isSaving = false;
      update([managerActionKey]);
      ToastServices.error('Error', 'Failed to allocate assets');
    }
  }

  Future<void> fetchAllocationData() async {
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    final requestDetails = newAssetsController.selectedAssetDetails;

    if (clientId == null || requestId == null || requestDetails == null) {
      LoggerService.log('Missing required data for fetching allocation');
      return;
    }
  if (requestDetails.allocations == null || requestDetails.allocations.isEmpty) {
      LoggerService.log('No allocations found for this request');
      return;
    }

    isLoadingAllocation = true;
    update([managerActionKey]);

    try {
      final firstAllocation = requestDetails.allocations.first;
      String? allocationId;

      if (firstAllocation is Map<String, dynamic>) {
      allocationId = firstAllocation.id.toString() ?? 
                     firstAllocation.id.toString();
        LoggerService.log('Extracted allocation ID from map: $allocationId');
      } else {
        try {
          allocationId = (firstAllocation as dynamic).id?.toString();
      } catch (e) {
      }
      }

      if (allocationId == null || allocationId.isEmpty) {
        isLoadingAllocation = false;
        update([managerActionKey]);
        return;
      }

      allocationData = await _assetRepo.getAllocationsByRequestId(
        id: allocationId,
        clientId: clientId,
      );

      if (allocationData != null && allocationData!.success) {
      
        final allocation = allocationData!.data;

        if (allocation.notes.trim().isNotEmpty) {
          notesController.text = allocation.notes.trim();
        } else {
          notesController.text = '';
        }

        selectedAssignedDate = allocation.assignedDate;
        final DateFormat dateFormatter = DateFormat('dd/MM/yyyy');
      assignedDateController.text = dateFormatter.format(selectedAssignedDate!);

        loadAssetsFromAllocationData();
      } else {
        if (allocationData != null) {
          LoggerService.error('Error message: ${allocationData!.message}');
        }
      }
    } catch (e, stackTrace) {
      LoggerService.error('Error fetching allocation data: $e');
      LoggerService.error('Stack trace: $stackTrace');
      allocationData = null;
    } finally {
      isLoadingAllocation = false;
      update([managerActionKey]);
    }
  }

  void clearData() {
    notesController.clear();
    assignedDateController.clear();
    selectedAssignedDate = null;
    selectedAssets = [null];
    assetCategoryId = null;
    isSaving = false;
    isLoadingAssets = false;
    selectedImageFile = null;
    update([managerActionKey]);
  }
}

