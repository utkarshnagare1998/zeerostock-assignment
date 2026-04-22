import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:dio/dio.dart';
import '../repo/asset_checkout_repo.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import 'package:go_router/go_router.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../model/asset_list_response.dart' as asset_list;
import '../model/asset_request_response.dart' as asset_request;
import '../model/asset_request_details_model.dart' as asset_details;
import '../model/get_asset_allocation_response_model.dart' as asset_data;
import '../repo/asset_managment_repo.dart';
import '../model/get_users_data_response_model.dart' as user_model;
import '../repo/new_asset_management_repo.dart';
import 'asset_filter_controller.dart';
import 'assets_requiest_controller.dart';
import '../model/get_asset_category_model.dart' as asset_category_model;

class NewAssetsController extends GetxController {
//keys
  final String assetRequestKey = 'assetRequestKey';
  final String createButtonKey = 'createButtonKey';
  final String applyButtonKey = 'applyButtonKey';
  final String listKey = 'listKey';
  final String assetDetailsKey = 'assetDetailsKey';

// Loading states
  bool isLoading = false;
  bool isUserLoading = false;
  bool isPaginating = false;
  bool initialLoaded = false;

  // Pagination properties
  int currentPage = 1;
  int assetNamesPage = 1;
  int pageSize = 10;
  int pageAssetSize = 1000;
  int totalRecords = 0;
  bool hasMoreData = true;

  bool formSubmitted = false;
  String? selectedAssetId;
  String? selectedAssetName;
  bool isCreating = false;
  String? resolutionNotes;
  String? selectedPriority;
  String? selectedRequestType = 'new';
  int? selectedQuantity;
  String? editingRequestId;
  String? selectedUserId;
  String? originalRequesterId;
  String? selectedUserName;
  List<user_model.Datum> userList = [];
List<String> requestTypeList = ['new', 'return', 'replacement', 'repair', 'retired'];

  List<Map<String, String>> get requestTypeDropdownItems {
    try {
      if (Get.isRegistered<BottomNavBarController>()) {
        final bottomNavController = Get.find<BottomNavBarController>();
        bool hasRetirePermission =
            bottomNavController.hasPermissionAction('MAR', 'retire');

        return requestTypeList
            .where((p) => p != 'retired' || hasRetirePermission)
            .map((p) => {"id": p, "name": capFirst(p)})
            .toList();
      }
    } catch (e) {
      LoggerService.log("Error checking retire permission: $e");
    }

    return requestTypeList
        .where((p) => p != 'retired')
        .map((p) => {"id": p, "name": capFirst(p)})
        .toList();
  }

  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController resolutionNotesController =
      TextEditingController();
  final TextEditingController quantityController = TextEditingController(text: "1");
  final TextEditingController searchController = TextEditingController();
  final TextEditingController userSearchController = TextEditingController();
  Timer? _debounce;

  bool isAssetListVisible = false;
  bool isPriorityListVisible = false;
  bool isRequestTypeListVisible = false;
  bool isUserListVisible = false;

  void toggleVisibility(String field) {
    if (field == 'asset') {
      isAssetListVisible = !isAssetListVisible;
    } else if (field == 'priority') {
      isPriorityListVisible = !isPriorityListVisible;
    } else if (field == 'requestType') {
      isRequestTypeListVisible = !isRequestTypeListVisible;
    } else if (field == 'user') {
      isUserListVisible = !isUserListVisible;
    }
    update([listKey]);
  }

