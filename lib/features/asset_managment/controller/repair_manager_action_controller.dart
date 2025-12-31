
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/asset_request_details_model.dart';
import '../model/asset_user_response_model.dart';
import '../model/asset_allocation_response_model.dart';
import '../repo/asset_managment_repo.dart';
import '../repo/manager_action_repo.dart';
import 'new_assets_controller.dart';

class RepairManagerActionController extends GetxController {
  final String repairManagerActionKey = 'repair_manager_action_key';

  final IManagerActionRepo _managerActionRepo = ManagerActionRepo();
  final IAssetRepo _assetRepo = AssetRepo();
  final NewAssetsController newAssetsController = Get.find<NewAssetsController>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Text Controllers
  final TextEditingController issueDescriptionController = TextEditingController();
  final TextEditingController estimateCostController = TextEditingController();
  final TextEditingController assetConditionController = TextEditingController();
  final TextEditingController estimateTimeController = TextEditingController();

  // State variables
  String? selectedTechnicianId;
  String? selectedAssetId;
  String? selectedWarrantyStatus;
  DateTime? selectedEstimateTime;
  List<TextEditingController> partsRequiredControllers = [TextEditingController()];

  bool isSaving = false;
  bool isLoading = false;
  bool isLoadingRepairData = false;
  String? requestId;

  AssetUserResponseModel? assetUserResponseModel;
  AssetAllocationResponseModel? assetAllocationResponseModel;
  List<Map<String, dynamic>> technicianDropdownItems = [];
  List<Map<String, dynamic>> uniqueIdentifierDropdownItems = [];
  bool isLoadingUniqueIdentifiers = false;

  int technicianCurrentPage = 1;
  final int technicianPageLimit = 20;
  bool hasMoreTechnicians = true;
  bool isLoadingMoreTechnicians = false;

  List<Map<String, dynamic>> warrantyStatusOptions = [
    {"id": "under_warranty", "name": "Under Warranty"},
    {"id": "expired", "name": "Expired"},
    {"id": "not_applicable", "name": "Not Applicable"},
    {"id": "unknown", "name": "Unknown"},
  ];

  @override
  void onInit() {
    super.onInit();
    loadAssetUsers();
  }

  @override
  void onClose() {
    issueDescriptionController.dispose();
    estimateCostController.dispose();
    assetConditionController.dispose();
    estimateTimeController.dispose();
    for (var controller in partsRequiredControllers) {
      controller.dispose();
    }
    super.onClose();
  }

  void initializeData(String requestId) async {
    if (this.requestId != requestId) {
      clearData();
    }
    this.requestId = requestId;

    isLoadingRepairData = true;
    update([repairManagerActionKey]);

    try {
      await loadAssetUsers();
      await loadUniqueIdentifiers();
    } catch (e) {
      LoggerService.error('Error initializing repair manager action: $e');
    } finally {
      isLoadingRepairData = false;
      update([repairManagerActionKey]);
    }
  }

