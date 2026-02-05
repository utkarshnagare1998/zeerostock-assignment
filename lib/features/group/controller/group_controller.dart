// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/login/controller/login_controller.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/mic/device_helper.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../profile/repo/profile_repo.dart';
import '../model/group_reponse_model.dart';
import '../repo/group_repo.dart';

class GroupController extends GetxController {
  final LoginController loginController = Get.find<LoginController>();

  /// Widget Id
  static const String groupDataWidgetKey = 'groupDataWidgetKey';
  static const String checkApplyScreen = 'checkApplyScreen';
  static const String checkDeviceScreenkey = 'checkDeviceScreenkey';

  /// Network Service
  final GroupRepo groupRepo = GroupRepo();

  /// Search functionality
  final TextEditingController searchController = TextEditingController();
  String _searchQuery = '';
  @override
  void onInit() {
    getAllGroupData();
    super.onInit();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  GroupResponseModel? _groupResopnsedata;
  GroupResponseModel? _originalGroupData; // Store original data for filtering
  bool isLoading = false;
  bool isLoadingMore = false;
  int currentPage = 1;
  int totalPages = 1;
  int totalRecords = 0;
  final int pageSize = 10;

  /// Getter for _groupResopnsedata
  GroupResponseModel? get groupDataResponse => _groupResopnsedata;
  String get searchQuery => _searchQuery;

  Future getAllGroupData({String? orgnName, bool isRefresh = false}) async {
    try {
      if (isRefresh) {
        currentPage = 1;
        _groupResopnsedata = null;
      }
      isLoading = true;
      update([groupDataWidgetKey]);

      final response = await groupRepo.getGroupData(
        userId: GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString()),
        orgnName: orgnName,
        page: currentPage,
        limit: pageSize,
      );

      if (response != null) {
        _handlePagination(response, isRefresh: isRefresh);
        if (orgnName == null || orgnName.isEmpty) _originalGroupData = _groupResopnsedata;
      }
      isLoading = false;
      update([groupDataWidgetKey]);
    } catch (e) {
      isLoading = false;
      update([groupDataWidgetKey]);
      ToastServices.error("Error", "Something went wrong!");
    }
  }

