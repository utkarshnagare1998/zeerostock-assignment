import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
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
  final TextEditingController technicianSearchController = TextEditingController();
  final FocusNode technicianFocusNode = FocusNode();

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
  bool isTechnicianListVisible = false;
  Timer? _technicianDebounce;
  bool showNoTechniciansMessage = false;

  void toggleTechnicianVisibility() {
    isTechnicianListVisible = !isTechnicianListVisible;
    update([repairManagerActionKey]);
  }

  void setTechnicianVisibility(bool visible) {
    isTechnicianListVisible = visible;
    update([repairManagerActionKey]);
  }

  void setShowNoTechniciansMessage(bool value) {
    if (showNoTechniciansMessage == value) return;
    showNoTechniciansMessage = value;
    update([repairManagerActionKey]);
  }

  void onTechnicianSearchChanged(String query) {
    if (_technicianDebounce?.isActive ?? false) _technicianDebounce!.cancel();
    _technicianDebounce = Timer(const Duration(milliseconds: 500), () {
      loadAssetUsers(search: query);
    });
    update([repairManagerActionKey]);
  }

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
  bool showNoAssetsMessage = false;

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
    clearData(); 
    issueDescriptionController.dispose();
    estimateCostController.dispose();
    assetConditionController.dispose();
    estimateTimeController.dispose();
    for (var controller in partsRequiredControllers) {
      controller.dispose();
    }
    technicianSearchController.dispose();
    technicianFocusNode.dispose();
    _technicianDebounce?.cancel();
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

  Future<void> loadAssetUsers({bool loadAll = false, String? search}) async {
  try {
    final hasSearch = search != null && search.isNotEmpty;
    
    if (!hasSearch && hasLoadedAllTechnicians && !loadAll && allTechnicianItems.isNotEmpty) {
      technicianDropdownItems = allTechnicianItems.take(20).toList();
      update([repairManagerActionKey]);
      return;
    }

    if (!hasSearch && hasLoadedAllTechnicians && loadAll && allTechnicianItems.isNotEmpty) {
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

    LoggerService.info('Loading technicians for client: $clientId (loadAll: $loadAll, search: $search)');

    final Map<String, dynamic> queryParams = {
      if (hasSearch) 'k': search,
    };

    assetUserResponseModel = await _assetRepo.getAllAssetUsers(
      clientId: clientId, page: 1, limit: hasSearch ? 100 : 20,
      data: queryParams,
    );
    if (assetUserResponseModel != null) {
      if (assetUserResponseModel!.data.isNotEmpty) {
        LoggerService.info(' First user: ${assetUserResponseModel!.data.first.firstName} ${assetUserResponseModel!.data.first.lastName}');
      }
    }
    allTechnicianItems.clear();
    technicianDropdownItems.clear();

    if (assetUserResponseModel?.data != null && assetUserResponseModel!.data.isNotEmpty) {
      final Set<String> seenIds = {};
      for (final user in assetUserResponseModel!.data) {
        final userId = user.id;
        if (userId.isEmpty || seenIds.contains(userId)) continue;
        
        seenIds.add(userId);
        final firstName = user.firstName.trim();
        final lastName = user.lastName.trim();

        String fullName;
        if (firstName.isNotEmpty && lastName.isNotEmpty) {
          fullName = '$firstName $lastName';
        } else if (firstName.isNotEmpty) {
          fullName = firstName;
        } else if (lastName.isNotEmpty) {
          fullName = lastName;
        } else {
          fullName = user.email.isNotEmpty 
              ? user.email 
              : 'User ${userId.substring(0, 8)}';
        }

        allTechnicianItems.add({
          "id": userId,
          "name": fullName,
          "enable": true,
        });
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
}  Future<void> loadAllTechnicians() async {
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

      if (response != null) {
        repairData = response;
        final detail = response.detail;
        repairRequestStatus = detail.status.toLowerCase().trim();
        hasExistingData = true;

      if (detail.description != null && detail.description.toString().trim().isNotEmpty) {
           issueDescriptionController.text = detail.description.toString();
        }
        
        if (detail.estimateCost.toString().trim().isNotEmpty) {
            estimateCostController.text = detail.estimateCost.toString();
        }
        
        if (detail.condition.toString().trim().isNotEmpty) {
            assetConditionController.text = detail.condition.toString();
        }

        if ((detail.description == null || detail.description.toString().isEmpty) && issueDescriptionController.text.isEmpty) {
          final requestDetails = newAssetsController.selectedAssetDetails;
          if (requestDetails != null && requestDetails.description != null) {
            final description = requestDetails.description.toString();
            if (description.isNotEmpty && description != 'null') {
              issueDescriptionController.text = description;
            }
          }
        }

        if (detail.estimateTime != null) {
          if (detail.estimateTime is DateTime) {
            selectedEstimateTime = detail.estimateTime;
          } else if (detail.estimateTime is String) {
            try {
              selectedEstimateTime = DateTime.parse(detail.estimateTime.toString());
            } catch (e) {
              LoggerService.error('Error parsing estimateTime: $e');
            }
          }

          if (selectedEstimateTime != null) {
            final DateFormat dateFormatter = DateFormat('MM/dd/yyyy');
            estimateTimeController.text =
                DateTimeConversion.formatBackendDateWithIST(selectedEstimateTime.toString());
          }
        }

        if (detail.assignedTo != null &&
            detail.assignedTo.toString().isNotEmpty) {
          selectedTechnicianId = detail.assignedTo.toString();
          final technician = allTechnicianItems.firstWhere(
            (item) => item['id'].toString() == selectedTechnicianId,
            orElse: () => {"name": ""},
          );
          technicianSearchController.text = technician['name'] ?? '';
        }

        if (detail.warrantyStatus != null &&
            detail.warrantyStatus.toString().isNotEmpty) {
          final String statusStr = detail.warrantyStatus.toString();
          final bool isValid = warrantyStatusOptions.any((opt) => opt['id'] == statusStr);
          selectedWarrantyStatus = isValid ? statusStr : "unknown";
        }

        if ((detail.partsRequired is List) && (detail.partsRequired as List).isNotEmpty) {
          for (var controller in partsRequiredControllers) {
            controller.dispose();
          }
          partsRequiredControllers = (detail.partsRequired as List)
              .map((part) => TextEditingController(text: part.toString()))
              .toList();
        }

        if ((detail.asset as List).isNotEmpty) {
          final List<String?> rawAssetIds = detail.asset.map<String?>((asset) => asset.id as String?).toList();
          final Set<String?> seenAssetIds = {};
          selectedAssetIds = [];
          for (var id in rawAssetIds) {
            if (id != null && !seenAssetIds.contains(id)) {
              seenAssetIds.add(id);
              selectedAssetIds.add(id);
            }
          }
          if (selectedAssetIds.isEmpty) selectedAssetIds = [null];
          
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
              if (asset.uniqueIdentifier != null && asset.uniqueIdentifier.isNotEmpty) {
                uniqueIdentifier = asset.uniqueIdentifier.trim();
              } else if (asset.serialNumber != null &&
                  asset.serialNumber.toString().trim().isNotEmpty) {
                uniqueIdentifier = asset.serialNumber.toString().trim();
              } else {
                uniqueIdentifier = assetId;
              }

              final assetTypeName = (asset.categorySubType != null &&
                      asset.categorySubType.toString().isNotEmpty &&
                      asset.categorySubType.toString() != 'null')
                  ? '${asset.categoryName} - ${asset.categorySubType}'
                  : asset.categoryName;

              uniqueAssets[assetId] = {
                "id": assetId,
                "name": uniqueIdentifier,
                "enable": true,
                "categoryId": asset.id,
                "assetName": assetTypeName,
              };
            }
          }

          uniqueIdentifierDropdownItems = uniqueAssets.values.toList();
        }

        update([repairManagerActionKey]);
      } else {
        
        if (repairRequestStatus == 'in_progress' || repairRequestStatus == 'repaired') {
           hasExistingData = true;
           update([repairManagerActionKey]);
           return;
        }

        final requestDetails = newAssetsController.selectedAssetDetails;
        if (requestDetails != null) {
          final requestStatus = requestDetails.status.toString().toLowerCase().trim();

          if (requestStatus == 'repaired' && requestDetails.allocations.isNotEmpty) {
            repairRequestStatus = requestStatus;
            hasExistingData = true;
          } else {
            repairRequestStatus = null;
            hasExistingData = false;

            if (requestDetails.allocations.isNotEmpty) {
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

                if (!uniqueAssets.containsKey(assetId)) {
                  String uniqueIdentifier;
                  if (asset.uniqueIdentifier.toString().isNotEmpty) {
                    uniqueIdentifier = asset.uniqueIdentifier.toString();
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
                    "assetName": asset.assetCategory.name ,
                  };
                }
              }
              uniqueIdentifierDropdownItems = uniqueAssets.values.toList();
            }

            if (requestDetails.description != null &&
                requestDetails.description.toString().trim().isNotEmpty &&
                issueDescriptionController.text.isEmpty) {
              issueDescriptionController.text =
                  requestDetails.description.toString();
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
      update([repairManagerActionKey]);
    }
  }
  Future<void> loadUniqueIdentifiers() async {
    showNoAssetsMessage = false;
    update([repairManagerActionKey]);
    final requestDetails = newAssetsController.selectedAssetDetails;
    if (requestDetails == null || requestDetails.items.isEmpty) {
      return;
    }

    final assetcategoryId = requestDetails.items.first.assetCategory.assetCategoryId;
    if (assetcategoryId.toString().isEmpty) {
      return;
    }

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

    if (clientId == null) {
      return;
    }

    isLoadingUniqueIdentifiers = true;
    update([repairManagerActionKey]);

    try {
      LoggerService.info('Loading unique identifiers for asset category: $assetcategoryId, userId: ${requestDetails.userId}');
      assetAllocationResponseModel = await _assetRepo.getAssetAllocationsByRequestId(
        assetCategoryId: assetcategoryId.toString(),
        clientId: clientId,
        page: 1,
        limit: 100,
        status: 'allocated',
        userId: requestDetails.userId,
      );

      uniqueIdentifierDropdownItems.clear();

      if (assetAllocationResponseModel != null &&
          assetAllocationResponseModel!.data.isNotEmpty) {
        final Map<String, Map<String, dynamic>> uniqueAssets = {};

        for (var datum in assetAllocationResponseModel!.data) {
          final asset = datum.asset;

          String displayName;
          if ((asset.uniqueIdentifier?.isNotEmpty ?? false) &&
              asset.uniqueIdentifier!.trim() != 'null') {
            displayName = asset.uniqueIdentifier!.trim();
          } else if (asset.serialNumber != null &&
              asset.serialNumber.toString().trim().isNotEmpty &&
              asset.serialNumber.toString().trim() != 'null') {
            displayName = asset.serialNumber.toString().trim();
          } else {
            displayName = datum.assetId;
          }

          final assetCat = asset.assetCategory;
          final assetTypeName = assetCat == null
              ? datum.assetId
              : ((assetCat.subType?.toString().isNotEmpty ?? false) &&
                      assetCat.subType.toString() != 'null')
                  ? '${assetCat.name} - ${assetCat.subType}'
                  : assetCat.name;

          if (!uniqueAssets.containsKey(datum.assetId)) {
            uniqueAssets[datum.assetId] = {
              "id": datum.assetId,
              "name": displayName,
              "enable": true,
              "categoryId": assetCat?.assetCategoryId ?? "",
              "assetName": assetTypeName,
            };
          }
        }

        uniqueIdentifierDropdownItems = uniqueAssets.values.toList();
        LoggerService.info('Loaded ${uniqueIdentifierDropdownItems.length} unique identifiers');
      } else {
        LoggerService.info('No allocation data found for unique identifiers');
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
    estimateTimeController.text = DateTimeConversion.formatBackendDateWithIST(date.toString());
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

  void setTechnician(String? technicianId, {String? technicianName}) {
    selectedTechnicianId = technicianId;
    if (technicianName != null) {
      technicianSearchController.text = technicianName;
    }
    update([repairManagerActionKey]);
  }

  void setWarrantyStatus(String? status) {
    selectedWarrantyStatus = status;
    update([repairManagerActionKey]);
  }

  void setShowNoAssetsMessage(bool value) {
    if (showNoAssetsMessage == value) return;
    showNoAssetsMessage = value;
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
          .where((text) => text.toString().isNotEmpty)
          .toList();

      final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');
      final estimateTimeStr = dateFormatter.format(selectedEstimateTime!);

      final Map<String, dynamic> data = {
        "asset_request_id": requestId,
        "asset_id": selectedAssets,
        "asset_ids": selectedAssets,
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
        "status": "in_progress",
        "request_type": "repair"
      };

      final response = await _managerActionRepo.repairAssetRequestDetail(
        clientId: clientId,
        data: data,
      );

    if (response["success"] == true) {
      repairRequestStatus = "in_progress";
      hasExistingData = true;

      update([repairManagerActionKey]);

      final String? assetId = selectedAssets.isNotEmpty ? selectedAssets.first?.toString() : null;
      final String? requesterId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
      await _managerActionRepo.markAssetAsRepaired(
        clientId: clientId,
        requestId: requestId!,
        assetId: assetId,
        requesterId: requesterId,
      );

      await newAssetsController.getAssetRequestDetails(requestId!);

      await loadRepairData(forceReload: true);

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
    LoggerService.error('Error saving repair request: $e');
    ToastServices.error('Error', 'Failed to save repair request: $e');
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
      final selectedAssets = selectedAssetIds
          .where((id) => id != null && id.toString().isNotEmpty)
          .toList();
      final String? assetId = selectedAssets.isNotEmpty
          ? selectedAssets.first?.toString()
          : selectedAssetId;
      final String? requesterId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      final response = await _managerActionRepo.markAssetAsRepaired(
        clientId: clientId,
        requestId: requestId!,
        assetId: assetId,
        requesterId: requesterId,
      );

      if (response["success"] == true) {
        hideLoadingDialog();
        isMarkingAsRepaired = false;
        repairRequestStatus = "repaired";
        hasExistingData = true;
        
        if (repairData != null) {
          repairData!.detail.status = "repaired";
        }
        
        update([repairManagerActionKey]);
        
        await newAssetsController.getAssetRequestDetails(requestId!);
        
        await loadRepairData(forceReload: true);
        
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
    technicianSearchController.clear();
    selectedTechnicianId = null;
    selectedAssetId = null;
    selectedWarrantyStatus = null;
    selectedEstimateTime = null;
    uniqueIdentifierDropdownItems.clear();
    selectedAssetIds = [null];
    repairRequestStatus = null;
    hasExistingData = false;
    repairData = null;
    showNoAssetsMessage = false;
    showNoTechniciansMessage = false;
    update([repairManagerActionKey]);
  }
}
