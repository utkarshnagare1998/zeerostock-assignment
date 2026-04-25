import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../repo/asset_checkout_repo.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/get_all_checkout_requests.dart' as AllRequests;
import '../model/get_checkout_requests_names.dart' as CheckoutNames;
import '../model/get_checkout_by_id_response.dart' as checkout_details;
import '../model/get_approved_checkout_requests_model.dart' as ApprovedCheckout;
import '../model/get_asset_in_out_logs_model.dart' as AssetLogs;
import 'asset_filter_controller.dart';

class AssetCheckoutController extends GetxController {
  // Widget Keys
  final String assetCheckoutKey = "assetCheckoutKey";
  final String assetWidgetKey = "assetWidgetKey";
  final String createFormKey = "createFormKey";
  final String applyButtonKey = 'applyButtonKey';
  final String listKey = 'listKey';
  final String uniqueIdentifierKey = 'uniqueIdentifierKey';
  static const String checkInOutFilterUpdateKey = "check_in_out_filter_update";

  final TextEditingController reasonController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController returnDateController = TextEditingController();
  final TextEditingController uniqueIdentifierController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  final TextEditingController checkInOutSearchController = TextEditingController();
  final TextEditingController logSearchController = TextEditingController();
  final TextEditingController logDateController = TextEditingController();
  final TextEditingController assetTypeSearchController = TextEditingController();
  final TextEditingController uniqueIdentifierSearchController = TextEditingController();
  final TextEditingController checkInOutAssetCategorySearchController = TextEditingController();

  final FocusNode assetTypeFocusNode = FocusNode();
  final FocusNode uniqueIdentifierFocusNode = FocusNode();
  String? selectedUserId;
  String? selectedUserName;
  String? selectAssetCategoryId;
  String? selectedStatus;
  DateTime? selectedValidFrom;
  DateTime? selectedValidTill;

  String? tempSelectedUserId;
  String? tempSelectedUserName;
  String? tempSelectAssetCategoryId;
  String? tempSelectedStatus;
  DateTime? tempSelectedValidFrom;
  DateTime? tempSelectedValidTill;
  bool hasPendingCheckoutFilterChanges = false;
  String assetTypeSearchDraft = '';
  bool _didApplyCheckoutFiltersFromSheet = false;
  bool _didClearCheckoutFiltersFromSheet = false;

  List<String> selectedCheckInOutAssetCategoryIds = [];
  DateTime? selectedCheckInOutStartDate;
  DateTime? selectedCheckInOutEndDate;

  List<String> tempCheckInOutAssetCategoryIds = [];
  DateTime? tempCheckInOutStartDate;
  DateTime? tempCheckInOutEndDate;
  bool isCheckInOutAssetCategoryListVisible = false;
  String checkInOutAssetCategorySearchQuery = '';

  List<Map<String, String>> filterAssetTypes = [];
  static const List<Map<String, String>> defaultFilterStatuses = [
    {'id': 'rejected', 'name': 'Rejected'},
    {'id': 'expired', 'name': 'Expired'},
    {'id': 'approved', 'name': 'Approved'},
    {'id': 'pending_approval', 'name': 'Pending Approval'},
  ];
  List<Map<String, String>> filterStatuses = List<Map<String, String>>.from(
    defaultFilterStatuses,
  );
  bool isLoadingFilters = false;
  String? selectedUniqueIdentifier;
  String? selectedAssetIdForIdentifier;

  bool isAssetTypeListVisible = false;
  bool isStatusListVisible = false;
  bool isUniqueIdentifierListVisible = false;
  bool isCheckIn = false;
  bool ischeckout = false;
  bool uniqueid = false;
  bool isdate = false;
  bool istime = false;
  String? expandedCheckInCardId;
  String? expandedCheckOutCardId;
  String? expandedUniqueIdCardId;
  String? expandedUserNameCardId;
  String? expandedInByCardId;
  String? expandedOutByCardId;

  DateTime? selectedLogDate;
  DateTime? selectedLogEndDate;

  Timer? _debounce;
  Timer? _checkInOutDebounce;
  Timer? _logDebounce;

  final GlobalKey<ScaffoldState> checkInOutScaffoldKey = GlobalKey<ScaffoldState>();
  int checkInOutTabIndex = 0;

  void changeCheckInOutTab(int index) {
    checkInOutTabIndex = index;
    checkInOutSearchController.clear();
    logSearchController.clear();

    if (index == 0) {
      clearExpansionStates();
      getApprovedCheckoutsDetails();
    } else if (index == 1) {
      clearExpansionStates();
      selectedLogDate = DateTime.now();
      logDateController.text = DateTimeConversion.formatBackendDateWithIST(selectedLogDate!.toString());
      getAssetInOutLogs(date: logDateController.text);
    }
    update([assetCheckoutKey]);
  }

