import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/asset_user_response_model.dart';
import '../model/repair_asset_request_detail_response.dart';
import '../repo/asset_managment_repo.dart';
import '../repo/manager_action_repo.dart';
import 'new_assets_controller.dart';
import 'assets_requiest_controller.dart';

class RepairManagerActionController extends GetxController {
  final String repairManagerActionKey = 'repair_manager_action_key';

  final IManagerActionRepo _managerActionRepo = ManagerActionRepo();
  final IAssetRepo _assetRepo = AssetRepo();
  final NewAssetsController newAssetsController = Get.find<NewAssetsController>();
  final AssetsController assetsController = Get.find<AssetsController>();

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
  
  RepairAssetRequestDetailResponse? repairData;
  AssetUserResponseModel? assetUserResponseModel;
  List<Map<String, dynamic>> technicianDropdownItems = [];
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
    await loadRepairData();
    update([repairManagerActionKey]);
  }

  Future<void> loadAssetUsers() async {
    try {
      isLoading = true;
      update([repairManagerActionKey]);
      
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null) return;

      assetUserResponseModel = await _assetRepo.getAllAssetUsers(clientId: clientId);
      
      technicianDropdownItems = [];
      if (assetUserResponseModel?.data != null) {
        for (final user in assetUserResponseModel!.data!) {
          final firstName = user.firstName ?? '';
          final lastName = user.lastName ?? '';
          final fullName = '$firstName $lastName'.trim();
          final userId = user.id;

          if (fullName.isNotEmpty && userId != null) {
            technicianDropdownItems.add({
              "id": userId,
              "name": fullName,
                "enable": true,
            });
          }
        }
      }
    } catch (e) {
      ToastServices.error('Error', 'Failed to load users');
    } finally {
      isLoading = false;
      update([repairManagerActionKey]);
    }
  }

  Future<void> loadRepairData() async {
    if (requestId == null) return;

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null) return;

    isLoadingRepairData = true;
    update([repairManagerActionKey]);

    try {
      repairData = await _managerActionRepo.getRepairAssetRequestDetail(
        clientId: clientId,
        requestId: requestId!,
      );

      if (repairData != null) {
        final detail = repairData!.detail;
        
        issueDescriptionController.text = detail.description;
        estimateCostController.text = detail.estimateCost;
        assetConditionController.text = detail.condition;
        selectedTechnicianId = detail.assignedTo;
        selectedAssetId = detail.assetId.isNotEmpty ? detail.assetId : null;
        selectedWarrantyStatus = detail.warrantyStatus;
        selectedEstimateTime = detail.estimateTime;
        
        if (selectedEstimateTime != null) {
          final DateFormat dateFormatter = DateFormat('MM/dd/yyyy');
          estimateTimeController.text = dateFormatter.format(selectedEstimateTime!);
        }

        partsRequiredControllers.clear();
        if (detail.partsRequired.isNotEmpty) {
          for (var part in detail.partsRequired) {
            final controller = TextEditingController(text: part);
            partsRequiredControllers.add(controller);
          }
        } else {
          partsRequiredControllers.add(TextEditingController());
        }
      } else {
        partsRequiredControllers.clear();
        partsRequiredControllers.add(TextEditingController());
      }
    } catch (e) {
      ToastServices.error('Error', 'Failed to load repair data');
    } finally {
      isLoadingRepairData = false;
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

    final requestDetails = newAssetsController.selectedAssetDetails;
    if (requestDetails == null || requestDetails.items.isEmpty) {
      ToastServices.error('Error', 'Request details not found');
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
        await newAssetsController.getAssetRequestDetails(requestId ?? '');
        await assetsController.getAllRequiest();
        await loadRepairData();

        hideLoadingDialog();
        isSaving = false;
        update([repairManagerActionKey]);
        ToastServices.success('Success', response["message"] ?? 'Repair request saved successfully');
      } else {
        hideLoadingDialog();
        isSaving = false;
        update([repairManagerActionKey]);
        ToastServices.error('Error', response["message"] ?? 'Failed to save repair request');
      }
    } catch (e) {
      hideLoadingDialog();
      isSaving = false;
      update([repairManagerActionKey]);
      ToastServices.error('Error', 'Failed to save repair request: $e');
    }
  }

  Future<void> markAsRepaired() async {
    if (requestId == null) return;

    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null) {
      ToastServices.error('Error', 'Client ID not found');
      return;
    }

    showLoadingDialog();

    try {
      final response = await _managerActionRepo.markAssetAsRepaired(
        clientId: clientId,
        requestId: requestId!,
      );

      if (response["success"] == true) {
        await newAssetsController.getAssetRequestDetails(requestId.toString());
        await assetsController.getAllRequiest();
        await loadRepairData();

        hideLoadingDialog();
        ToastServices.success('Success', response["message"] ?? 'Asset marked as repaired successfully');
      } else {
        hideLoadingDialog();
        ToastServices.error('Error', response["message"] ?? 'Failed to mark asset as repaired');
      }
    } catch (e) {
      hideLoadingDialog();
      ToastServices.error('Error', 'Failed to mark asset as repaired: $e');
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
    repairData = null;
    update([repairManagerActionKey]);
  }
}