  Future<void> loadAssetUsers({bool loadMore = false}) async {
    try {
      if (loadMore) {
        if (isLoadingMoreTechnicians || !hasMoreTechnicians) return;
        isLoadingMoreTechnicians = true;
      } else {
        isLoading = true;
        technicianCurrentPage = 1;
        technicianDropdownItems.clear();
        hasMoreTechnicians = true;
      }
      
      update([repairManagerActionKey]);

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null) {
        isLoading = false;
        isLoadingMoreTechnicians = false;
        update([repairManagerActionKey]);
        return;
      }

 assetUserResponseModel = await _assetRepo.getAllAssetUsers(
        clientId: clientId,
        page: technicianCurrentPage,
        limit: technicianPageLimit,
      );

      if (assetUserResponseModel?.data != null && assetUserResponseModel!.data.isNotEmpty) {

        for (final user in assetUserResponseModel!.data) {
          final firstName = user.firstName ?? '';
          final lastName = user.lastName ?? '';
          final fullName = '$firstName $lastName'.trim();
          final userId = user.id;

          if (fullName.isNotEmpty && userId.isNotEmpty) {
            final exists = technicianDropdownItems.any((item) => item['id'] == userId);
            if (!exists) {
              technicianDropdownItems.add({
                "id": userId,
                "name": fullName,
                "enable": true,
              });
            }
          }
        }
        if (assetUserResponseModel!.data.length < technicianPageLimit) {
          hasMoreTechnicians = false;
        } else {
          hasMoreTechnicians = true;
        }

      } else {
        hasMoreTechnicians = false;
      }
    } catch (e) {
      if (!loadMore) {
        ToastServices.error('Error', 'Failed to load users: $e');
      }
    } finally {
      isLoading = false;
      isLoadingMoreTechnicians = false;
      update([repairManagerActionKey]);
    }
  }

  Future<void> loadMoreTechnicians() async {
    if (!hasMoreTechnicians || isLoadingMoreTechnicians) return;
    
    technicianCurrentPage++;
    await loadAssetUsers(loadMore: true);
  }

  Future<void> loadUniqueIdentifiers() async {
    final requestDetails = newAssetsController.selectedAssetDetails;
    if (requestDetails == null || requestDetails.items.isEmpty) {
      return;
    }

    final assetcategoryId = requestDetails.items.first.assetCategory.assetCategoryId;
    if (assetcategoryId.isEmpty) {
      return;
    }

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

    if (clientId == null) {
      return;
    }

    if (userId == null) {
      return;
    }

    isLoadingUniqueIdentifiers = true;
    update([repairManagerActionKey]);

    try {
      LoggerService.info('Loading unique identifiers for asset category: $assetcategoryId');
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
      uniqueIdentifierDropdownItems.clear();
    } finally {
      isLoadingUniqueIdentifiers = false;
      update([repairManagerActionKey]);
    }
  }

  void setEstimateTime(DateTime date) {
    selectedEstimateTime = date;
    final DateFormat dateFormatter = DateFormat('MM/dd/yyyy');
    estimateTimeController.text = dateFormatter.format(date);
    update([repairManagerActionKey]);
  }

  void addPartsRequiredField() {
    partsRequiredControllers.add(TextEditingController());
    update([repairManagerActionKey]);
  }

  void removePartsRequiredField(int index) {
    if (partsRequiredControllers.length > 1) {
      partsRequiredControllers[index].dispose();
      partsRequiredControllers.removeAt(index);
      update([repairManagerActionKey]);
    }
  }

  void setTechnician(String? technicianId) {
    selectedTechnicianId = technicianId;
    update([repairManagerActionKey]);
  }

  void setWarrantyStatus(String? status) {
    selectedWarrantyStatus = status;
    update([repairManagerActionKey]);
  }

  Future<void> saveRepairAssetRequestDetail() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null) {
      ToastServices.error('Error', 'Client ID not found');
      return;
    }

    if (selectedAssetId == null || selectedAssetId!.isEmpty) {
      ToastServices.error('Error', 'Please select an asset');
      return;
    }

    if (selectedEstimateTime == null) {
      ToastServices.error('Error', 'Please select estimate time');
      return;
    }

    if (issueDescriptionController.text.trim().isEmpty) {
      ToastServices.error('Error', 'Please enter issue description');
      return;
    }

    isSaving = true;
    update([repairManagerActionKey]);
    showLoadingDialog();

    try {
      final partsRequired = partsRequiredControllers
          .map((controller) => controller.text.trim())
          .where((text) => text.isNotEmpty)
          .toList();

      final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');
      final estimateTimeStr = dateFormatter.format(selectedEstimateTime!);

      final Map<String, dynamic> data = {
        "asset_request_id": requestId,
        "asset_id": selectedAssetId,
        "description": issueDescriptionController.text.trim(),
        "estimate_time": estimateTimeStr,
        "estimate_cost": estimateCostController.text.trim().isEmpty
            ? "0"
            : estimateCostController.text.trim(),
        "parts_required": partsRequired,
        "condition": assetConditionController.text.trim(),
        "warranty_status": selectedWarrantyStatus ?? "unknown",
        "assigned_to": selectedTechnicianId ?? "",
      };

      final response = await _managerActionRepo.repairAssetRequestDetail(
        clientId: clientId,
        data: data,
      );

      if (response["success"] == true) {
        hideLoadingDialog();
        isSaving = false;
        update([repairManagerActionKey]);
        ToastServices.success('Success',
            response["message"] ?? 'Repair request saved successfully');
      } else {
        hideLoadingDialog();
        isSaving = false;
        update([repairManagerActionKey]);
        ToastServices.error(
            'Error', response["message"] ?? 'Failed to save repair request');
      }
    } catch (e) {
      hideLoadingDialog();
      isSaving = false;
      update([repairManagerActionKey]);
      ToastServices.error('Error', 'Failed to save repair request: $e');
    }
  }

  void clearData() {
    issueDescriptionController.clear();
    estimateCostController.clear();
    assetConditionController.clear();
    estimateTimeController.clear();
    for (var controller in partsRequiredControllers) {
      controller.dispose();
    }
    partsRequiredControllers = [TextEditingController()];
    selectedTechnicianId = null;
    selectedAssetId = null;
    selectedWarrantyStatus = null;
    selectedEstimateTime = null;
    uniqueIdentifierDropdownItems.clear();
     technicianCurrentPage = 1;
    hasMoreTechnicians = true;
    
    update([repairManagerActionKey]);
  }
}