  void clearExpansionStates() {
    expandedCheckInCardId = null;
    expandedCheckOutCardId = null;
    expandedUniqueIdCardId = null;
    expandedUserNameCardId = null;
    expandedInByCardId = null;
    expandedOutByCardId = null;
    isCheckIn = false;
    ischeckout = false;
    uniqueid = false;
    update([assetWidgetKey, assetCheckoutKey]);
  }

  @override
  void onInit() {
    super.onInit();
    resetAllFilters();

    selectedLogDate = DateTime.now();
    logDateController.text = DateTimeConversion.formatBackendDateWithIST(selectedLogDate!.toString());

    assetTypeFocusNode.addListener(() {
      if (assetTypeFocusNode.hasFocus) {
        isAssetTypeListVisible = true;
        isUniqueIdentifierListVisible = false;
        update([assetCheckoutKey]);
      }
    });

    uniqueIdentifierFocusNode.addListener(() {
      if (uniqueIdentifierFocusNode.hasFocus) {
        if (selectedCheckoutName != null) {
          isUniqueIdentifierListVisible = true;
          isAssetTypeListVisible = false;
          update([assetCheckoutKey]);
        }
      }
    });
  }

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

  void onCheckInOutSearchChanged(String query) {
    if (_checkInOutDebounce?.isActive ?? false) _checkInOutDebounce!.cancel();
    _checkInOutDebounce = Timer(const Duration(milliseconds: 500), () {
      getApprovedCheckoutsDetails(search: query);
    });
  }

  void onLogSearchChanged(String query) {
    if (_logDebounce?.isActive ?? false) _logDebounce!.cancel();
    _logDebounce = Timer(const Duration(milliseconds: 500), () {
      getAssetInOutLogs(search: query);
    });
  }

  void onLogDateChanged(DateTime date) {
    selectedLogDate = date;
    selectedLogEndDate = null;
    logDateController.text = DateTimeConversion.formatBackendDateWithIST(date.toString());
    update([assetCheckoutKey]);
    getAssetInOutLogs();
  }

  void onLogRangeSelected(DateTime? start, DateTime? end) {
    selectedLogDate = start;
    selectedLogEndDate = end;

    if (start != null && end != null && start != end) {
      String startStr = DateTimeConversion.formatBackendDateWithIST(start.toString());
      String endStr = DateTimeConversion.formatBackendDateWithIST(end.toString());
      logDateController.text = "$startStr - $endStr";
    } else if (start != null) {
      logDateController.text = DateTimeConversion.formatBackendDateWithIST(start.toString());
    } else {
      logDateController.clear();
    }

    update([assetCheckoutKey]);
    getAssetInOutLogs();
  }

  void clearLogDate() {
    selectedLogDate = null;
    selectedLogEndDate = null;
    logDateController.clear();
    update([assetCheckoutKey]);
    getAssetInOutLogs();
  }

  List<ApprovedCheckout.Datum> approvedCheckoutList = [];
  bool isLoadingApprovedCheckouts = false;

  List<AssetLogs.Datum> assetLogsList = [];
  bool isLoadingAssetLogs = false;
  int totalAssetLogs = 0;
  List<AssetLogs.Datum> userAssetLogsList = [];
  bool isLoadingUserAssetLogs = false;
  int totalUserAssetLogs = 0;
  int totalApprovedCheckouts = 0;

  Future<void> getAssetInOutLogs({String? search, String? date, int page = 1, int limit = 10}) async {
    try {
      if (page == 1) {
        isLoadingAssetLogs = true;
        assetLogsList = [];
        isCheckIn = false;
        ischeckout = false;
        uniqueid = false;

        expandedCheckInCardId = null;
        expandedCheckOutCardId = null;
        expandedUniqueIdCardId = null;
        update([assetCheckoutKey]);
      }

      String logSearch = search ?? logSearchController.text;

      String logStartDate = "";
      String logEndDate = "";

      if (selectedLogDate != null) {
        logStartDate = DateFormat('yyyy/MM/dd').format(DateTimeConversion.convertUTCToIST(selectedLogDate!));
      }
      if (selectedLogEndDate != null) {
        logEndDate = DateFormat('yyyy/MM/dd').format(DateTimeConversion.convertUTCToIST(selectedLogEndDate!));
      }

      Map<String, dynamic> data = {
        'page': page,
        'limit': limit,
        if (logSearch.isNotEmpty) 'k': logSearch,
        if (logStartDate.isNotEmpty) 'start_date': logStartDate,
        if (logEndDate.isNotEmpty && logEndDate != logStartDate) 'end_date': logEndDate,
      };

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response =
          await checkoutRepo.getAssetInOutLogs(clientId: clientId, data: data);

      if (response != null && response.success == true) {
        if (page == 1) {
          assetLogsList = response.data;
        } else {
          assetLogsList.addAll(response.data);
        }
        totalAssetLogs = response.totalRecord ;
      }

      isLoadingAssetLogs = false;
      update([assetCheckoutKey]);
    } catch (e) {
      isLoadingAssetLogs = false;
      update([assetCheckoutKey]);
      LoggerService.log("Error fetching asset in out logs: $e");
    }
  }

