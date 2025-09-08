// asset_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/asset_managment/model/asset_user_response_model.dart';
import 'package:office_book_app/utils/logger_service.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/asset_response_model.dart';
import '../repo/asset_managment_repo.dart';
import 'package:go_router/go_router.dart';

class AssetController extends GetxController {
  // Keys for GetBuilder
  final String assetListKey = 'assetListKey';
  final String createButtonKey = 'createButtonKey';
  final String allocationKey = "allocationKey";
  final String createAllocationKey = 'createAllocationKey';
  final String applyButtonKey = 'applyButtonKey';

  final TextEditingController serialNoController = TextEditingController();
  final TextEditingController assignDateController = TextEditingController();
  final TextEditingController returnDateController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  // Loading states
  bool isLoading = false;
  bool isPaginating = false;
  bool initialLoaded = false;

  // Pagination properties
  int currentPage = 1;
  int pageSize = 10;
  int totalRecords = 0;
  bool hasMoreData = true;
  String? selectedUser;
  bool isCreating = false;
  bool formSubmitted = false;
  String? selectedAssetName;
  bool isActive = true;
  String? selectedAssetId;
  String? selectedUserId;

  DateTime? selectedAssignDate;
  DateTime? selectedReturnDate;

  // Data
  List<AssetMapping> assetMappingList = [];
  List<String> allocationUserNames = [];
  List<String> assetNames = [];
  Map<String, String> assetIdByName = {};
  Map<String, String> assetCategoryIdByAssetId = {};
  Map<String, String> userIdByName = {};

  // Serials dropdown for selected asset type
  List<Map<String, String>> serialDropdownItems = [];
  String? selectedSerialAssetId;

  AssetResponse? assetResponse;

  @override
  void onInit() {
    super.onInit();
    getAllAssetMappings();
    getAllAssetUsers();
    loadAssetsForDropdown();
    update([assetListKey]);
  }

  @override
  void dispose() {
    serialNoController.clear();
    assignDateController.clear();
    returnDateController.clear();
    notesController.clear();
    update([allocationKey]);
    super.dispose();
  }

  AssetUserResponseModel? _assetUserResponseModel;
  AssetUserResponseModel? get assetUserResponseModel => _assetUserResponseModel;

  String formatDate(DateTime date) {
    return DateFormat('dd-MM-yyyy').format(date);
  }

  void setAssignedDate(DateTime date) {
    selectedAssignDate = date;
    assignDateController.text = formatDate(date);

    //Clear return date if it is before start date
    if (selectedReturnDate != null && selectedReturnDate!.isBefore(date)) {
      selectedReturnDate = null;
      returnDateController.clear();
    }
    update([allocationKey]);
  }

  void setReturnDate(DateTime date) {
    selectedReturnDate = date;
    returnDateController.text = formatDate(date);
    update([allocationKey]);
  }

  List<Map<String, String>> get assetDropdownItems =>
      assetIdByName.entries.map((e) => {"id": e.key, "name": e.value}).toList();

  List<Map<String, String>> get userDropdownItems =>
      userIdByName.entries.map((e) => {"id": e.key, "name": e.value}).toList();

  final IAssetRepo _assetRepo = AssetRepo();