  Future<void> loadMoreGroups() async {
    if (isLoadingMore || currentPage >= totalPages) return;
    try {
      isLoadingMore = true;
      final response = await groupRepo.getGroupData(
        userId: GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString()),
        orgnName: _searchQuery.isNotEmpty ? _searchQuery : null,
        page: ++currentPage,
        limit: pageSize,
      );

      if (response != null) _handlePagination(response);
      update([groupDataWidgetKey]);
    } catch (e) {
      currentPage--;
      LoggerService.log("Error in loadMoreGroups: $e");
    } finally {
      isLoadingMore = false;
    }
  }

  void _handlePagination(GroupResponseModel response, {bool isRefresh = false}) {
    if (isRefresh || _groupResopnsedata == null || currentPage == 1) {
      _groupResopnsedata = response;
    } else {
      for (var client in (response.clients ?? [])) {
        if (!_groupResopnsedata!.clients!.any((c) => c.id == client.id)) {
          _groupResopnsedata!.clients!.add(client);
        }
      }
      _groupResopnsedata!.pagination = response.pagination;
    }

    final p = _groupResopnsedata?.pagination;
    totalRecords = p?.totalCount ?? 0;
    totalPages = p?.totalPages ?? 1;
    currentPage = p?.page ?? currentPage;

    if (totalRecords == 0 && (_groupResopnsedata?.clients?.isNotEmpty ?? false)) {
      totalRecords = _groupResopnsedata!.clients!.length + ((response.clients?.length ?? 0) >= pageSize ? 1 : 0);
      totalPages = (response.clients?.length ?? 0) >= pageSize ? currentPage + 1 : currentPage;
    }
  }

  Future<bool> getCheckDeviceData({String? clientId}) async {
    try {
      update([checkDeviceScreenkey]);

      await groupRepo.getDeviceData(clientId: clientId);
      update([groupDataWidgetKey]);

      return true;
    } catch (e) {
      isLoading = false;
      update([checkDeviceScreenkey]);
      loginController.resetPhoneOtp();

      String errorMessage = "Something went wrong. Please try again later!";
      if (e is DioError && e.response?.data['message'] != null) {
           errorMessage = (e.response?.data['message'] ?? "Unknown error"
                )
            .toString();
      }

      ToastServices.error("Error", errorMessage);
      return false;
    }
  }

  // Method to handle search
  void onSearchChanged(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      // Reset when search is cleared
      getAllGroupData(isRefresh: true);
    } else {
      // Filter data locally first for immediate response
      filterGroupsLocally(query);
      // Then call API for server-side filtering (debounced)
      _debounceApiCall(query);
    }
  }

  // Local filtering for immediate response
  void filterGroupsLocally(String query) {
    if (_originalGroupData?.clients != null) {
      final filteredClients = _originalGroupData!.clients!.where((client) {
        if (client.orgnDetails != null && client.orgnDetails!.isNotEmpty) {
          final orgnName = client.orgnDetails!.first.orgnName ?? '';
          return orgnName.toLowerCase().contains(query.toLowerCase());
        }
        return false;
      }).toList();

      // Create a new GroupResponseModel with filtered data
      _groupResopnsedata = GroupResponseModel(
        clients: filteredClients,
        // Copy other properties if they exist in your model
      );
      update([groupDataWidgetKey]);
    }
  }

  // Debounce API calls to avoid too many requests
  Timer? _debounceTimer;
  void _debounceApiCall(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      getAllGroupData(orgnName: query, isRefresh: true);
    });
  }

  // Method to clear search
  void clearSearch() {
    searchController.clear();
    _searchQuery = '';
    getAllGroupData(isRefresh: true);
  }

  Future<void> saveFirebaseToken(String token) async {
    Map<String, dynamic> data = {
      "client_id":
          GetStorage().read(LocalStorageKeyStrings.clientId).toString(),
      "userId":
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString(),
      "appId": EndPoint.appId,
      "firebaseToken": token,
    };
    final response = await groupRepo.saveFirebaseToken(data);
    if (response) {
      LoggerService.log("hellos sucaslkjdfoasfd");
    } else {
      ToastServices.error("error", "Notification Token Is Not Set !");
    }
  }

Future<void> updateAvailabilityAfterGroupSelection(String clientId) async {
  try {
    final String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
    final String? currentClientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    final ProfileRepo profileRepo = ProfileRepo();
    
    if (currentClientId != null && currentClientId.isNotEmpty && currentClientId != clientId) {
      
      final Map<String, dynamic> offlinePayload = await DeviceHelper().generateAvailabilityPayload(
        userId,
        4, 
      );
      await profileRepo.userAvailability(currentClientId, userId, offlinePayload);
    }
    
    await GetStorage().write(LocalStorageKeyStrings.clientId, clientId);
    
    
    final Map<String, dynamic> availablePayload = await DeviceHelper().generateAvailabilityPayload(
      userId,
      1,
    );
    
    final bool success = await profileRepo.userAvailability(clientId, userId, availablePayload);
    
    if (success) {
      GetStorage().write('user_availability', 1);
    } else {
      LoggerService.log(" Failed to set new group availability");
    }
  } catch (e) {
    LoggerService.log(" Error updating user availability after group selection: $e");
  }
}

Future<void> handleLogout() async {
  try {
    final String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
    final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    final ProfileRepo profileRepo = ProfileRepo();
    
    if (clientId != null && clientId.isNotEmpty) {      
      final Map<String, dynamic> offlinePayload = await DeviceHelper().generateAvailabilityPayload(
        userId,
        4, 
      );
      
      await profileRepo.userAvailability(clientId, userId, offlinePayload);
    }
  } catch (e) {
    LoggerService.log(" Error setting offline on logout: $e");
  }
}

Future<void> handleLogin(String clientId) async {
  try {
    final String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
    final ProfileRepo profileRepo = ProfileRepo();
    
    final Map<String, dynamic> availablePayload = await DeviceHelper().generateAvailabilityPayload(
      userId,
      1, 
    );
    
    final bool success = await profileRepo.userAvailability(clientId, userId, availablePayload);
    
    if (success) {
      GetStorage().write('user_availability', 1);
    }
  } catch (e) {
    LoggerService.log(" Error setting available on login: $e");
  }
}
}