  Future<void> getUserAssetInOutLogs({required String userId, int page = 1, int limit = 10}) async {
    try {
      if (page == 1) {
        isLoadingUserAssetLogs = true;
        userAssetLogsList = [];
        update([assetCheckoutKey]);
      }

      Map<String, dynamic> data = {
        'page': page,
        'limit': limit,
        'user_id': userId,
      };

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await checkoutRepo.getAssetInOutLogs(clientId: clientId, data: data);

      if (response != null && response.success == true) {
        if (page == 1) {
          userAssetLogsList = response.data;
        } else {
          userAssetLogsList.addAll(response.data );
        }
        totalUserAssetLogs = response.totalRecord ;
      }

      isLoadingUserAssetLogs = false;
      update([assetCheckoutKey]);
    } catch (e) {
      isLoadingUserAssetLogs = false;
      update([assetCheckoutKey]);
      LoggerService.log("Error fetching user asset in out logs: $e");
    }
  }

  Future<void> getApprovedCheckoutsDetails({String? search, int page = 1, int limit = 10}) async {
    try {
      if (page == 1) {
        isLoadingApprovedCheckouts = true;
        approvedCheckoutList = [];
        update([assetCheckoutKey]);
      }

      String checkInOutSearch = search ?? checkInOutSearchController.text;
      Map<String, dynamic> data = {
        'page': page,
        'limit': limit,
        'k': checkInOutSearch,
        if (selectedCheckInOutAssetCategoryIds.isNotEmpty) 'asset_category_ids': selectedCheckInOutAssetCategoryIds,
        if (selectedCheckInOutStartDate != null) 'valid_from': DateFormat('yyyy/MM/dd').format(selectedCheckInOutStartDate!),
        if (selectedCheckInOutEndDate != null) 'valid_till': DateFormat('yyyy/MM/dd').format(selectedCheckInOutEndDate!),
      };

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await checkoutRepo.getApprovedCheckoutsDetails(
          clientId: clientId, data: data);

      if (response != null && response.success) {
        if (page == 1) {
          approvedCheckoutList = response.data;
        } else {
          approvedCheckoutList.addAll(response.data);
        }
        totalApprovedCheckouts = response.totalRecord;
      }

      isLoadingApprovedCheckouts = false;
      update([assetCheckoutKey]);
    } catch (e) {
      isLoadingApprovedCheckouts = false;
      update([assetCheckoutKey]);
      LoggerService.log("Error fetching approved checkout details: $e");
    }
  }

  Future<void> assetCheckInOut(Map<String, dynamic> assetInOutData) async {
    try {
      showLoadingDialog();
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response =
          await checkoutRepo.assetCheckInOut(clientId, assetInOutData);

      if (response["success"] == true) {
        ToastServices.success("Success", response["message"]);
        await getApprovedCheckoutsDetails();
      } else {
        ToastServices.error("Error", response["message"]);
      }
    } catch (e) {
      LoggerService.log("Error in assetCheckInOut: $e");
      ToastServices.error("Error", "Something went wrong");
    } finally {
      hideLoadingDialog();
    }
  }

  Map<String, String> checkoutIdByName = {};
  Map<String, AllRequests.Datum> checkoutDataById = {};
  Map<String, CheckoutNames.Datum> checkoutNamesDataById = {};
  List<AllRequests.Datum> checkoutList = [];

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

  AllRequests.GetAllCheckoutRequest? assetCheckoutResponse;
  AllRequests.Datum? data;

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
        String uniqueId = assetData.asset.uniqueIdentifier;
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
    uniqueIdentifierSearchController.clear();

    if (selectedCheckoutName != null) {
      assetTypeSearchController.text = selectedCheckoutName!;
    }