  // Get all asset mappings - initial load
  Future<void> getAllAssetMappings() async {
    try {
      isLoading = true;
      currentPage = 1;
      assetMappingList.clear();
      hasMoreData = true;
      update([assetListKey]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await _assetRepo.getAllAssetMappings(
        clientId: clientId,
        page: currentPage,
        limit: pageSize,
      );

      if (response != null) {
        assetResponse = response;
        assetMappingList = response.data ?? [];
        totalRecords = response.totalRecord ?? 0;
        hasMoreData = assetMappingList.length < totalRecords;
      }

      isLoading = false;
      initialLoaded = true;
      update([assetListKey]);
    } catch (e) {
      isLoading = false;
      update([assetListKey]);
      Get.snackbar('Error', 'Failed to fetch asset mappings: $e');
    }
  }

  // Fetch more asset mappings for pagination
  Future<void> fetchMoreAssetMappings(int page, int pageSize) async {
    if (isPaginating || !hasMoreData) return;

    try {
      isPaginating = true;

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final nextPage = currentPage + 1;

      final response = await _assetRepo.getAllAssetMappings(
        clientId: clientId,
        page: nextPage,
        limit: pageSize,
      );

      if (response != null && response.data != null && response.data!.isNotEmpty) {
        // Add new items without duplicates
        final newItems = response.data!.where((newItem) =>
            !assetMappingList.any((existing) => existing.id == newItem.id)
        ).toList();

        if (newItems.isNotEmpty) {
          assetMappingList.addAll(newItems);
          currentPage = nextPage;
          totalRecords = response.totalRecord ?? totalRecords;
          hasMoreData = assetMappingList.length < totalRecords;
        } else {
          hasMoreData = false;
        }
      } else {
        hasMoreData = false;
      }

      isPaginating = false;
      update([assetListKey]);
      
    } catch (e) {
      isPaginating = false;
      update([assetListKey]);
      Get.snackbar('Error', 'Failed to load more asset mappings: $e');
    }
  }

  Future<void> getAllAssetUsers() async {
    try {
      isLoading = true;
      update([allocationKey]);
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      _assetUserResponseModel =
          await _assetRepo.getAllAssetUsers(clientId: clientId);

      allocationUserNames = [];
      userIdByName = {};

      if (_assetUserResponseModel?.data != null) {
        for (final user in _assetUserResponseModel!.data!) {
          final fullName =
              '${user.firstName ?? ''} ${user.lastName ?? ''}'.trim();
          final userId = user.userMappings?.userId?.toString();

          if (fullName.isNotEmpty && userId != null) {
            allocationUserNames.add(fullName);
            userIdByName[userId] = fullName; 
          }
        }
      }
    } catch (e) {
      ToastServices.error("error", "error to fetching asset users");
      allocationUserNames = [];
    } finally {
      isLoading = false;
      update([allocationKey]);
    }
  }

  Future<void> loadAssetsForDropdown() async {
    try {
      isLoading = true;
      update([assetListKey]);

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      final assetsResponse = await _assetRepo.fetchAssets({}, clientId);

      assetNames = [];
      assetIdByName = {};
      assetCategoryIdByAssetId = {};

      for (final a in assetsResponse) {
        final id = (a['id'] ?? a['asset_id'])?.toString();
        final name = (a['asset_name'] ?? a['name'])?.toString();
        final categoryId = (a['asset_category_id'])?.toString();

        if (id != null && name != null && name.isNotEmpty) {
          assetNames.add(name);
          assetIdByName[id] = name;
          if (categoryId != null && categoryId.isNotEmpty) {
            assetCategoryIdByAssetId[id] = categoryId;
          }
        }
      }

      update([assetListKey]);
    } catch (e) {
      ToastServices.error("Error", "Failed to load assets: $e");
    } finally {
      isLoading = false;
      update([assetListKey]);
    }
  }

  void allocationActive(bool value) {
    isActive = value;
    update([allocationKey]);
  }

  void selectUser(String? userId) {
    selectedUserId = userId;
    selectedUser = userId != null ? userIdByName[userId] : null;
    update([allocationKey]);
  }

  void selectAsset(String? assetId) {
    selectedAssetId = assetId;
    selectedAssetName = assetId != null ? assetIdByName[assetId] : null;
    selectedSerialAssetId = null;
    serialDropdownItems = [];
    if (assetId != null) {
      final categoryId = assetCategoryIdByAssetId[assetId];
      if (categoryId != null && categoryId.isNotEmpty) {
        loadSerialsForAssetCategory(categoryId);
      } else {
        update([allocationKey, assetListKey]);
      }
    } else {
      update([allocationKey, assetListKey]);
    }
  }

  void selectSerialAsset(String? serialAssetId, String? serialNumber) {
    selectedSerialAssetId = serialAssetId;
    serialNoController.text = serialNumber ?? '';
    update([allocationKey]);
  }

  Future<void> loadSerialsForAssetCategory(String categoryId) async {
    try {
      isLoading = true;
      update([allocationKey]);

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final payload = {
        'asset_category_id': categoryId,
        'status': 'available',
        'is_active': true,
      };

      final assets = await _assetRepo.fetchAssets(payload, clientId);

      serialDropdownItems = [];
      for (final a in assets) {
        final id = a['id']?.toString();
        final serial = a['serial_number']?.toString() ?? '';
        if (id != null && serial.isNotEmpty) {
          serialDropdownItems.add({
            'id': id,
            'name': serial,
          });
        }
      }

      update([allocationKey]);
    } catch (e) {
      ToastServices.error('Error', 'Failed to load serial numbers: $e');
    } finally {
      isLoading = false;
      update([allocationKey]);
    }
  }

  Future<void> createAllocationRequest() async {
    String clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId).toString();
    try {
      if (selectedAssetId == null) {
        ToastServices.error('Error', 'Please Select a asset name');
        return;
      }
      if (selectedUserId == null) {
        ToastServices.error('Error', 'Please Select a User');
        return;
      }
     
      if (serialNoController.text.isEmpty) {
        ToastServices.error('Error', 'Please enter serial number');
        return;
      }
      if (selectedAssignDate == null) {
        ToastServices.error('Error', 'Please select assign date');
        return;
      }
      final isDuplicate = assetMappingList.any((allocation) =>
          allocation.userId.toString() == selectedUserId &&
          allocation.assetId.toString() == selectedAssetId);

      if (isDuplicate) {
        ToastServices.error("error", "This allocation already exists");
        return;
      }

      showLoadingDialog();
      isCreating = true;
      update([applyButtonKey]);

      final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');

      final Map<String, dynamic> allocationData = {
        "client_id": clientId,
        "user_id": selectedUserId,
        "asset_id": selectedAssetId,
        "assigned_date": dateFormatter.format(selectedAssignDate!),
        "return_date": selectedReturnDate != null
            ? dateFormatter.format(selectedReturnDate!)
            : null,
        "serial_number": serialNoController.text.trim(),
        "is_active": isActive,
        "notes": notesController.text ?? null,
        "metadata": assetResponse!.data!.first.metadata,
      };

      LoggerService.log("Payload Data :$allocationData");
      bool response =
          await _assetRepo.createAllocation(allocationData, clientId);
      if (response) {
        ToastServices.success('Success', 'Allocation created successfully');
        final newAllocation = AssetMapping.fromJson(allocationData);
        assetMappingList.insert(0, newAllocation);
        await getAllAssetMappings();
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        clearFields();
      } else {
        ToastServices.error('Error', 'Failed to create allocation');
      }
    } catch (e) {
      isCreating = false;
      update([applyButtonKey]);
      ToastServices.error(
          'Error', 'This asset is already assigned to the selected user.');
    } finally {
      hideLoadingDialog();
      isCreating = false;
      update([applyButtonKey]);
    }
  }

  void clearFields() {
    isActive = true;
    selectedUser = null;
    selectedUserId = null;
    selectedAssetName = null;
    selectedAssetId = null;
    serialNoController.clear();
    assignDateController.clear();
    returnDateController.clear();
    notesController.clear();
    formSubmitted = false;
    selectedAssignDate = null;
    selectedReturnDate = null;
    update([allocationKey]);
  }

  // Refresh data
  Future<void> refreshData() async {
    await getAllAssetMappings();
  }

  // Get status color based on asset status
  Color getAssetStatusColor(String? status) {
    if (status == null) return Colors.grey;

    switch (status.toLowerCase()) {
      case 'available':
        return Colors.green;
      case 'assigned':
        return Colors.blue;
      case 'in_maintenance':
        return Colors.orange;
      case 'lost':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Get formatted asset status
  String getFormattedAssetStatus(String? status) {
    if (status == null) return 'Unknown';

    switch (status.toLowerCase()) {
      case 'available':
        return 'Available';
      case 'assigned':
        return 'Assigned';
      case 'in_maintenance':
        return 'In Maintenance';
      case 'lost':
        return 'Lost';
      default:
        return status.toUpperCase();
    }
  }
}