  void setVisibility(String field, bool visible) {
    bool changed = false;
    if (field == 'asset' && isAssetListVisible != visible) {
      isAssetListVisible = visible;
      changed = true;
    } else if (field == 'priority' && isPriorityListVisible != visible) {
      isPriorityListVisible = visible;
      changed = true;
    } else if (field == 'requestType' && isRequestTypeListVisible != visible) {
      isRequestTypeListVisible = visible;
      changed = true;
    } else if (field == 'user' && isUserListVisible != visible) {
      isUserListVisible = visible;
      changed = true;
    }
    if (changed) update([listKey]);
  }

  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      getAllAssetCategories(search: query);
    });
  }

  void onAssetSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      getAssetsNames(1, pageAssetSize, search: query, isRefresh: true);
    });
  }

  void onUserSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      getAssetUsersData(search: query);
    });
  }

  void clearSearch() {
    searchController.clear();
    getAllAssetCategories();
  }

  // Lists
  List<asset_request.Request> assetRequestList = [];
  List<asset_details.Request> assetDetailsList = [];
  List<asset_request.AssetCategory> assetCategoryList = [];
  List<asset_category_model.Asset> retiredAssetsList = [];
  String? selectedRetiredAssetId;


  asset_details.Request? selectedAssetDetails;
  asset_data.Data? selectedAssetData;
  bool isLoadingDetails = false;

  Map<String, String> assetsIdByName = {};
  List<String> priorityList = ['low', 'medium', 'high', 'urgent'];
  String? quantityApiError;
  int? fetchedQuantity;
  String searchQuery = '';


  @override
  void onInit() {
    getAssetUsersData();
    searchController.clear();
    searchQuery = '';
    super.onInit();
  }

  @override
  void dispose() {
    descriptionController.clear();
    resolutionNotesController.clear();
    quantityController.dispose();
    searchController.dispose();
    _debounce?.cancel();
    update([assetRequestKey]);
    super.dispose();
  }

  asset_request.AssetRequestResponse? assetRequestResponse;
  asset_list.AssetListResponse? assetListResponse;

  final INewAssetManagementRepo _assetRepo = NewAssetManagementRepo();
  final INewAssetCheckoutRepo checkoutRepo = NewAssetCheckoutRepo();
  final AssetRepo oldAssetRepo = AssetRepo();

  List<Map<String, dynamic>> get getAssetList {
    if (assetsIdByName.isEmpty) {
      return [
        {"id": "NA", "name": "No assets available", "enable": false}
      ];
    }
    return assetsIdByName.entries
        .map((e) => {'id': e.key, 'name': e.value})
        .toList();
  }

  List<Map<String, dynamic>> get getUserListForDropdown {
    if (userList.isEmpty) {
      return [
        {"id": "NA", "name": "No users available", "enable": false}
      ];
    }
    return userList.map((user) {
      String name = "${user.firstName ?? ''} ${user.lastName ?? ''}".trim();
      return {'id': user.id, 'name': name};
    }).toList();
  }

  List<Map<String, String>> get retiredAssetDropdownItems {
    return retiredAssetsList.map((e) {
      String name = e.uniqueIdentifier ?? e.serialNumber?.toString() ?? e.id ?? 'Unknown Asset';
      if (name.isEmpty || name == 'null') name = e.id ?? 'Unknown Asset';
      return {"id": e.id ?? '', "name": name};
    }).toList();
  }


  // Select asset
  void selectAsset(String? assetId) {
    formSubmitted = false;
    selectedAssetId = assetId;
    selectedAssetName = assetId != null ? assetsIdByName[assetId] : null;
    update([listKey]);
  }

  List<Map<String, String>> get priorityDropdownItems =>
      priorityList.map((p) => {"id": p, "name": capFirst(p)}).toList();

  String capFirst(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);


  Future<void> getAllAssetCategories({String? search}) async {
    try {
      isLoading = true;
      currentPage = 1;
      assetRequestList.clear();
      hasMoreData = true;
      update([assetRequestKey]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final Map<String, dynamic> myOwnData = {
        'exclude_request_type': 'purchase',
        'type': 'myown',
        if (search != null && search.isNotEmpty) 'k': search
      };

      final response = await _assetRepo.assetRequests(
          clientId: clientId,
          page: currentPage,
          limit: pageSize,
          data: myOwnData);

      if (response != null) {
        assetRequestResponse = response;
        assetRequestList = response.requests ?? [];
        totalRecords = response.totalCount ?? 0;
        hasMoreData = assetRequestList.length < totalRecords;
        LoggerService.log("Successfully loaded ${assetRequestList.length} asset requests");
      } else {
        LoggerService.log("Response is null - no data received");
        assetRequestList = [];
        totalRecords = 0;
        hasMoreData = false;
      }

      isLoading = false;
      initialLoaded = true;

      update([assetRequestKey]);
    } catch (e) {
      isLoading = false;
      update([assetRequestKey]);
      LoggerService.log("Error fetching asset requests: $e");
      ToastServices.error("Error", "Failed to load asset requests");
    }
  }

  Future<asset_details.Request?> getAssetRequestDetails(String requestId) async {
    try {
      isLoadingDetails = true;
      update([assetDetailsKey]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      final response = await checkoutRepo.getAssetDetailsData(
        clientId: clientId,
        requestId: requestId,
      );

      if (response != null) {
        selectedAssetDetails = response.request;
        isLoadingDetails = false;
        update([assetDetailsKey, listKey, applyButtonKey]);
        return response.request;
      } else {
        isLoadingDetails = false;
        update([assetDetailsKey]);
        LoggerService.log("No data received for request: $requestId");
        ToastServices.error("Error", "Failed to load asset details");
        return null;
      }
    } catch (e) {
      isLoadingDetails = false;
      update([assetDetailsKey]);
      LoggerService.log("Error fetching asset request details: $e");
      ToastServices.error("Error", "Failed to load asset details");
      return null;
    }
  }

  void clearAssetDetails() {
    selectedAssetDetails = null;
    update([assetDetailsKey]);
  }

  // fetching requests for pagination
  Future<void> fetchAssetRequests(int page, int pageSize) async {
    if (isPaginating || !hasMoreData) return;

    try {
      isPaginating = true;
      update([assetRequestKey]);

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final nextPage = currentPage + 1;

      final Map<String, dynamic> myOwnData = {
        'type': 'myown',
        if (searchController.text.isNotEmpty) 'k': searchController.text
      };
      final response = await _assetRepo.assetRequests(
          clientId: clientId,
          page: nextPage,
          limit: pageSize,
          data: myOwnData);

      if (response != null && response.requests != null) {
        if (response.requests!.isNotEmpty) {
          final newItems = response.requests!
              .where(
                (newItem) => !assetRequestList
                    .any((req) => req.assetRequestId == newItem.assetRequestId),
              )
              .toList();

          if (newItems.isNotEmpty) {
            assetRequestList.addAll(newItems);
            currentPage = nextPage;
            totalRecords = response.totalCount ?? totalRecords;
            hasMoreData = assetRequestList.length < totalRecords;
          } else {
            hasMoreData = false;
          }
        } else {
          hasMoreData = false;
        }
      } else {
        hasMoreData = false;
      }

      isPaginating = false;
      update([assetRequestKey]);
    } catch (e) {
      isPaginating = false;
      update([assetRequestKey]);
      LoggerService.log("Error fetching asset requests pagination: $e");

      // Don't show error toast for pagination - just stop loading more
      hasMoreData = false;
    }
  }

  Future<void> refreshData() async {
    await getAllAssetCategories(search: searchController.text);
  }

  Future<void> getAssetsNames(int page, int pageSize,
      {bool isRefresh = false, String? search}) async {
    try {
      if (isRefresh) {
        assetsIdByName.clear();
        assetNamesPage = 1;
      }
      isLoading = true;
      update([listKey]);
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await _assetRepo.getAssetNames(
          clientId: clientId,
          page: page,
          limit: pageAssetSize,
          search: search);

      if (response != null && response.data != null) {
        for (var asset in response.data!) {
          String? id = asset.assetCategoryId;
          if (id != null) {
            String name = asset.name ?? '';
            if (asset.subType != null && asset.subType!.isNotEmpty) {
              name = "$name - ${asset.subType}";
            }
            assetsIdByName[id] = name;
          }
        }
      }

      isLoading = false;
      update([listKey]);
    } catch (e) {
      isLoading = false;
      update([listKey]);
      ToastServices.error("Error", "Failed to load asset names");
    }
  }
  Future<void> getAssetUsersData({String? search}) async {
    try {
      isUserLoading = true;
      update([listKey]);

      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      if (clientId == null || clientId.isEmpty) {
        LoggerService.log("ClientId is null in getAssetUsersData");
        isUserLoading = false;
        update([listKey]);
        return;
      }

      final Map<String, dynamic> data = {
        if (search != null && search.isNotEmpty) 'k': search,
      };

      final response = await oldAssetRepo.getAssetUsersData(
        clientId: clientId,
        page: 1,
        limit: 100,
        data: data,
      );

      if (response != null && response.data.isNotEmpty) {
        userList = response.data;
        LoggerService.log("Loaded ${userList.length} users");
      } else {
     
        if (search == null || search.isEmpty) {
          userList = [];
        }
        LoggerService.log("No users returned from API");
      }

      isUserLoading = false;
      update([listKey]);
    } catch (e) {
      isUserLoading = false;
      userList = [];
      update([listKey]);
      LoggerService.log("EXCEPTION in getAssetUsersData: $e");
    }
  }
  Future<void> createAssetRequest() async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (selectedAssetId == null) {
        ToastServices.error('Error', 'Please Select a asset name');
        return;
      }

      showLoadingDialog();
      isCreating = true;
      update([applyButtonKey]);

    final String? loggedInUserId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
      final String targetUserId = selectedUserId ?? loggedInUserId ?? '';

      final Map<String, dynamic> assetRequest = {
        'asset_category_id': selectedAssetId,
        'client_id': clientId,
        'description': descriptionController.text.trim(),
        'priority': selectedPriority,
        'request_type': selectedRequestType ?? 'new',
        'quantity': selectedQuantity ?? 1,
        'resolution_notes': resolutionNotesController.text.trim().isEmpty
            ? "N/A"
            : resolutionNotesController.text.trim(),
        "user_id": targetUserId,
        "requester_id": targetUserId,
      };

      if (selectedRequestType == 'retired' && selectedRetiredAssetId != null) {
        assetRequest['asset_id'] = selectedRetiredAssetId;
      }

      // Check if we need to add unique identifier logic for retired
      // if (selectedRequestType == 'retired' && selectedRetiredAssetId != null) {
      //     assetRequest['unique_identifier'] = selectedRetiredAssetId;
      //     assetRequest['quantity'] = 1;
      // }

      final response = await _assetRepo.createRequest(
        clientId: clientId,
        data: assetRequest,
      );

      if (response["success"] == true) {
        ToastServices.success("Success", response["message"]);
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        getAllAssetCategories();
        clearData();
        // Clear filters of AssetsController if it exists
        try {
          if (Get.isRegistered<AssetsController>()) {
            Get.find<AssetsController>().clearAllFilters();
          }
        } catch (e) {}

        // Clear filters after API completion
        try {
          if (Get.isRegistered<AssetFilterController>()) {
            Get.find<AssetFilterController>().onClearAll();
          }
        } catch (e) {
          LoggerService.log('Error clearing filters: $e');
        }
      } else {
        ToastServices.error("Error", response["message"]);
      }
    } catch (e) {
      isCreating = false;
      update([applyButtonKey]);
      ToastServices.error("Error", _getErrorMessage(e));
    } finally {
      hideLoadingDialog();
      isCreating = false;
      update([applyButtonKey]);
    }
  }

  void clearData() {
    selectedAssetId = null;
    selectedAssetName = null;
    selectedQuantity = 1;
    quantityController.text = "1";
    descriptionController.clear();
    resolutionNotesController.clear();
    selectedPriority = null;
    selectedRequestType = 'new';
    formSubmitted = false;
    quantityApiError = null;
    retiredAssetsList.clear();
    selectedRetiredAssetId = null;
    fetchedQuantity = null;
    selectedUserId = null;
    originalRequesterId = null;
    selectedUserName = null;
    currentPage = 1;
    userSearchController.clear();
  }

  Color getCheckoutStatusColor(String? status) {
    if (status == null) return Colors.grey;

    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xfffacc15);
      case 'allocated':
        return const Color(0xff60a5fa);
      case 'approved':
        return const Color(0xff4ade80);
      case 'rejected':
        return const Color(0xffef4444);
      case 'replaced':
        return const Color(0xff22d3ee);
      case 'in_progress' || 'in progress':
        return const Color(0xffc084fc);
      case 'replaced':
        return const Color(0xff22d3ee);
      case 'returned':
        return const Color(0xff818cf8);
      case 'pending approval' || 'pending_approval':
        return const Color(0xfffacc15);
      case 'disallocated':
        return const Color(0xfffb923c);
      case 'resolved':
        return const Color(0xff22c55e);
      case 'repaired':
        return const Color(0xff2dd4bf);

      default:
        return AppColors.lightGrey;
    }
  }

  String getFormattedAssetStatus(String? status) {
    if (status == null || status.isEmpty) return 'Unknown';

    final cleanStatus = status.trim().toLowerCase();

    final statusValue =
        cleanStatus.contains('.') ? cleanStatus.split('.').last : cleanStatus;

    switch (statusValue) {
      case 'pending':
        return 'Pending';
      case 'in_progress':
      case 'inprogress':
        return 'In Progress';
      case 'allocated':
        return 'Allocated';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      case 'replaced':
        return 'Replaced';
      case 'returned':
        return 'Returned';
      case 'pending_approval':
      case 'pendingapproval':
        return 'Pending Approval';
      case 'resolved':
        return 'Resolved';
      case 'repaired':
        return 'Repaired';
      case 'disallocated':
        return 'Disallocated';
      default:
        return statusValue
            .split('_')
            .map((word) => word[0].toUpperCase() + word.substring(1))
            .join(' ');
    }
  }

  Color getCheckPriority(String? priority) {
    if (priority == null) return Colors.grey;

    switch (priority.toLowerCase()) {
      case 'medium':
        return AppColors.blueColor;
      case 'high':
        return AppColors.redColor;
      case 'low':
        return AppColors.yellowColor;
      case 'urgent':
        return AppColors.orangeColor;
      default:
        return AppColors.greyTextColor;
    }
  }

  String getPriorityText(String? priority) {
    if (priority == null) return 'Unknown';

    switch (priority) {
      case 'medium':
        return 'MEDIUM';
      case 'high':
        return 'HIGH';
      case 'low':
        return 'LOW';
      case 'urgent':
        return 'URGENT';
      default:
        return priority.toUpperCase();
    }
  }
  Future<void> getAllocationQuantityDetails(String asstesTypeId) async {
    quantityApiError = null;
    try {
      isLoadingDetails = true;
      update([assetDetailsKey]);

      final String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);
      final String? userId = selectedUserId ??
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      if (clientId == null || clientId.isEmpty) {
        ToastServices.error("Error", "Client ID not found");
        return;
      }

      if (userId == null || userId.isEmpty) {
        ToastServices.error("Error", "User ID not found");
        return;
      }

      final response = await checkoutRepo.getAllocationQuantityDetails(
        clientId: clientId,
        asstesTypeId: asstesTypeId,
        userId: userId,
      );

      if (response.data != null) {
        final qty = response.data?.allocatedQuantity ?? 1;
        selectedQuantity = qty;
        quantityController.text = qty.toString();
        fetchedQuantity = qty;
        quantityApiError = null;
        update([applyButtonKey, listKey]);
      } else {
        selectedQuantity = 1;
        quantityController.text = "1";
        fetchedQuantity = null;
        quantityApiError = null;
        update([applyButtonKey, listKey]);
      }
    } catch (e) {
      LoggerService.log("Error fetching allocation quantity: $e");
      String errorMsg = "Failed to fetch allocation details";

      if (e is DioException) {
          if (e.response != null && e.response?.data != null && e.response?.data is Map) {
             errorMsg = e.response?.data['message'] ?? e.message ?? "Unknown error";
        } else {
          errorMsg = e.message ?? "Unknown error";
        }
      } else {
        errorMsg = e.toString().replaceAll("Exception:", "").trim();
      }

      quantityApiError = errorMsg;

      selectedQuantity = 1;
      quantityController.text = "1";
      update([applyButtonKey, listKey]);

    } finally {
      isLoadingDetails = false;
      update([assetDetailsKey]);
    }
  }

  Future<void> getAssetCategoryDetails(String assetTypeId, {String? initialId}) async {
    retiredAssetsList.clear();
    if (initialId == null) {
      selectedRetiredAssetId = null;
    } else {
      selectedRetiredAssetId = initialId;
    }
    update([listKey]);

    try {
      isLoadingDetails = true;
      update([assetDetailsKey, listKey]);

      final String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);

      if (clientId == null || clientId.isEmpty) {
        ToastServices.error("Error", "Client ID not found");
        return;
      }

      final response = await checkoutRepo.getAssetCategoryDetails(
        clientId: clientId,
        assetTypeId: assetTypeId,
      );

      if (response != null && response.assets != null) {
        retiredAssetsList = response.assets!;
      }

      update([listKey]);

    } catch (e) {
      LoggerService.log("Error fetching asset category details: $e");
      ToastServices.error("Error", "Failed to fetch asset details");
      
    } finally {
      isLoadingDetails = false;
      update([assetDetailsKey, listKey]);
    }
  }

  Future<bool> updateAssetRequest(String requestId, Map<String, dynamic> data) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      if (clientId == null || userId == null) {
        ToastServices.error("Error", "Client or user ID not found");
        return false;
      }

      data['client_id'] = clientId;
      data['requester_id'] = data['requester_id'] ?? userId;
      data['user_id'] = data['user_id'] ?? userId;

      final response = await _assetRepo.updateAssetRequest(
        requestId: requestId,
        clientId: clientId,
        data: data,
      );

      if (response["success"] == true) {
        await refreshData();
        ToastServices.success("Success", response["message"] ?? "Asset request updated successfully");
        return true;
      } else {
        ToastServices.error("Error", response["message"] ?? "Failed to update asset request");
        return false;
      }
    } catch (e) {
      LoggerService.log("Error updating asset request: $e");
      ToastServices.error("Error", _getErrorMessage(e));
      return false;
    }
  }

  Future<bool> deleteAssetRequest(String requestId) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      if (clientId == null) {
        ToastServices.error("Error", "Client ID not found");
        return false;
      }

      final response = await _assetRepo.deleteAssetRequest(
        clientId: clientId,
        requestId: requestId,
      );

      if (response["success"] == true) {
        await refreshData();
        ToastServices.success("Success", response["message"] ?? "Asset request deleted successfully");
        return true;
      } else {
        ToastServices.error("Error", response["message"] ?? "Failed to delete asset request");
        return false;
      }
    } catch (e) {
      ToastServices.error("Error", _getErrorMessage(e));
      return false;
    }
  }

  String _getErrorMessage(dynamic e) {
    if (e is DioException) {
      if (e.response != null &&
          e.response?.data != null &&
          e.response?.data is Map) {
        return e.response?.data['message'] ??
            e.response?.data['error'] ??
            e.message ??
            "Unknown error";
      }
      return e.message ?? "Unknown error";
    }
    return e.toString().replaceAll("Exception:", "").trim();
  }
}