    isAssetTypeListVisible = false;
    isUniqueIdentifierListVisible = false;
    update([assetCheckoutKey, listKey, uniqueIdentifierKey]);
  }

  void onAssetTypeSearchChanged(String query) {
    isAssetTypeListVisible = true;
    update([assetCheckoutKey]);
  }

  void toggleAssetTypeList() {
    isAssetTypeListVisible = !isAssetTypeListVisible;
    if (isAssetTypeListVisible) {
      isUniqueIdentifierListVisible = false;
    }
    update([assetCheckoutKey]);
  }

  void selectUniqueIdentifier(String? uniqueId, String? assetId) {
    selectedUniqueIdentifier = uniqueId;
    selectedAssetIdForIdentifier = assetId;

    if (uniqueId != null) {
      uniqueIdentifierController.text = uniqueId;
      uniqueIdentifierSearchController.text = uniqueId;
    } else {
      uniqueIdentifierController.clear();
      uniqueIdentifierSearchController.clear();
    }

    isUniqueIdentifierListVisible = false;
    update([uniqueIdentifierKey, createFormKey, assetCheckoutKey]);
  }

  void onUniqueIdentifierSearchChanged(String query) {
    isUniqueIdentifierListVisible = true;
    update([assetCheckoutKey]);
  }

  void toggleUniqueIdentifierList() {
    isUniqueIdentifierListVisible = !isUniqueIdentifierListVisible;
    if (isUniqueIdentifierListVisible) {
      isAssetTypeListVisible = false;
    }
    update([assetCheckoutKey]);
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

    update([createFormKey, assetCheckoutKey]);
  }

  // Set return date
  void setReturnDate(DateTime date) {
    selectedReturnDate = date;
    returnDateController.text = formatDate(date);
    update([createFormKey, assetCheckoutKey]);
  }

  Future<void> getAllAssetCheckoutRequest({String? search}) async {
    try {
      isLoading = true;
      currentPage = 1;
      checkoutList.clear();
      hasMoreData = true;
      update([assetCheckoutKey]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      Map<String, dynamic> activeFilters = getCheckoutFilters();
      Map<String, dynamic> requestData = {};
      String searchQuery = search ?? searchController.text;
      if (searchQuery.isNotEmpty) {
        requestData['k'] = searchQuery;
      }
      if (activeFilters['user_id_filter'] != null) {
        requestData['user_id_filter'] = activeFilters['user_id_filter'];
      }
      if (activeFilters['asset_category_id'] != null) {
        requestData['asset_category_id'] = activeFilters['asset_category_id'];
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
        page: 1,
        limit: 100000,
        data: requestData.isEmpty ? null : requestData,
      );

      if (response != null) {
        assetCheckoutResponse = response;
        checkoutList = response.data;
        totalRecords = response.totalRecord ;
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

  Future<void> refreshData() async {
    final String currentSearch = searchController.text;
    resetAllFilters();
    searchController.text = currentSearch;
    await getAllAssetCheckoutRequest(search: currentSearch);
  }

  Future<void> fetchCheckoutRequests(int page, int pageSize) async {
    if (isPaginating || !hasMoreData) return;
    try {
      isPaginating = true;
      update([assetCheckoutKey]);

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final nextPage = currentPage + 1;


      final Map<String, dynamic> activeFilters = getCheckoutFilters();
      final Map<String, dynamic> requestData = {};

      if (searchController.text.isNotEmpty) {
        requestData['k'] = searchController.text;
      }

      if (activeFilters['user_id_filter'] != null) {
        requestData['user_id_filter'] = activeFilters['user_id_filter'];
      }
      if (activeFilters['asset_category_id'] != null) {
        requestData['asset_category_id'] = activeFilters['asset_category_id'];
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
        page: 1,
        limit: 10000,
        data: requestData.isEmpty ? null : requestData,
      );

      if (response != null) {
        if (response.data.isNotEmpty) {
          final newItems = response.data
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

      if (response != null) {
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
    assetTypeSearchController.clear();
    uniqueIdentifierSearchController.clear();
    startDateController.clear();
    returnDateController.clear();
    selectedStartDate = null;
    selectedReturnDate = null;
    formSubmitted = false;
    selectedCheckoutDetails = null;
    isAssetTypeListVisible = false;
    isUniqueIdentifierListVisible = false;
  }

  Color getStatusColor(String? status) {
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

  void initTempFilters() {
    if (!hasPendingCheckoutFilterChanges) {
      tempSelectedUserId = selectedUserId;
      tempSelectedUserName = selectedUserName;
      tempSelectAssetCategoryId = selectAssetCategoryId;
      tempSelectedStatus = selectedStatus;
      tempSelectedValidFrom = selectedValidFrom;
      tempSelectedValidTill = selectedValidTill;
      assetTypeSearchDraft =
          getCheckoutAssetTypeNameById(tempSelectAssetCategoryId) ?? '';
    }
    assetTypeSearchController.text =
        assetTypeSearchDraft.isNotEmpty
            ? assetTypeSearchDraft
            : getCheckoutAssetTypeNameById(tempSelectAssetCategoryId) ?? '';
    closeCheckoutFilterDropdowns();

    // Sync shared AssetFilterController for the user dropdown UI
    try {
      if (Get.isRegistered<AssetFilterController>()) {
        final filterCtrl = Get.find<AssetFilterController>();
        if (tempSelectedUserId != null) {
          final user = filterCtrl.users.firstWhereOrNull(
            (u) => u['id'] == tempSelectedUserId,
          );
          filterCtrl.updateSelectedUser(
            tempSelectedUserId,
            user?['name'] ?? tempSelectedUserName,
          );
        } else {
          filterCtrl.clearUser();
        }
      }
    } catch (e) {}

    update(['checkout_filter_update', 'date_filter_update', 'filter_key']);
  }

  void setUserId(String? userId) {
    tempSelectedUserId = userId;
    tempSelectedUserName = _resolveCheckoutFilterUserName(userId);
    hasPendingCheckoutFilterChanges = true;
    update(['checkout_filter_update', 'filter_key']);
  }

  String? _resolveCheckoutFilterUserName(String? userId) {
    if (userId == null || userId.isEmpty) return null;

    try {
      if (Get.isRegistered<AssetFilterController>()) {
        final filterCtrl = Get.find<AssetFilterController>();
        if (filterCtrl.selectedUserId == userId &&
            filterCtrl.selectedUserName != null &&
            filterCtrl.selectedUserName!.isNotEmpty) {
          return filterCtrl.selectedUserName;
        }

        final user = filterCtrl.users.firstWhereOrNull((u) => u['id'] == userId);
        if (user?['name'] != null && user!['name']!.isNotEmpty) {
          return user['name'];
        }
      }
    } catch (e) {}

    return null;
  }

  void closeCheckoutFilterDropdowns() {
    isAssetTypeListVisible = false;
    isStatusListVisible = false;

    try {
      if (Get.isRegistered<AssetFilterController>()) {
        Get.find<AssetFilterController>().closeUserList();
      }
    } catch (e) {}

    update(['checkout_filter_update', 'filter_key']);
  }

  void openAssetTypeDropdown() {
    isAssetTypeListVisible = true;
    isStatusListVisible = false;

    try {
      if (Get.isRegistered<AssetFilterController>()) {
        Get.find<AssetFilterController>().closeUserList();
      }
    } catch (e) {}

    update(['checkout_filter_update']);
  }

  void toggleAssetTypeDropdown() {
    final shouldOpen = !isAssetTypeListVisible;
    isAssetTypeListVisible = shouldOpen;
    isStatusListVisible = false;

    if (shouldOpen) {
      try {
        if (Get.isRegistered<AssetFilterController>()) {
          Get.find<AssetFilterController>().closeUserList();
        }
      } catch (e) {}
    }

    update(['checkout_filter_update']);
  }

  void setAssetType(String? assetType) {
    tempSelectAssetCategoryId = assetType;
    assetTypeSearchDraft = getCheckoutAssetTypeNameById(assetType) ?? '';
    if (assetType == null) {
      assetTypeSearchController.clear();
    } else {
      assetTypeSearchController.text = assetTypeSearchDraft;
    }
    hasPendingCheckoutFilterChanges = true;
    isAssetTypeListVisible = false;
    isStatusListVisible = false;
    update(['checkout_filter_update']);
  }

  void openStatusDropdown() {
    isStatusListVisible = true;
    isAssetTypeListVisible = false;

    try {
      if (Get.isRegistered<AssetFilterController>()) {
        Get.find<AssetFilterController>().closeUserList();
      }
    } catch (e) {}

    update(['checkout_filter_update']);
  }

  void toggleStatusDropdown() {
    final shouldOpen = !isStatusListVisible;
    isStatusListVisible = shouldOpen;
    isAssetTypeListVisible = false;

    if (shouldOpen) {
      try {
        if (Get.isRegistered<AssetFilterController>()) {
          Get.find<AssetFilterController>().closeUserList();
        }
      } catch (e) {}
    }

    update(['checkout_filter_update']);
  }

  void setStatus(String? status) {
    tempSelectedStatus = status;
    hasPendingCheckoutFilterChanges = true;
    isStatusListVisible = false;
    update(['checkout_filter_update']);
  }

  String _normalizeStatusFilterValue(String? status) {
    if (status == null) return '';
    final normalized = status.trim().toLowerCase();
    if (normalized.isEmpty || normalized == 'select status') return '';
    if (normalized == 'pending approval') return 'pending_approval';
    return normalized.replaceAll(' ', '_');
  }

  void setValidFrom(DateTime? date) {
    tempSelectedValidFrom = date;
    hasPendingCheckoutFilterChanges = true;
    update(['date_filter_update']);
  }

  void setValidTill(DateTime? date) {
    tempSelectedValidTill = date;
    hasPendingCheckoutFilterChanges = true;
    update(['date_filter_update']);
  }

  void resetAllFilters() {
    selectedUserId = null;
    selectedUserName = null;
    selectAssetCategoryId = null;
    selectedStatus = null;
    selectedValidFrom = null;
    selectedValidTill = null;

    tempSelectedUserId = null;
    tempSelectedUserName = null;
    tempSelectAssetCategoryId = null;
    tempSelectedStatus = null;
    tempSelectedValidFrom = null;
    tempSelectedValidTill = null;
    hasPendingCheckoutFilterChanges = false;
    assetTypeSearchDraft = '';

    searchController.clear();
    assetTypeSearchController.clear();
    isStatusListVisible = false;

    try {
      if (Get.isRegistered<AssetFilterController>()) {
        Get.find<AssetFilterController>().clearUser();
      }
    } catch (e) {}

    update([assetCheckoutKey, 'date_filter_update', 'checkout_filter_update', 'filter_key']);
  }

  void initCheckInOutTempFilters() {
    tempCheckInOutAssetCategoryIds = List.from(selectedCheckInOutAssetCategoryIds);
    tempCheckInOutStartDate = selectedCheckInOutStartDate;
    tempCheckInOutEndDate = selectedCheckInOutEndDate;
    isCheckInOutAssetCategoryListVisible = false;
    checkInOutAssetCategorySearchQuery = '';
    _syncCheckInOutAssetCategoryLabel();
    update([checkInOutFilterUpdateKey]);
  }

  void setCheckInOutAssetCategory(String? categoryId) {
    if (categoryId != null && !tempCheckInOutAssetCategoryIds.contains(categoryId)) {
      tempCheckInOutAssetCategoryIds.add(categoryId);
    }
    isCheckInOutAssetCategoryListVisible = false;
    checkInOutAssetCategorySearchQuery = '';
    _syncCheckInOutAssetCategoryLabel();
    update([checkInOutFilterUpdateKey]);
  }

  void removeCheckInOutAssetCategory(String categoryId) {
    tempCheckInOutAssetCategoryIds.remove(categoryId);
    update([checkInOutFilterUpdateKey]);
  }

  void toggleCheckInOutAssetCategoryList() {
    isCheckInOutAssetCategoryListVisible = !isCheckInOutAssetCategoryListVisible;
    if (!isCheckInOutAssetCategoryListVisible) {
      checkInOutAssetCategorySearchQuery = '';
      checkInOutAssetCategorySearchController.clear();
    }
    update([checkInOutFilterUpdateKey]);
  }

  void onCheckInOutAssetCategorySearchChanged(String value) {
    checkInOutAssetCategorySearchQuery = value.trim().toLowerCase();
    if (!isCheckInOutAssetCategoryListVisible) {
      isCheckInOutAssetCategoryListVisible = true;
    }
    update([checkInOutFilterUpdateKey]);
  }

  List<Map<String, String>> get filteredCheckInOutAssetTypes {
    if (checkInOutAssetCategorySearchQuery.isEmpty) return filterAssetTypes;
    return filterAssetTypes
        .where((item) => (item['name'] ?? '')
            .toLowerCase()
            .contains(checkInOutAssetCategorySearchQuery))
        .toList();
  }

  void clearCheckInOutAssetCategorySelection() {
    tempCheckInOutAssetCategoryIds.clear();
    checkInOutAssetCategorySearchQuery = '';
    checkInOutAssetCategorySearchController.clear();
    update([checkInOutFilterUpdateKey]);
  }

  void setCheckInOutStartDate(DateTime? date) {
    tempCheckInOutStartDate = date;
    update([checkInOutFilterUpdateKey]);
  }

  void setCheckInOutEndDate(DateTime? date) {
    tempCheckInOutEndDate = date;
    update([checkInOutFilterUpdateKey]);
  }

  void clearCheckInOutFilters() {
    selectedCheckInOutAssetCategoryIds.clear();
    selectedCheckInOutStartDate = null;
    selectedCheckInOutEndDate = null;
    tempCheckInOutAssetCategoryIds.clear();
    tempCheckInOutStartDate = null;
    tempCheckInOutEndDate = null;
    isCheckInOutAssetCategoryListVisible = false;
    checkInOutAssetCategorySearchQuery = '';
    checkInOutAssetCategorySearchController.clear();
    update([checkInOutFilterUpdateKey]);
  }

  String? getCheckInOutAssetCategoryNameById(String? id) {
    if (id == null) return null;
    for (final item in filterAssetTypes) {
      if (item['id'] == id) return item['name'];
    }
    return null;
  }

  String? getCheckoutAssetTypeNameById(String? id) {
    if (id == null) return null;
    for (final item in filterAssetTypes) {
      if (item['id'] == id) return item['name'];
    }
    return null;
  }

  String? _getCheckInOutAssetCategoryNameById(String? id) {
    return getCheckInOutAssetCategoryNameById(id);
  }

  void _syncCheckInOutAssetCategoryLabel() {
    checkInOutAssetCategorySearchController.clear();
  }

  Future<void> applyCheckInOutFilters() async {
    selectedCheckInOutAssetCategoryIds = List.from(tempCheckInOutAssetCategoryIds);
    selectedCheckInOutStartDate = tempCheckInOutStartDate;
    selectedCheckInOutEndDate = tempCheckInOutEndDate;

    await getApprovedCheckoutsDetails();
  }

  void clearAllCheckoutFilters() {
    selectedUserId = null;
    selectedUserName = null;
    selectAssetCategoryId = null;
    selectedStatus = null;
    selectedValidFrom = null;
    selectedValidTill = null;

    tempSelectedUserId = null;
    tempSelectedUserName = null;
    tempSelectAssetCategoryId = null;
    tempSelectedStatus = null;
    tempSelectedValidFrom = null;
    tempSelectedValidTill = null;
    hasPendingCheckoutFilterChanges = false;
    assetTypeSearchDraft = '';

    // Do NOT clear searchController here if search is independent of the advanced filter
    // or clear it if it's meant to be part of the staging.
    // Let's keep search clearable too as it's part of "Clear All"
    searchController.clear();
    assetTypeSearchController.clear();
    closeCheckoutFilterDropdowns();

    // Sync AssetFilterController UI (shared)
    try {
      if (Get.isRegistered<AssetFilterController>()) {
        Get.find<AssetFilterController>().clearUser();
      }
    } catch (e) {}
    update(['date_filter_update', 'checkout_filter_update', 'filter_key']);
  }

  void discardCheckoutTempFilters() {
    tempSelectedUserId = selectedUserId;
    tempSelectedUserName = selectedUserName;
    tempSelectAssetCategoryId = selectAssetCategoryId;
    tempSelectedStatus = selectedStatus;
    tempSelectedValidFrom = selectedValidFrom;
    tempSelectedValidTill = selectedValidTill;
    hasPendingCheckoutFilterChanges = false;
    assetTypeSearchDraft =
        getCheckoutAssetTypeNameById(tempSelectAssetCategoryId) ?? '';
    assetTypeSearchController.text =
        assetTypeSearchDraft;

    closeCheckoutFilterDropdowns();

    try {
      if (Get.isRegistered<AssetFilterController>()) {
        final filterCtrl = Get.find<AssetFilterController>();
        if (tempSelectedUserId != null) {
          final user = filterCtrl.users.firstWhereOrNull(
            (u) => u['id'] == tempSelectedUserId,
          );
          filterCtrl.updateSelectedUser(
            tempSelectedUserId,
            user?['name'] ?? tempSelectedUserName,
          );
        } else {
          filterCtrl.clearUser();
        }
      }
    } catch (e) {}

    update(['date_filter_update', 'checkout_filter_update', 'filter_key']);
  }

  Map<String, dynamic> getCheckoutFilters() {
    Map<String, dynamic> filters = {};

    // Use staging variables for the filter sheet
    final userId = tempSelectedUserId;
    final categoryId = tempSelectAssetCategoryId;
    final status = tempSelectedStatus;
    final validFrom = tempSelectedValidFrom;
    final validTill = tempSelectedValidTill;

    if (userId != null && userId.isNotEmpty) {
      filters['user_id_filter'] = userId;
    }
    if (categoryId != null && categoryId.isNotEmpty) {
      filters['asset_category_id'] = categoryId;
    }
    if (status != null && status.isNotEmpty) {
      filters['status'] = status;
    }
    if (validFrom != null) {
      filters['validFrom'] =
          DateFormat('yyyy-MM-dd').format(validFrom);
    }
    if (validTill != null) {
      filters['validTill'] =
          DateFormat('yyyy-MM-dd').format(validTill);
    }

    return filters;
  }
  


  Future<void> applyCheckoutFilters({Map<String, dynamic>? filters}) async {
    try {
      isLoading = true;

      // Finalize filters from staging
      selectedUserId = tempSelectedUserId;
      selectedUserName = tempSelectedUserName;
      selectAssetCategoryId = tempSelectAssetCategoryId;
      selectedStatus = tempSelectedStatus;
      selectedValidFrom = tempSelectedValidFrom;
      selectedValidTill = tempSelectedValidTill;
      hasPendingCheckoutFilterChanges = false;
      assetTypeSearchDraft =
          getCheckoutAssetTypeNameById(tempSelectAssetCategoryId) ?? '';

      update([assetCheckoutKey]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      Map<String, dynamic> activeFilters = filters ?? getCheckoutFilters();

      Map<String, dynamic> requestData = {};
      if (searchController.text.isNotEmpty) {
        requestData['k'] = searchController.text;
      }

      if (activeFilters['user_id_filter'] != null) {
        requestData['user_id_filter'] = activeFilters['user_id_filter'];
      }
      if (activeFilters['asset_category_id'] != null) {
        requestData['asset_category_id'] = activeFilters['asset_category_id'];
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
        page: 1, // Reset to page 1 when applying filters
        limit: 100000, // Fetch all matching records for accurate pagination
        data: requestData.isEmpty ? null : requestData,
      );

      if (response != null) {
        assetCheckoutResponse = response;
        checkoutList = response.data ;
        totalRecords = response.totalRecord ;
        currentPage = 1;
        hasMoreData = checkoutList.length < totalRecords;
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

  void markCheckoutFilterSheetApplied() {
    _didApplyCheckoutFiltersFromSheet = true;
    _didClearCheckoutFiltersFromSheet = false;
  }

  bool checkoutFilterSheetApplied() {
    final didApply = _didApplyCheckoutFiltersFromSheet;
    _didApplyCheckoutFiltersFromSheet = false;
    return didApply;
  }

  void markCheckoutFilterSheetCleared() {
    _didClearCheckoutFiltersFromSheet = true;
    _didApplyCheckoutFiltersFromSheet = false;
  }

  bool consumeCheckoutFilterSheetCleared() {
    final didClear = _didClearCheckoutFiltersFromSheet;
    _didClearCheckoutFiltersFromSheet = false;
    return didClear;
  }

  void onAssetTypeFilterSearchChanged(String query) {
    assetTypeSearchDraft = query;
    tempSelectAssetCategoryId = null;
    hasPendingCheckoutFilterChanges = true;
    isAssetTypeListVisible = true;
    update(['checkout_filter_update']);
  }

  Future<void> fetchFilterDropdownData() async {
    if (isLoadingFilters) return;

    try {
      bool showLoading = filterAssetTypes.isEmpty;
      if (showLoading) {
        isLoadingFilters = true;
        update([checkInOutFilterUpdateKey, 'checkout_filter_update']);
      }

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId.isEmpty) return;

      final response = await checkoutRepo.getApprovedCheckoutsDetails(
        clientId: clientId,
        data: null,
      );

      if (response != null) {
        Map<String, String> typesMap = {};

        for (var item in response.data) {
          String categoryId = item.asset.assetCategory.assetCategoryId.toString() ;
          String categoryName = item.asset.assetCategory.name ;

          if (categoryId.isNotEmpty && categoryName.isNotEmpty) {
            if (item.asset.assetCategory.subType != null && item.asset.assetCategory.subType!.isNotEmpty) {
              categoryName += ' - ${item.asset.assetCategory.subType}';
            }
            typesMap[categoryId] = categoryName;
          }
        }

        if (typesMap.isNotEmpty) {
          filterAssetTypes = typesMap.entries
              .map((e) => {'id': e.key, 'name': e.value})
              .toList();

          LoggerService.log("Extracted ${filterAssetTypes.length} asset types from approved checkouts");
        }

        filterStatuses = List<Map<String, String>>.from(defaultFilterStatuses);
      }

      _syncCheckInOutAssetCategoryLabel();
      isLoadingFilters = false;
      update([checkInOutFilterUpdateKey, 'checkout_filter_update']);
    } catch (e) {
      isLoadingFilters = false;
      update([checkInOutFilterUpdateKey, 'checkout_filter_update']);
      LoggerService.log("Error in fetchFilterDropdownData: $e");
    }
  }

  bool isCheckInExpandedForCard(String cardId) =>
      expandedCheckInCardId == cardId;

  bool isCheckOutExpandedForCard(String cardId) =>
      expandedCheckOutCardId == cardId;

  bool isUniqueIdExpandedForCard(String cardId) =>
      expandedUniqueIdCardId == cardId;

  void checkInFun(String cardId) {
    if (expandedCheckInCardId == cardId) {
      expandedCheckInCardId = null;
      isCheckIn = false;
    } else {
      expandedCheckInCardId = cardId;
      expandedCheckOutCardId = null;
      expandedUniqueIdCardId = null;
      expandedUserNameCardId = null;
      isCheckIn = true;
      ischeckout = false;
      uniqueid = false;
    }
    update([assetWidgetKey, assetCheckoutKey]);
  }

  void checkOutFun(String cardId) {
    if (expandedCheckOutCardId == cardId) {
      expandedCheckOutCardId = null;
      ischeckout = false;
    } else {
      expandedCheckOutCardId = cardId;
      expandedCheckInCardId = null;
      expandedUniqueIdCardId = null;
      expandedUserNameCardId = null;
      ischeckout = true;
      isCheckIn = false;
      uniqueid = false;
    }
    update([assetWidgetKey, assetCheckoutKey]);
  }

  void uniqueIdFun(String cardId) {
    if (expandedUniqueIdCardId == cardId) {
      expandedUniqueIdCardId = null;
      uniqueid = false;
    } else {
      expandedUniqueIdCardId = cardId;
      expandedCheckInCardId = null;
      expandedCheckOutCardId = null;
      expandedUserNameCardId = null;
      uniqueid = true;
      isCheckIn = false;
      ischeckout = false;
    }
    update([assetWidgetKey, assetCheckoutKey]);

    isdate = !isdate;
    if (isdate) {
      istime = false;
    }
    update([assetWidgetKey, assetCheckoutKey]);
  }

  void userName(String cardId) {
    if (expandedUserNameCardId == cardId) {
      expandedUserNameCardId = null;
    } else {
      expandedUserNameCardId = cardId;
      expandedCheckInCardId = null;
      expandedCheckOutCardId = null;
      expandedUniqueIdCardId = null;
    }
    update([assetWidgetKey, assetCheckoutKey]);
  }

  void inByFun(String cardId) {
    if (expandedInByCardId == cardId) {
      expandedInByCardId = null;
    } else {
      expandedInByCardId = cardId;
      expandedCheckInCardId = null;
      expandedCheckOutCardId = null;
      expandedUniqueIdCardId = null;
      expandedUserNameCardId = null;
      expandedOutByCardId = null;
    }
    update([assetWidgetKey, assetCheckoutKey]);
  }

  void outByFun(String cardId) {
    if (expandedOutByCardId == cardId) {
      expandedOutByCardId = null;
    } else {
      expandedOutByCardId = cardId;
      expandedCheckInCardId = null;
      expandedCheckOutCardId = null;
      expandedUniqueIdCardId = null;
      expandedUserNameCardId = null;
      expandedInByCardId = null;
    }
    update([assetWidgetKey, assetCheckoutKey]);
  }

  void timeFun() {
    istime = !istime;
    if (istime) {
      isdate = false;
    }
    update([assetWidgetKey]);
  }
}
