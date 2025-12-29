import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../controller/add_allocation_controller.dart';
import '../controller/assets_requiest_controller.dart';
import '../controller/new_assets_controller.dart';
import '../repo/allocate_assets_repo.dart';

class NewAssetManagerActionController extends GetxController {

    final String managerActionKey = 'manager_action_key';


  final AddAllocationController addAllocationController =
      Get.find<AddAllocationController>();
  final AssetsController assetsController = Get.find<AssetsController>();
  final NewAssetsController newAssetsController =
      Get.find<NewAssetsController>();
  final IAllocateAssetsRepo _allocateAssetsRepo = AllocateAssetsRepo();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController notesController = TextEditingController();
  final TextEditingController assignedDateController = TextEditingController();

  DateTime? selectedAssignedDate;
  List<String?> selectedAssets = [];
  List<Map<String, dynamic>> assetDropdownItems = [];
  bool isLoadingAssets = false;
  String? assetCategoryId;
  bool isSaving = false;
  String? requestId;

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

  void initializeData(String requestId) {
    if (this.requestId == requestId && selectedAssets.isNotEmpty) {
      return;
    }
    
    this.requestId = requestId;
    final requestDetails = newAssetsController.selectedAssetDetails;
    if (requestDetails != null && requestDetails.items.isNotEmpty) {
      final item = requestDetails.items.first;
      assetCategoryId = item.assetCategory.assetCategoryId;

      selectedAssets = [null];

      loadAssets();
    } else {
      update([managerActionKey]);
    }
  }

  Future<void> loadAssets() async {
    if (assetCategoryId == null || assetCategoryId!.isEmpty) return;

    isLoadingAssets = true;
    update([managerActionKey]);

    try {
      await addAllocationController.allocateAssetSerialNo(
        assetCategoryId: assetCategoryId,
        status: 'available',
        isActive: true,
      );

      assetDropdownItems = addAllocationController.assetDropdownItems;
    } catch (e) {
      ToastServices.error('Error', 'Failed to load assets');
    } finally {
      isLoadingAssets = false;
      update([managerActionKey]);
    }
  }

  bool areAllLevelsCompleted() {
    final workflowData = assetsController.workflowTriggerResponseModel;
    if (workflowData == null || workflowData.data.isEmpty) {
      return false;
    }

    final levels = workflowData.data.first.levels;
    for (var level in levels) {
      final status = level.status.toLowerCase();
      final allApproversCompleted = level.approvers.every((approver) =>
          approver.status.toLowerCase() == 'approved' ||
          approver.status.toLowerCase() == 'completed');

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

  void selectAsset(int index, String? value) {
    if (value != null && value != "NA") {
      selectedAssets[index] = value;
    } else {
      selectedAssets[index] = null;
    }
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

    if (selectedAssets.isEmpty || selectedAssets.any((asset) => asset == null)) {
      ToastServices.error('Error', 'Please select all required assets');
      return;
    }

    isSaving = true;
    update([managerActionKey]);

    showLoadingDialog();

    try {
      final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');
      final assignedDateStr = dateFormatter.format(selectedAssignedDate!);

      for (var assetId in selectedAssets) {
        if (assetId == null) continue;

        final selectedAssetData = assetDropdownItems.firstWhere(
          (asset) => asset['id'] == assetId,
          orElse: () => {},
        );

        if (selectedAssetData.isEmpty) continue;

        final Map<String, dynamic> assignAllocationData = {
          "asset_category_id": selectedAssetData['categoryId'],
          "asset_id": selectedAssetData['id'],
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
        );

        if (!response) {
          hideLoadingDialog();
          isSaving = false;
          update([managerActionKey]);
          ToastServices.error('Error', 'Failed to assign asset');
          return;
        }
      }

      await newAssetsController.getAssetRequestDetails(requestId ?? '');
      await assetsController.getAllRequiest();

      hideLoadingDialog();
      isSaving = false;
      update([managerActionKey]);
      ToastServices.success('Success', 'Assets allocated successfully');
    } catch (e) {
      hideLoadingDialog();
      isSaving = false;
      update([managerActionKey]);
      ToastServices.error('Error', 'Failed to allocate assets: $e');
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
    update([managerActionKey]);
  }
}

