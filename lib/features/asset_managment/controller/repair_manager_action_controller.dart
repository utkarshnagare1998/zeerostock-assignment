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
import '../model/repair_asset_request_detail_response.dart';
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
  bool isMarkingAsRepaired = false;
  String? requestId;
  String? repairRequestStatus;
  bool hasExistingData = false;
  RepairAssetRequestDetailResponse? repairData;
  bool _isInitializing = false;

  List<String?> selectedAssetIds = [null];

  void addAssetField() {
    selectedAssetIds.add(null);
    update([repairManagerActionKey]);
  }

  void removeAssetField(int index) {
    if (selectedAssetIds.length > 1) {
      selectedAssetIds.removeAt(index);
      update([repairManagerActionKey]);
    }
  }

  AssetUserResponseModel? assetUserResponseModel;
  AssetAllocationResponseModel? assetAllocationResponseModel;
  List<Map<String, dynamic>> technicianDropdownItems = [];
  List<Map<String, dynamic>> allTechnicianItems = [];
  List<Map<String, dynamic>> uniqueIdentifierDropdownItems = [];
  bool isLoadingUniqueIdentifiers = false;
  bool hasLoadedAllTechnicians = false;

  List<Map<String, dynamic>> warrantyStatusOptions = [
    {"id": "under_warranty", "name": "Under Warranty"},
    {"id": "expired", "name": "Expired"},
    {"id": "not_applicable", "name": "Not Applicable"},
    {"id": "unknown", "name": "Unknown"},
  ];

  @override
  void onInit() {
    super.onInit();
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
  int get maxAssetFields {
    final requestDetails = newAssetsController.selectedAssetDetails;
    return requestDetails?.items.first.quantity ?? 1;
  }

  bool get canAddMoreAssets => selectedAssetIds.length < maxAssetFields;

  void setAsset(int index, String? assetId) {
    if (index < selectedAssetIds.length) {
      selectedAssetIds[index] = assetId;

      if (index == selectedAssetIds.length - 1 &&
          assetId != null &&
          canAddMoreAssets) {
        addAssetField();
      }

      update([repairManagerActionKey]);
    }
  }

  List<Map<String, dynamic>> getAvailableIdentifiers(int currentIndex) {
    final selectedIds = selectedAssetIds
        .asMap()
        .entries
        .where((entry) => entry.key != currentIndex && entry.value != null)
        .map((entry) => entry.value)
        .toSet();

    return uniqueIdentifierDropdownItems
        .where((item) => !selectedIds.contains(item['id']?.toString()))
        .toList();
  }

  void initializeData(String requestId) async {
    if (_isInitializing && this.requestId == requestId) {
      return;
    }

    if (this.requestId == requestId && hasExistingData && !isLoadingRepairData) {
      return;
    }

    if (this.requestId != requestId) {
      clearData();
    }
    this.requestId = requestId;

    _isInitializing = true;
    isLoadingRepairData = true;
    update([repairManagerActionKey]);

    try {
      await loadAssetUsers(loadAll: false);
      await loadUniqueIdentifiers();
      await loadRepairData();
      if (!hasExistingData) {
        final requestDetails = newAssetsController.selectedAssetDetails;
        if (requestDetails != null && requestDetails.description != null) {
          final description = requestDetails.description.toString();
          if (description.isNotEmpty && description != 'null') {
            issueDescriptionController.text = description;
          }
        }
      }

      final quantity = newAssetsController.selectedAssetDetails?.items.first.quantity ?? 1;
    } catch (e, stackTrace) {
      LoggerService.error('Stack trace: $stackTrace');
    } finally {
      _isInitializing = false;
      isLoadingRepairData = false;
      update([repairManagerActionKey]);
    }
  }

  Future<void> loadAssetUsers({bool loadAll = false}) async {
    try {
    if (hasLoadedAllTechnicians && !loadAll && allTechnicianItems.isNotEmpty) {
        technicianDropdownItems = allTechnicianItems.take(20).toList();
        update([repairManagerActionKey]);
        return;
      }

      if (hasLoadedAllTechnicians && loadAll && allTechnicianItems.isNotEmpty) {
        technicianDropdownItems = allTechnicianItems;
        update([repairManagerActionKey]);
        return;
      }

      isLoading = true;
      update([repairManagerActionKey]);

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null) {
        isLoading = false;
        update([repairManagerActionKey]);
        LoggerService.error('Client ID is null');
        return;
      }

    LoggerService.info('Loading technicians for client: $clientId (loadAll: $loadAll)');

      assetUserResponseModel = await _assetRepo.getAllAssetUsers(
        clientId: clientId,
      );

      allTechnicianItems.clear();
      technicianDropdownItems.clear();

    if (assetUserResponseModel?.data != null && assetUserResponseModel!.data.isNotEmpty) {
      
        for (final user in assetUserResponseModel!.data) {
          final firstName = (user.firstName ?? '').trim();
          final lastName = (user.lastName ?? '').trim();
          final userId = user.id;

          String fullName;
          if (firstName != null &&
              firstName.toString().isNotEmpty &&
              lastName != null &&
              lastName.toString().isNotEmpty) {
            fullName = '$firstName $lastName';
          } else if (firstName != null && firstName.toString().isNotEmpty) {
            fullName = firstName;
          } else if (lastName != null && lastName.toString().isNotEmpty) {
            fullName = lastName;
          } else {
            fullName = (user.email != null && user.email.toString().isNotEmpty)
                ? user.email
                : 'User ${userId.substring(0, 8)}';
          }

          if (userId != null && userId.toString().isNotEmpty) {
            allTechnicianItems.add({
              "id": userId,
              "name": fullName,
              "enable": true,
            });
          }
        }


        if (loadAll) {
          technicianDropdownItems = allTechnicianItems;
          hasLoadedAllTechnicians = true;
        } else {
          technicianDropdownItems = allTechnicianItems.take(20).toList();
        }
      } else {
        technicianDropdownItems.clear();
        allTechnicianItems.clear();
      }
    } catch (e) {
      ToastServices.error('Error', 'Failed to load users: $e');
      technicianDropdownItems.clear();
      allTechnicianItems.clear();
    } finally {
      isLoading = false;
      update([repairManagerActionKey]);
      update();
    }
  }

  Future<void> loadAllTechnicians() async {
    if (!hasLoadedAllTechnicians) {
      await loadAssetUsers(loadAll: true);
    }
  }
  Future<void> loadRepairData({bool forceReload = false}) async {
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null || requestId == null) {
      return;
    }

  if (!forceReload && hasExistingData && repairData != null && this.requestId == requestId) {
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
        repairRequestStatus = detail.status.toLowerCase().trim();
        hasExistingData = true;

        issueDescriptionController.clear();
        estimateCostController.clear();
        assetConditionController.clear();
        estimateTimeController.clear();

        issueDescriptionController.text = detail.description;
        estimateCostController.text = detail.estimateCost;
        assetConditionController.text = detail.condition;

        if (detail.estimateTime != null) {
          selectedEstimateTime = detail.estimateTime;
          final DateFormat dateFormatter = DateFormat('MM/dd/yyyy');
        estimateTimeController.text = dateFormatter.format(detail.estimateTime);
        }

        if (detail.assignedTo != null &&
            detail.assignedTo.toString().isNotEmpty) {
          selectedTechnicianId = detail.assignedTo;
        }

        if (detail.warrantyStatus != null &&
            detail.warrantyStatus.toString().isNotEmpty) {
          selectedWarrantyStatus = detail.warrantyStatus;
        }

        if (detail.partsRequired != null && detail.partsRequired.isNotEmpty) {
          for (var controller in partsRequiredControllers) {
            controller.dispose();
          }
          partsRequiredControllers = detail.partsRequired
              .map((part) => TextEditingController(text: part))
              .toList();
        }

        if (detail.asset != null && (detail.asset as List).isNotEmpty) {
          selectedAssetIds = detail.asset.map((asset) => asset.id).toList();
          if (selectedAssetIds.isNotEmpty) {
            selectedAssetId = selectedAssetIds.first;
          }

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
                  asset.serialNumber.toString().trim().isNotEmpty) {
                uniqueIdentifier = asset.serialNumber.toString().trim();
              } else {
                uniqueIdentifier = assetId;
              }

              uniqueAssets[assetId] = {
                "id": assetId,
                "name": uniqueIdentifier,
                "enable": true,
                "categoryId": asset.id ?? '',
                "assetName": asset.categoryName ?? '',
              };
            }
          }

          uniqueIdentifierDropdownItems = uniqueAssets.values.toList();
        }

        update([repairManagerActionKey]);
      } else {
        // NO repair detail exists yet
        final requestDetails = newAssetsController.selectedAssetDetails;
        if (requestDetails != null) {
        final requestStatus = requestDetails.status.toString().toLowerCase().trim();

        if (requestStatus == 'repaired' && requestDetails.allocations.isNotEmpty) {
            repairRequestStatus = requestStatus;
            hasExistingData = false;

          } else {
            repairRequestStatus = null;
            hasExistingData = false;

            if (requestDetails.allocations != null &&
                requestDetails.allocations.isNotEmpty) {
              final allocationAssetIds = requestDetails.allocations
                  .map((allocation) => allocation.assetId)
                  .toList();
              selectedAssetIds = allocationAssetIds.isNotEmpty
                  ? allocationAssetIds.cast<String?>()
                  : [null];

              if (selectedAssetIds.isNotEmpty) {
                selectedAssetId = selectedAssetIds.first;
              }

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
                  if (asset.uniqueIdentifier != null &&
                      asset.uniqueIdentifier.toString().isNotEmpty) {
                    uniqueIdentifier = asset.uniqueIdentifier.trim();
                  } else if (asset.serialNumber != null &&
                      asset.serialNumber.toString().isNotEmpty) {
                    uniqueIdentifier = asset.serialNumber.toString().trim();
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

              if (requestDetails.description != null &&
                  requestDetails.description.toString().trim().isNotEmpty) {
                issueDescriptionController.text =
                    requestDetails.description.toString();
              }
            }
          }
        } else {
          hasExistingData = false;
          repairData = null;
          repairRequestStatus = null;
        }

        update([repairManagerActionKey]);
      }
    } catch (e) {
      LoggerService.error('Error loading repair data: $e');
      hasExistingData = false;
      repairData = null;
      repairRequestStatus = null;
      update([repairManagerActionKey]);
    }
  }
  Future<void> loadUniqueIdentifiers() async {
    final requestDetails = newAssetsController.selectedAssetDetails;
    if (requestDetails == null || requestDetails.items.isEmpty) {
      return;
    }

    final assetcategoryId = requestDetails.items.first.assetCategory.assetCategoryId;
    if (assetcategoryId.toString().isEmpty) {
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
              assetCategoryId: assetcategoryId.toString(),
              clientId: clientId,
              page: 1,
              limit: 100,
        status: 'allocated'
      );

      uniqueIdentifierDropdownItems.clear();

      if (assetAllocationResponseModel != null &&
          assetAllocationResponseModel!.data != null &&
          (assetAllocationResponseModel!.data as List).isNotEmpty) {
        final Map<String, Map<String, dynamic>> uniqueAssets = {};

        for (var datum in assetAllocationResponseModel!.data) {
          final asset = datum.asset;
          if (asset != null) {
            String uniqueIdentifier;
            if (asset.uniqueIdentifier != null &&
                asset.uniqueIdentifier.toString().isNotEmpty) {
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

    final selectedAssets = selectedAssetIds
        .where((id) => id != null && id.toString().isNotEmpty)
        .toList();

    if (selectedAssets.isEmpty) {
      ToastServices.error('Error', 'Please select at least one asset');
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
          .where((text) => text != null && text.toString().isNotEmpty)
          .toList();

      final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');
      final estimateTimeStr = dateFormatter.format(selectedEstimateTime!);

      final Map<String, dynamic> data = {
        "asset_request_id": requestId,
        "asset_id": selectedAssets,
        "description": issueDescriptionController.text.trim(),
        "estimate_time": estimateTimeStr,
        "estimate_cost": estimateCostController.text.trim().isEmpty
            ? "0"
            : estimateCostController.text.trim(),
        "parts_required": partsRequired,
        "condition": assetConditionController.text.trim(),
        "warranty_status": selectedWarrantyStatus ?? "unknown",
        "assigned_to": selectedTechnicianId ?? "",
        "reason": "",
        "status": "in_progress"
      };

      final response = await _managerActionRepo.repairAssetRequestDetail(
        clientId: clientId,
        data: data,
      );

      if (response["success"] == true) {
        hideLoadingDialog();
        isSaving = false;
        repairRequestStatus = "in_progress";
        hasExistingData = true;
        await newAssetsController.getAssetRequestDetails(requestId!);
        await loadRepairData(forceReload: true);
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
      return ;
    }
  }

  Future<bool> markAsRepaired() async {
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null) {
      ToastServices.error('Error', 'Client ID not found');
      return false;
    }

    if (requestId == null || requestId!.isEmpty) {
      ToastServices.error('Error', 'Request ID not found');
      return false;
    }

    isMarkingAsRepaired = true;
    update([repairManagerActionKey]);
    showLoadingDialog();

    try {
      final response = await _managerActionRepo.markAssetAsRepaired(
        clientId: clientId,
        requestId: requestId!,
      );

      if (response["success"] == true) {
        hideLoadingDialog();
        isMarkingAsRepaired = false;
        repairRequestStatus = "repaired";
        hasExistingData = true;
        await newAssetsController.getAssetRequestDetails(requestId!);
        await loadRepairData();
        update([repairManagerActionKey]);
        ToastServices.success('Success',
            response["message"] ?? 'Asset marked as repaired successfully');
        return true;
      } else {
        hideLoadingDialog();
        isMarkingAsRepaired = false;
        update([repairManagerActionKey]);
        ToastServices.error(
            'Error', response["message"] ?? 'Failed to mark asset as repaired');
        return false;
      }
    } catch (e) {
      hideLoadingDialog();
      isMarkingAsRepaired = false;
      update([repairManagerActionKey]);
      ToastServices.error('Error', 'Failed to mark asset as repaired: $e');
      return false;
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
    selectedAssetIds = [null];
    repairRequestStatus = null;
    hasExistingData = false;
    repairData = null;
    update([repairManagerActionKey]);
  }
}