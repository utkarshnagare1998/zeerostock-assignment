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

class AssetCheckoutController extends GetxController {
  // Widget Keys
  final String assetCheckoutKey = "assetCheckoutKey";
  final String createFormKey = "createFormKey";
  final String applyButtonKey = 'applyButtonKey';
  final String listKey = 'listKey';

  final TextEditingController reasonController = TextEditingController();
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController returnDateController = TextEditingController();
  final TextEditingController uniqueIdentifierController = TextEditingController();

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

  List<Map<String, dynamic>> get getAssetCheckoutList {
    if (checkoutIdByName.isEmpty) {
      return [
        {"id": "NA", "name": "No assets available", "enable": false}
      ];
    }
    return checkoutIdByName.entries
        .map((e) => {'id': e.key, 'name': e.value})
        .toList();
  }

  void selectAssetCheckout(String? assetId) {
    selectedCheckoutId = assetId;
    selectedCheckoutName = assetId != null ? checkoutIdByName[assetId] : null;
    
    if (assetId != null && checkoutNamesDataById.containsKey(assetId)) {
      final selectedAsset = checkoutNamesDataById[assetId];
      uniqueIdentifierController.text = selectedAsset?.asset.uniqueIdentifier ?? '';
    } else {
      uniqueIdentifierController.clear();
    }
    
    update([assetCheckoutKey, listKey]);
  }

  String formatDate(DateTime date) {
    return DateFormat('dd-MM-yyyy').format(date);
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

  Future<void> getAllAssetCheckoutRequest() async {
    try {
      isLoading = true;
      currentPage = 1;
      checkoutList.clear();
      hasMoreData = true;
      update([assetCheckoutKey]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      final response = await checkoutRepo.getAllCheckoutRequest(
        clientId: clientId,
        page: currentPage,
        limit: pageSize,
      );

      if (response != null) {
        assetCheckoutResponse = response;
        checkoutList = response.data ?? [];
        totalRecords = response.totalRecord ?? 0;
        hasMoreData = checkoutList.length < totalRecords;
        LoggerService.log(
            "Successfully loaded ${checkoutList.length} asset requests");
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
      LoggerService.log("Error fetching asset requests: $e");
      ToastServices.error("Error", "Failed to load asset requests");
    }
  }

  Future<void> createCheckoutRequest() async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (selectedCheckoutId == null) {
        ToastServices.error('Error', 'Please Select a asset name');
        return;
      }

      showLoadingDialog();
      isCreating = true;
      update([applyButtonKey]);

      final Map<String, dynamic> assetRequest = {
        'asset_id': selectedCheckoutId,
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
  }

   Color getAssetStatusColor(String? status) {
    if (status == null) return Colors.grey;

    switch (status.toUpperCase()) {
      case 'APPROVE':
        return Colors.green;
      case 'PENDING APPROVAL':
        return const Color(0xffeab308);
      case 'CANCLED':
        return const Color(0xfff97316);
      case 'REJECTED':
        return AppColors.redColorDark;
      default:
        return Colors.grey;
    }
  }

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