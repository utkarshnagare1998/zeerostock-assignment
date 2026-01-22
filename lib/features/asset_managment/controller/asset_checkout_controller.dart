import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/asset_managment/repo/asset_checkout_repo.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/get_all_checkout_requests.dart';
import '../model/get_checkout_requests_names.dart' as CheckoutNames;
import '../model/get_checkout_by_id_response.dart' as checkout_details;

class AssetCheckoutController extends GetxController {
  // Widget Keys
  final String assetCheckoutKey = "assetCheckoutKey";
  final String createFormKey = "createFormKey";
  final String applyButtonKey = 'applyButtonKey';
  final String listKey = 'listKey';
   final String uniqueIdentifierKey = 'uniqueIdentifierKey';

  final TextEditingController reasonController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController returnDateController = TextEditingController();
  final TextEditingController uniqueIdentifierController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  String? selectedUserId;
  String? selectedAssetType;
  String? selectedStatus;
  DateTime? selectedValidFrom;
  DateTime? selectedValidTill;
  String? selectedUniqueIdentifier;
  String? selectedAssetIdForIdentifier;
  
  Timer? _debounce;

  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      getAllAssetCheckoutRequest(search: query);
    });
  }

  void clearSearch() {
    searchController.clear();
    getAllAssetCheckoutRequest(); 
  }

  Map<String, String> checkoutIdByName = {};
  Map<String, Datum> checkoutDataById = {}; 
  Map<String, CheckoutNames.Datum> checkoutNamesDataById = {}; 
  List<Datum> checkoutList = [];

  String? selectedCheckoutId;
  String? selectedCheckoutName;
  DateTime? selectedStartDate;
  DateTime? selectedReturnDate;

  bool isLoaddingCount = true;
  bool isCreating = false;
  bool formSubmitted = false;
  bool isLoading = false;
  bool isPaginating = false;
  bool initialLoaded = false;
  String? errorMessage;

  int currentPage = 1;
  int pageSize = 10;
  bool hasMoreData = true;
  int totalRecords = 0;
  int pageAssetSize = 50;

  final INewAssetCheckoutRepo checkoutRepo = NewAssetCheckoutRepo();

  GetAllCheckoutRequest? assetCheckoutResponse;
  Datum? data;

  checkout_details.Data? selectedCheckoutDetails;
  bool isLoadingDetails = false;

  List<Map<String, dynamic>> get getUniqueIdentifiersForSelectedAsset {
    if (selectedCheckoutName == null) {
      return [
        {"id": "NA", "name": "Select asset type first", "assetId": null, "enable": false}
      ];
    }

    List<Map<String, dynamic>> identifiers = [];
    
    checkoutNamesDataById.forEach((assetId, assetData) {
      String assetName = assetData.asset.assetCategory.name;
      
      if (assetData.asset.assetCategory.subType != null && 
          assetData.asset.assetCategory.subType!.isNotEmpty) {
        assetName += ' - ${assetData.asset.assetCategory.subType}';
      }
      
      if (assetName == selectedCheckoutName) {
        String uniqueId = assetData.asset.uniqueIdentifier ?? "N/A";
        if (uniqueId.isNotEmpty && uniqueId != "N/A") {
          identifiers.add({
            "id": uniqueId,
            "name": uniqueId,
            "assetId": assetId, 
          });
        }
      }
    });

    if (identifiers.isEmpty) {
      return [
        {"id": "NA", "name": "No unique identifiers available", "assetId": null, "enable": false}
      ];
    }

    return identifiers;
  }


  List<Map<String, dynamic>> get getAssetCheckoutList {
  if (checkoutIdByName.isEmpty) {
    return [
      {"id": "NA", "name": "No assets available", "enable": false}
    ];
  }
  
  Map<String, String> uniqueAssets = {};
  
  checkoutIdByName.forEach((id, name) {
    if (!uniqueAssets.containsValue(name)) {
      uniqueAssets[id] = name;
    }
  });
  
  return uniqueAssets.entries
      .map((e) => {'id': e.key, 'name': e.value})
      .toList();
}

  void selectAssetCheckout(String? assetId) {
    selectedCheckoutId = assetId;
    selectedCheckoutName = assetId != null ? checkoutIdByName[assetId] : null;
    
    selectedUniqueIdentifier = null;
    selectedAssetIdForIdentifier = null;
    uniqueIdentifierController.clear();
    
    update([assetCheckoutKey, listKey, uniqueIdentifierKey]);
  }

  void selectUniqueIdentifier(String? uniqueId, String? assetId) {
    selectedUniqueIdentifier = uniqueId;
    selectedAssetIdForIdentifier = assetId;
    
    if (uniqueId != null) {
      uniqueIdentifierController.text = uniqueId;
    } else {
      uniqueIdentifierController.clear();
    }
    
    update([uniqueIdentifierKey, createFormKey]);
  }

  String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  // Set start date
  void setStartDate(DateTime date) {
    selectedStartDate = date;
    startDateController.text = formatDate(date);

    if (selectedReturnDate != null && selectedReturnDate!.isBefore(date)) {
      selectedReturnDate = null;
      returnDateController.clear();
    }

    update([createFormKey]);
  }

  // Set return date
  void setReturnDate(DateTime date) {
    selectedReturnDate = date;
    returnDateController.text = formatDate(date);
    update([createFormKey]);
  }

  Future<void> getAllAssetCheckoutRequest({String? search}) async {
    try {
      isLoading = true;
      currentPage = 1;
      checkoutList.clear();
      hasMoreData = true;
      update([assetCheckoutKey]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final Map<String, dynamic>? data =
          (search != null && search.isNotEmpty) ? {'k': search} : null;

      final response = await checkoutRepo.getAllCheckoutRequest(
        clientId: clientId,
        page: currentPage,
        limit: pageSize,
        data: data,
      );

      if (response != null) {
        assetCheckoutResponse = response;
        checkoutList = response.data ?? [];
        totalRecords = response.totalRecord ?? 0;
        hasMoreData = checkoutList.length < totalRecords;
        LoggerService.log(
            "Successfully loaded ${checkoutList.length} checkout requests");
      } else {
        checkoutList = [];
        totalRecords = 0;
        hasMoreData = false;
      }

      isLoading = false;
      initialLoaded = true;

      update([assetCheckoutKey]);
    } catch (e) {
      isLoading = false;
      update([assetCheckoutKey]);
      LoggerService.log("Error fetching checkout requests: $e");
      ToastServices.error("Error", "Failed to load checkout requests");
    }
  }

  Future<void> fetchCheckoutRequests(int page, int pageSize) async {
   if (isPaginating || !hasMoreData) return;
    try {
      isPaginating = true;
      update([assetCheckoutKey]);

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final nextPage = currentPage + 1;


      final Map<String, dynamic>? data = (searchController.text.isNotEmpty)
          ? {'k': searchController.text}
          : null;

      final response = await checkoutRepo.getAllCheckoutRequest(
        clientId: clientId,
        page: nextPage,
        limit: pageSize,
        data: data,
      );

      if (response != null && response.data != null) {
        if (response.data!.isNotEmpty) {
          final newItems = response.data!
              .where(
                (newItem) => !checkoutList
                    .any((checkout) => checkout.id == newItem.id),
              )
              .toList();

          if (newItems.isNotEmpty) {
            checkoutList.addAll(newItems);
            currentPage = nextPage;
            totalRecords = response.totalRecord ?? totalRecords;
            hasMoreData = checkoutList.length < totalRecords;
            LoggerService.log(
                "Successfully loaded ${newItems.length} more checkout requests. Total: ${checkoutList.length}");
          } else {
            hasMoreData = false;
            LoggerService.log("No new items found, stopping pagination");
          }
        } else {
          hasMoreData = false;
          LoggerService.log("Empty response, stopping pagination");
        }
      } else {
        hasMoreData = false;
        LoggerService.log("Null response, stopping pagination");
      }

      isPaginating = false;
      update([assetCheckoutKey]);
    } catch (e) {
      isPaginating = false;
      update([assetCheckoutKey]);
      LoggerService.log("Error fetching checkout requests pagination: $e");
      hasMoreData = false;
    }
  }

  Future<void> createCheckoutRequest() async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
     if (selectedAssetIdForIdentifier == null) {
        ToastServices.error('Error', 'Please select a unique identifier');
        return;
      }
      showLoadingDialog();
      isCreating = true;
      update([applyButtonKey]);

      final Map<String, dynamic> assetRequest = {
        'asset_id': selectedAssetIdForIdentifier,
        'client_id': clientId,
        'description': reasonController.text.trim(),
        'valid_from': selectedStartDate != null
            ? DateFormat('yyyy-MM-dd').format(selectedStartDate!)
            : null,
        'valid_till': selectedReturnDate != null
            ? DateFormat('yyyy-MM-dd').format(selectedReturnDate!)
            : null,
      };
      LoggerService.log("Payload Data :$assetRequest");

      final response = await checkoutRepo.createCheckoutRequest(
        clientId: clientId,
        data: assetRequest,
      );

      if (response["success"] == true) {
        ToastServices.success("Success", response["message"]);
        await getAllAssetCheckoutRequest();
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        clearData();
      } else {
        ToastServices.error("Error", response["message"]);
      }
    } catch (e) {
      isCreating = false;
      update([applyButtonKey]);
      ToastServices.error("error", "Failed to create asset checkout request");
    } finally {
      hideLoadingDialog();
      isCreating = false;
      update([applyButtonKey]);
    }
  }

  Future<void> getCheckoutNames(int page, int pageSize,
      {bool isRefresh = false}) async {
    try {
      if (isRefresh) {
        checkoutIdByName.clear();
        checkoutNamesDataById.clear();
        currentPage = 1;
      }
      isLoading = true;
      update([listKey, assetCheckoutKey]);
      
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
      
      final response = await checkoutRepo.getAssetCheckoutNames(
        clientId: clientId,
        page: page,
        limit: pageAssetSize,
        userId: userId,
        status: 'allocated',
      );

      if (response != null && response.data != null) {
        for (var asset in response.data) {
          String assetName = asset.asset.assetCategory.name;
          
          if (asset.asset.assetCategory.subType != null && 
              asset.asset.assetCategory.subType!.isNotEmpty) {
            assetName += ' - ${asset.asset.assetCategory.subType}';
          }
          checkoutIdByName[asset.assetId] = assetName;
          
          checkoutNamesDataById[asset.assetId] = asset;
        }
              }

      isLoading = false;
      update([listKey, assetCheckoutKey]);
    } catch (e) {
      isLoading = false;
      update([listKey, assetCheckoutKey]);
      ToastServices.error("Error", "Failed to load asset checkout names");
    }
  }

  Future<void> getCheckoutRequestDetails(String requestId) async {
    try {
      isLoadingDetails = true;
      selectedCheckoutDetails = null;
      update([assetCheckoutKey]);

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null) {
         isLoadingDetails = false;
         update([assetCheckoutKey]);
         return;
      }

      final response = await checkoutRepo.getCheckoutbyCheckoutId(
        clientId: clientId,
        checkoutId: requestId,
      );
      
      if (response != null && response.success!) {
        selectedCheckoutDetails = response.data;
      }
      
      isLoadingDetails = false;
      update([assetCheckoutKey]);
      
    } catch (e) {
      isLoadingDetails = false;
      update([assetCheckoutKey]);
      LoggerService.log("Error getting checkout details: $e");
    }
  }

  void clearData() {
    selectedCheckoutId = null;
    selectedCheckoutName = null;
    reasonController.clear();
    uniqueIdentifierController.clear();
    startDateController.clear();
    returnDateController.clear();
    selectedStartDate = null;
    selectedReturnDate = null;
    formSubmitted = false;
    selectedCheckoutDetails = null;
  }

    Color getStatusColor(String? status) {
    if (status == null) return Colors.grey;

    switch (status.toLowerCase()) {
      case 'pending':
        return Color(0xfffacc15);
      case 'allocated':
        return Color(0xff60a5fa);
      case 'approved':
        return Color(0xff4ade80);
      case 'rejected':
        return Color(0xffef4444);
      case 'replaced':
        return Color(0xff22d3ee);
      case 'in_progress' || 'in progress':
        return Color(0xffc084fc);
      case 'replaced':
        return Color(0xff22d3ee);
      case 'returned':
        return Color(0xff818cf8);
      case 'pending approval' || 'pending_approval':
        return Color(0xfffacc15);
      case 'disallocated':
        return Color(0xfffb923c);
        case 'resolved':
        return Color(0xff22c55e);
        case 'repaired':
        return Color(0xff2dd4bf);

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

  Future<bool> updateCheckoutRequest(String checkoutId, Map<String, dynamic> data) async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
         bool success = await checkoutRepo.updateCheckoutRequest(
        requestId: checkoutId,
        clientId: clientId,
        data: data,
      );
      
      if (success) {
        await getAllAssetCheckoutRequest();
        ToastServices.success("Success", "Checkout request updated successfully");
        return true;
      } else {
        ToastServices.error("Error", "Failed to update checkout request");
        return false;
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to update checkout request");
      return false;
    }
  }
  
  Future<bool> deleteCheckoutRequest(String requestId) async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
          
      bool success = await checkoutRepo.deleteCheckoutRequest(
        clientId: clientId,
        requestId: requestId,
      );
      
      if (success) {
        await getAllAssetCheckoutRequest();
        ToastServices.success("Success", "Checkout request deleted successfully");
        return true;
      } else {
        ToastServices.error("Error", "Failed to delete checkout request");
        return false;
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to delete checkout request");
      return false;
    }
  }

  void setUserId(String? userId) {
    selectedUserId = userId;
    update([assetCheckoutKey]);
  }
  
  void setAssetType(String? assetType) {
    selectedAssetType = assetType;
    update([assetCheckoutKey]);
  }
  
  void setStatus(String? status) {
    selectedStatus = status;
    update([assetCheckoutKey]);
  }
  
  void setValidFrom(DateTime? date) {
    selectedValidFrom = date;
    update([assetCheckoutKey]);
  }
  
  void setValidTill(DateTime? date) {
    selectedValidTill = date;
    update([assetCheckoutKey]);
  }
  
  void clearAllCheckoutFilters() {
    selectedUserId = null;
    selectedAssetType = null;
    selectedStatus = null;
    selectedValidFrom = null;
    selectedValidTill = null;
    update([assetCheckoutKey]);
  }
  
  Map<String, dynamic> getCheckoutFilters() {
    Map<String, dynamic> filters = {};
    
    if (selectedUserId != null && selectedUserId!.isNotEmpty) {
      filters['userId'] = selectedUserId;
    }
    if (selectedAssetType != null && selectedAssetType!.isNotEmpty) {
      filters['assetType'] = selectedAssetType;
    }
    if (selectedStatus != null && selectedStatus!.isNotEmpty) {
      filters['status'] = selectedStatus;
    }
    if (selectedValidFrom != null) {
      filters['validFrom'] = DateFormat('yyyy-MM-dd').format(selectedValidFrom!);
    }
    if (selectedValidTill != null) {
      filters['validTill'] = DateFormat('yyyy-MM-dd').format(selectedValidTill!);
    }
    
    return filters;
  }
  
  List<Map<String, String>> get getAssetTypes {
    Set<String> uniqueTypes = <String>{};
    
    for (var checkout in checkoutList) {
      String assetTypeName = checkout.asset.assetCategory.name;
      if (checkout.asset.assetCategory.subType != null && 
          checkout.asset.assetCategory.subType!.isNotEmpty) {
        assetTypeName += ' - ${checkout.asset.assetCategory.subType}';
      }
      uniqueTypes.add(assetTypeName);
    }
    
    return uniqueTypes.map((type) => {'id': type, 'name': type}).toList();
  }
  
  List<Map<String, String>> get getStatuses {
    Set<String> uniqueStatuses = <String>{};
    
    for (var checkout in checkoutList) {
      uniqueStatuses.add(checkout.status);
    }
    
    return uniqueStatuses.map((status) => {'id': status, 'name': status}).toList();
  }
  
  Future<void> applyCheckoutFilters({Map<String, dynamic>? filters}) async {
    try {
      isLoading = true;
      update([assetCheckoutKey]);
      
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      
      Map<String, dynamic> activeFilters = filters ?? getCheckoutFilters();
      
      Map<String, dynamic> requestData = {};
      if (searchController.text.isNotEmpty) {
        requestData['k'] = searchController.text;
      }
      
      if (activeFilters['userId'] != null) {
        requestData['user_id'] = activeFilters['userId'];
      }
      if (activeFilters['assetType'] != null) {
        String assetType = activeFilters['assetType'].toString();
        if (assetType.contains(' - ')) {
          requestData['asset_category'] = assetType.split(' - ')[0];
        } else {
          requestData['asset_category'] = assetType;
        }
      }
      if (activeFilters['status'] != null) {
        requestData['status'] = activeFilters['status'];
      }
      if (activeFilters['validFrom'] != null) {
        requestData['valid_from'] = activeFilters['validFrom'];
      }
      if (activeFilters['validTill'] != null) {
        requestData['valid_till'] = activeFilters['validTill'];
      }
      
      final response = await checkoutRepo.getAllCheckoutRequest(
        clientId: clientId,
        page: currentPage,
        limit: pageSize,
        data: requestData.isEmpty ? null : requestData,
      );

      if (response != null) {
        assetCheckoutResponse = response;
        checkoutList = response.data ?? [];
        totalRecords = response.totalRecord ?? 0;
        hasMoreData = checkoutList.length < totalRecords;
        LoggerService.log(
            "Successfully loaded ${checkoutList.length} checkout requests with filters");
      } else {
        checkoutList = [];
        totalRecords = 0;
        hasMoreData = false;
      }

      isLoading = false;
      update([assetCheckoutKey]);
    } catch (e) {
      isLoading = false;
      update([assetCheckoutKey]);
      LoggerService.log("Error applying checkout filters: $e");
      ToastServices.error("Error", "Failed to apply checkout filters");
    }
  }

}