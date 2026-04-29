import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/mic/office_book_webluncher.dart'; // Added
import '../../../utils/logger_service.dart'; // Added
import '../../leave/repo/leave_repo.dart'; // Added
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../leave_request/controller/leave_request_controller.dart';
import '../model/comoff_request_responce_model.dart';
import '../model/regulation_request_response_model.dart';
import '../model/get_break_adjustment_requests.dart';
import '../../leave/model/get_hybrid_work_approval_request_model.dart';
import '../model/invalid_attendance_request_model.dart' as invalid_attn;
import '../model/get_outdoor_duty_my_approval_requests_model.dart' as outdoor_duty;
import '../repo/regulation_repo.dart';

class RegularizationController extends GetxController {
  static String uiUpdate = 'regulationUpdate';
  static String selectionUpdate = 'selectionUpdate';
  
  int _selectionRebuildKey = 0;
  int get selectionRebuildKey => _selectionRebuildKey;

  bool isLoading = false;
  bool isPaginationLoading = false;
  int currentPage = 1;
  int pageSize = 10;
  int totalRequests = 0;
  bool hasMoreData = true;

  String selectedType = 'regularization';
  final Map<String, String> _selectedStatusByTab = {
    'regularization': 'pending',
    'comp-off': 'pending',
    'leaves': 'pending',
    'break-adjustment': 'pending',
    'hybrid-work': 'pending',
    'invalid-attendance': 'pending',
    'outdoor': 'pending',
  };

  String breakAdjustmentSearch = '';
  DateTime? breakAdjustmentStartDate;
  DateTime? breakAdjustmentEndDate;

  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  Timer? _searchDebounce;

  void setSearchQuery(String query) {
    searchQuery = query;
    currentPage = 1;
    hasMoreData = true;
    totalRequests = 0; 
    
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      if (selectedType == 'regularization') {
        allregularizationrequests.clear();
        getAllRegulizationRequest(page: 1, pageSize: pageSize, reset: true);
      } else if (selectedType == 'comp-off') {
        allcompensatoryOffRequests.clear();
        getAllComOffRequest(page: 1, pageSize: pageSize, reset: true);
      } else if (selectedType == 'leaves') {
        final LeaveRequestController leaveCtrl = Get.find<LeaveRequestController>();
        leaveCtrl.getAllLeaveRequest(searchQuery: searchQuery);
      } else if (selectedType == 'break-adjustment') {
        allBreakAdjustmentRequests.clear();
        getAllBreakAdjustmentRequest(page: 1, pageSize: pageSize, reset: true);
      } else if (selectedType == 'hybrid-work') {
        allHybridApprovalRequests.clear();
        getAllHybridApprovalRequest(page: 1, pageSize: pageSize, reset: true);
      } else if (selectedType == 'invalid-attendance') {
        allInvalidAttendanceRequests.clear();
        getAllInvalidAttendanceRequest(page: 1, pageSize: pageSize, reset: true);
      } else if (selectedType == 'outdoor') {
        allOutdoorDutyRequests.clear();
        getAllOutdoorDutyRequest(page: 1, pageSize: pageSize, reset: true);
      }
      update([uiUpdate]);
    });
    
    update([uiUpdate]);
  }

  void clearSearch() {
    searchController.clear();
    searchQuery = '';
    update([uiUpdate]);
  }

  String getSearchHintForCurrentTab() {
    switch (selectedType) {
      case 'regularization':
        return 'Search regularization requests';
      case 'comp-off':
        return 'Search compensatory off requests';
      case 'leaves':
        return 'Search leave requests';
      case 'break-adjustment':
        return 'Search break adjustment requests';
      case 'hybrid-work':
        return 'Search hybrid work requests';
      case 'invalid-attendance':
        return 'Search invalidate requests';
      case 'outdoor':
        return 'Search outdoor duty requests';
      default:
        return 'Search...';
    }
  }

  void clearBreakAdjustmentFilters() {
    breakAdjustmentSearch = '';
    breakAdjustmentStartDate = null;
    breakAdjustmentEndDate = null;
    update([uiUpdate]);
  }

  String getSelectedStatusForTab(String tab) {
    return _selectedStatusByTab[tab] ?? 'pending';
  }

  String get currentSelectedStatus => getSelectedStatusForTab(selectedType);

  void setSelectedStatusForCurrentTab(String status) {
    _selectedStatusByTab[selectedType] = status;
    clearSelectionsForCurrentTab();
    update([uiUpdate]);
  }

  void resetAllStatusesToPending() {
    _selectedStatusByTab.updateAll((key, value) => 'pending');
    update([uiUpdate]);
  }

  final List<RegularizationRequest> allregularizationrequests = [];
  final List<CompensatoryOffRequest> allcompensatoryOffRequests = [];
  final List<Datum> allBreakAdjustmentRequests = [];
  final List<HybridApprovalRequest> allHybridApprovalRequests = [];
  final List<invalid_attn.Datum> allInvalidAttendanceRequests = [];
  final List<outdoor_duty.Datum> allOutdoorDutyRequests = [];

  final Set<String> _selectedRegularizationIds = {};
  final Set<String> _selectedComOffIds = {};
  bool _masterRegularizationChecked = false;
  bool _masterComOffChecked = false;
  bool _regularizationSelectionMode = false;
  bool _comOffSelectionMode = false;

  bool get masterCheckedForCurrentTab {
    return selectedType == 'regularization'
        ? _masterRegularizationChecked
        : _masterComOffChecked;
  }
  
  bool masterCheckedForTab(String tab) {
    return tab == 'regularization' ? _masterRegularizationChecked : _masterComOffChecked;
  }

  bool get hasAnySelectionInCurrentTab =>
      selectedType == 'regularization' ? _selectedRegularizationIds.isNotEmpty : _selectedComOffIds.isNotEmpty;

  int get selectionCountForCurrentTab =>
      selectedType == 'regularization' ? _selectedRegularizationIds.length : _selectedComOffIds.length;

  bool get shouldShowCheckboxesForCurrentTab {
    return selectedType == 'regularization' ? _regularizationSelectionMode : _comOffSelectionMode;
  }
  
  bool shouldShowCheckboxesForTab(String tab) {
    return tab == 'regularization' ? _regularizationSelectionMode : _comOffSelectionMode;
  }

  void clearSelectionsForCurrentTab() {
    if (selectedType == 'regularization') {
      _selectedRegularizationIds.clear();
      _masterRegularizationChecked = false;
      _regularizationSelectionMode = false;
    } else if (selectedType == 'comp-off') {
      _selectedComOffIds.clear();
      _masterComOffChecked = false;
      _comOffSelectionMode = false;
    }
    update([uiUpdate]);
    update();
    Future.microtask(() {
      update([uiUpdate]);
      update();
    });
  }
  
  void clearAllSelectionsImmediately() {
    _selectedRegularizationIds.clear();
    _masterRegularizationChecked = false;
    _regularizationSelectionMode = false;
    
    _selectedComOffIds.clear();
    _masterComOffChecked = false;
    _comOffSelectionMode = false;
    
    update([uiUpdate]);
    update();
    Future.microtask(() {
      update([uiUpdate]);
      update();
    });
  }

  void clearAllSelections() {
    _selectedRegularizationIds.clear();
    _masterRegularizationChecked = false;
    _regularizationSelectionMode = false;
    
    _selectedComOffIds.clear();
    _masterComOffChecked = false;
    _comOffSelectionMode = false;
    
    update([uiUpdate]);
    update();
  }

  bool _isRegularizationEligibleForBulk(RegularizationRequest r) {
    if ((r.status ?? '').toLowerCase() != 'pending') return false;
    final logs = r.logs;
    String? totalHours;
    if (logs != null && logs is List && logs.isNotEmpty) {
      for (final log in logs) {
        if (log is Map && log.containsKey('total_hours')) {
          totalHours = log['total_hours']?.toString();
          break;
        }
      }
    }
    final shiftTotalTime = r.shift?.totalTime;
    if (totalHours == null || shiftTotalTime == null || totalHours.isEmpty || shiftTotalTime.isEmpty) {
      return true; // no red condition if missing
    }
    int parseMinutes(String t) {
      final parts = t.split(':');
      if (parts.length >= 2) {
        final h = int.tryParse(parts[0]) ?? 0;
        final m = int.tryParse(parts[1]) ?? 0;
        return h * 60 + m;
      }
      return 0;
    }
    final totalMin = parseMinutes(totalHours);
    final shiftMin = parseMinutes(shiftTotalTime);
    return totalMin >= shiftMin;
  }

  bool canSelectRegularization(RegularizationRequest r) => _isRegularizationEligibleForBulk(r);

  void toggleMasterCheckboxForCurrentTab(bool value, {String? forceTab}) {
    final tabToUse = forceTab ?? selectedType;
    
    if (tabToUse == 'regularization') {
      if (value) {
        _selectedRegularizationIds.clear();
        _regularizationSelectionMode = true;
        
        final List<String> idsToSelect = [];
        for (final r in allregularizationrequests) {
          if (_isRegularizationEligibleForBulk(r) && (r.id != null)) {
            idsToSelect.add(r.id!);
          }
        }
        
        _selectedRegularizationIds.addAll(idsToSelect);
        _masterRegularizationChecked = idsToSelect.isNotEmpty;
        
        if (idsToSelect.isEmpty) {
          _regularizationSelectionMode = false;
          _masterRegularizationChecked = false;
        }
      } else {
        _selectedRegularizationIds.clear();
        _regularizationSelectionMode = false;
        _masterRegularizationChecked = false;
      }
    } else if (tabToUse == 'comp-off') {
      if (value) {
        _selectedComOffIds.clear();
        _comOffSelectionMode = true;
        
        final List<String> idsToSelect = [];
        for (final r in allcompensatoryOffRequests) {
          final status = (r.status ?? '').toLowerCase();
          final isPending = status == 'pending';
          if (isPending && (r.id != null)) {
            idsToSelect.add(r.id!);
          }
        }
        
        _selectedComOffIds.addAll(idsToSelect);
        _masterComOffChecked = idsToSelect.isNotEmpty;
        
        if (idsToSelect.isEmpty) {
          _comOffSelectionMode = false;
          _masterComOffChecked = false;
        }
      } else {
        _selectedComOffIds.clear();
        _comOffSelectionMode = false;
        _masterComOffChecked = false;
      }
    }
    
    _selectionRebuildKey++;
    
    update([uiUpdate, selectionUpdate]);
    update();
    update([selectionUpdate]);
    update();
    update([selectionUpdate]);
    update();
    
    Future.microtask(() {
      update([uiUpdate, selectionUpdate]);
      update([selectionUpdate]);
      update();
      update([selectionUpdate]);
    });
    
    Future.delayed(const Duration(milliseconds: 0), () {
      update([selectionUpdate]);
      update();
    });
    
    Future.delayed(const Duration(milliseconds: 5), () {
      update([selectionUpdate]);
      update();
    });
    
    Future.delayed(const Duration(milliseconds: 10), () {
      update([uiUpdate, selectionUpdate]);
      update([selectionUpdate]);
      update();
    });
    
    Future.delayed(const Duration(milliseconds: 20), () {
      update([selectionUpdate]);
    });
    
    Future.delayed(const Duration(milliseconds: 50), () {
      update([selectionUpdate]);
    });
    
    Future.delayed(const Duration(milliseconds: 100), () {
      update([selectionUpdate]);
    });
  }

  void _updateMasterCheckboxState() {
    if (selectedType == 'regularization') {
      final eligibleIds = <String>[];
      for (final r in allregularizationrequests) {
        if (_isRegularizationEligibleForBulk(r) && (r.id != null)) {
          eligibleIds.add(r.id!);
        }
      }
      _masterRegularizationChecked = _regularizationSelectionMode && 
          eligibleIds.isNotEmpty && 
          eligibleIds.every((id) => _selectedRegularizationIds.contains(id));
    } else if (selectedType == 'comp-off') {
      final eligibleIds = <String>[];
      for (final r in allcompensatoryOffRequests) {
        if ((r.status ?? '').toLowerCase() == 'pending' && (r.id != null)) {
          eligibleIds.add(r.id!);
        }
      }
      _masterComOffChecked = _comOffSelectionMode && 
          eligibleIds.isNotEmpty && 
          eligibleIds.every((id) => _selectedComOffIds.contains(id));
    }
  }

  bool isCardSelected(String id, {String? forceTab}) {
    final tabToUse = forceTab ?? selectedType;
    return tabToUse == 'regularization'
        ? _selectedRegularizationIds.contains(id)
        : _selectedComOffIds.contains(id);
  }

  void toggleCardSelection(String id, bool selected) {
    if (selectedType == 'regularization') {
      _regularizationSelectionMode = true; 
      if (selected) {
        _selectedRegularizationIds.add(id);
      } else {
        _selectedRegularizationIds.remove(id);
      }
      _updateMasterCheckboxState();
      if (_selectedRegularizationIds.isEmpty) {
        _regularizationSelectionMode = false;
        _masterRegularizationChecked = false;
      }
    } else if (selectedType == 'comp-off') {
      _comOffSelectionMode = true; 
      if (selected) {
        _selectedComOffIds.add(id);
      } else {
        _selectedComOffIds.remove(id);
      }
      _updateMasterCheckboxState();
      if (_selectedComOffIds.isEmpty) {
        _comOffSelectionMode = false;
        _masterComOffChecked = false;
      }
    }
    
    _selectionRebuildKey++;
    
    update([uiUpdate, selectionUpdate]);
    update();
    update([selectionUpdate]);
    update();
    Future.microtask(() {
      update([uiUpdate, selectionUpdate]);
      update([selectionUpdate]);
      update();
    });
    Future.delayed(const Duration(milliseconds: 10), () {
      update([selectionUpdate]);
      update();
    });
    
    Future.delayed(const Duration(milliseconds: 50), () {
      update([uiUpdate, selectionUpdate]);
      update([selectionUpdate]);
    });
  }

  @override
  void onInit() {
    selectedType = 'regularization';
    super.onInit();
  }
  Map<String, bool> isExpandedMap = {};

  int expandedReasonIndex = -1;
  int expandedCancelIndex = -1;
  String? expandedInfoKey;

  void toggleInfoExpansion(String key) {
    if (expandedInfoKey == key) {
      expandedInfoKey = null;
    } else {
      expandedInfoKey = key;
    }
    update([uiUpdate]);
  }

  bool isInfoExpanded(String key) {
    return expandedInfoKey == key;
  }

  bool isCardExpanded(int index) => expandedReasonIndex == index;

  void toggleCardExpansion(int index) {
    if (expandedReasonIndex == index) {
      expandedReasonIndex = -1;
    } else {
      expandedReasonIndex = index;
      expandedInfoKey = null; 
    }
    update([uiUpdate]);
  }

  void resetCardExpansion() {
    expandedReasonIndex = -1;
    expandedCancelIndex = -1;
    expandedInfoKey = null;
    update([uiUpdate]);
  }

  bool isCancelReasonExpanded(int index) => expandedCancelIndex == index;

  void toggleCancelReasonExpansion(int index) {
    if (expandedCancelIndex == index) {
      expandedCancelIndex = -1;
    } else {
      expandedCancelIndex = index;
    }
    update([uiUpdate]);
  }

  @override
  void dispose() {
    expandedReasonIndex = -1;
    expandedCancelIndex = -1;
    super.dispose();
  }

  final IRegulationRepo _regulationRepo = RegulationRepo();
  RegulationRequestResponseModel? _requestResponseModelData;

  RegulationRequestResponseModel? get regulationResponseData =>
      _requestResponseModelData;
  ComOffResponseModel? _comOffResponseModelData;

  ComOffResponseModel? get comOffResponseModelData => _comOffResponseModelData;

  Future<void> getAllRegulizationRequest({
    required int page,
    required int pageSize,
    bool reset = false,
  }) async {
    final originalSearchQuery = searchQuery;
    try {
      if (page == 1 || reset) {
        isLoading = true;
        allregularizationrequests.clear();
        totalRequests = 0;
        currentPage = 1;
      } else {
        isPaginationLoading = true;
      }
      update([uiUpdate]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String? currentUserId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      Map<String, dynamic> queryParams = {
        "page": page.toString(),
        "limit": pageSize.toString(),
        "status": getSelectedStatusForTab('regularization'),
        "client_id": clientId,
      };
      if (searchQuery.isNotEmpty) {
        queryParams["k"] = searchQuery;
      }

      final response =
          await _regulationRepo.getAllRegulizationRequests(data: queryParams);

      if (searchQuery != originalSearchQuery && page == 1) {
        return;
      }

      if (response != null && response.regularizationRequest != null) {
        _requestResponseModelData = response;

        allregularizationrequests.addAll(response.regularizationRequest!);
        totalRequests = response.totalRegularizationRequest ??
            allregularizationrequests.length;
        hasMoreData = allregularizationrequests.length < totalRequests;
        currentPage = page;
        
        if (selectedType == 'regularization') {
          _selectedRegularizationIds.clear();
          _regularizationSelectionMode = false;
          _masterRegularizationChecked = false;
          update([uiUpdate]);
        }
      } else {
        totalRequests = 0;
        hasMoreData = false;
      }
      resetCardExpansion();
    } catch (e) {
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    } finally {
      isLoading = false;
      isPaginationLoading = false;
      update([uiUpdate]);
    }
  }
  Future<void> getAllComOffRequest({
    required int page,
    required int pageSize,
    bool reset = false,
  }) async {
    final originalSearchQuery = searchQuery;
    try {
      if (page == 1 || reset) {
        isLoading = true;
        allcompensatoryOffRequests.clear();
        totalRequests = 0;
      } else {
        isPaginationLoading = true;
      }
      update([uiUpdate]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      Map<String, dynamic> queryParams = {
        "page": page.toString(),
        "limit": pageSize.toString(),
        "status": getSelectedStatusForTab('comp-off'),
        "client_id": clientId,
      };
      if (searchQuery.isNotEmpty) {
        queryParams["k"] = searchQuery;
      }

      final response =
          await _regulationRepo.getAllComOffRequests(data: queryParams);

      if (searchQuery != originalSearchQuery && page == 1) {
        return;
      }

      if (response != null && response.compensatoryOffRequest != null) {
        _comOffResponseModelData = response;

        allcompensatoryOffRequests.addAll(response.compensatoryOffRequest!);
        totalRequests = response.totalCompensatoryOffRequest ??
            allcompensatoryOffRequests.length;
        hasMoreData = allcompensatoryOffRequests.length < totalRequests;
        currentPage = page;
        
        if (selectedType == 'comp-off') {
          _selectedComOffIds.clear();
          _comOffSelectionMode = false;
          _masterComOffChecked = false;
          update([uiUpdate]);
        }
      } else {
        totalRequests = 0;
        hasMoreData = false;
      }
      resetCardExpansion();
    } catch (e) {
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    } finally {
      isLoading = false;
      isPaginationLoading = false;
      update([uiUpdate]);
    }
  }
  Future<void> fetchRegularizationRequests(int page, int limit) async {
    if (isPaginationLoading || !hasMoreData) return;

    await getAllRegulizationRequest(page: page, pageSize: limit);
  }

  Future<void> fetchComOffRequests(int page, int limit) async {
    if (isPaginationLoading || !hasMoreData) return;

    await getAllComOffRequest(page: page, pageSize: limit);
  }

  void setSelectedType(String type) {
    clearSearch();
    
    _selectedRegularizationIds.clear();
    _masterRegularizationChecked = false;
    _regularizationSelectionMode = false;
    
    _selectedComOffIds.clear();
    _masterComOffChecked = false;
    _comOffSelectionMode = false;
    
    allHybridApprovalRequests.clear();
    
    selectedType = type;
    _selectedStatusByTab[type] = 'pending';
    currentPage = 1;
    hasMoreData = true;
    
    allregularizationrequests.clear();
    allcompensatoryOffRequests.clear();
    
    update([uiUpdate]);
    update();
    
    if (type == 'regularization') {
      getAllRegulizationRequest(page: 1, pageSize: pageSize, reset: true);
    } else if (type == 'comp-off') {
      getAllComOffRequest(page: 1, pageSize: pageSize, reset: true);
    } else if (type == 'leaves') {
      final LeaveRequestController leaveCtrl = Get.find<LeaveRequestController>();
      leaveCtrl.setSelectedStatus('pending');
      leaveCtrl.clearSelections(); 
      leaveCtrl.getAllLeaveRequest();
    } else if (type == 'outdoor') {
      getAllOutdoorDutyRequest(page: 1, pageSize: pageSize, reset: true);
    } else if (type == 'break-adjustment') {
      getAllBreakAdjustmentRequest(page: 1, pageSize: pageSize, reset: true);
    } else if (type == 'hybrid-work') {
      getAllHybridApprovalRequest(page: 1, pageSize: pageSize, reset: true);
    } else if (type == 'invalid-attendance') {
      getAllInvalidAttendanceRequest(page: 1, pageSize: pageSize, reset: true);
    }
    
    Future.microtask(() {
      update([uiUpdate]);
      update();
    });
  }

  void resetToDefaultTab() {
    selectedType = 'regularization';
    currentPage = 1;
    hasMoreData = true;
    allregularizationrequests.clear();
    totalRequests = 0;
    clearSelectionsForCurrentTab();
    update([uiUpdate]);
  }

  Future<void> updateRegulizationRequest(
    String? regulizationId,
    String status, {
    String? reason,
  }) async {
    if (regulizationId == null) {
      ToastServices.error("Error", "Regularization ID is missing");
      return;
    }

    try {
      showLoadingDialog();

      Map<String, dynamic> data = {"status": status};
      if (reason != null && reason.isNotEmpty) {
        data["reason"] = reason;
      }

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null || clientId.isEmpty) {
        hideLoadingDialog();
        ToastServices.error("Error", "Client ID is missing");
        return;
      }

      final response = await _regulationRepo.updateRegulizationRequest(
        data: data,
        clientId: clientId,
        ids: [regulizationId.toString()],
      );

      _selectedRegularizationIds.clear();
      _regularizationSelectionMode = false;
      _masterRegularizationChecked = false;
      
      _selectionRebuildKey++;
      
      update([uiUpdate, selectionUpdate]);
      update();
      
      await getAllRegulizationRequest(
        page: 1,
        pageSize: pageSize,
        reset: true,
      );
      
      _selectedRegularizationIds.clear();
      _regularizationSelectionMode = false;
      _masterRegularizationChecked = false;
      
      update([uiUpdate, selectionUpdate]);
      update();
      
      Future.microtask(() {
        update([uiUpdate, selectionUpdate]);
        update([selectionUpdate]);
        update();
      });
      
      Future.delayed(const Duration(milliseconds: 10), () {
        update([uiUpdate, selectionUpdate]);
        update([selectionUpdate]);
      });
      
      Future.delayed(const Duration(milliseconds: 100), () {
        update([selectionUpdate]);
      });
      
      Future.delayed(const Duration(milliseconds: 200), () {
        update([selectionUpdate]);
      });
      
      ToastServices.success(
        "Success",
        "Regularization request $status successfully",
      );
    } on DioException catch (dioError) {
      final data = dioError.response?.data;
      String errorMessage = 'Failed to $status regularization request';
      if (data != null) {
        if (data['message'] != null) {
          errorMessage = data['message'].toString();
        } else if (data['error'] != null) {
          errorMessage = data['error'].toString();
        } else if (data['detail'] != null) {
          errorMessage = data['detail'].toString();
        }
      } else if (dioError.message != null && dioError.message!.isNotEmpty) {
        errorMessage = dioError.message!;
      }
      ToastServices.error('Error', errorMessage);
    } catch (e) {
      ToastServices.error(
        "Error",
        "Something went wrong. Please try again later!",
      );
    } finally{
      hideLoadingDialog();
    }
  }

  bool get hasSelfApproval {
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    return bottomNavController.hasPermissionAction('MP', 'self_leave_approver');
  }

  String? get managerName {
    final String? searched =
        GetStorage().read(LocalStorageKeyStrings.searchManagerName);
    if (searched != null && searched.trim().isNotEmpty) return searched;
    
    if (hasSelfApproval) {
      return GetStorage().read(LocalStorageKeyStrings.userName);
    }
    return null;
  }

  Future<String> fetchApproverName(String regularizationId) async {
    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null || clientId.isEmpty) {
        return managerName ?? 'Manager not Assigned';
      }

      final response = await _regulationRepo.getRegularizationDetails(
        clientId: clientId,
        regularizationId: regularizationId,
      );

      if (response != null) {
        final approved = response['approved'] ?? 
                        response['Approved'] ?? 
                        response['approver'] ?? 
                        response['Approver'];
        
        if (approved != null) {
          if (approved is Map) {
            final firstName = (approved['first_name'] ?? approved['firstName'] ?? '').toString();
            final lastName = (approved['last_name'] ?? approved['lastName'] ?? '').toString();
            
            String capitalize(String str) {
              if (str.isEmpty) return str;
              return str[0].toUpperCase() + (str.length > 1 ? str.substring(1).toLowerCase() : '');
            }
            
            final formattedFirstName = capitalize(firstName);
            final formattedLastName = capitalize(lastName);
            final approverName = '$formattedFirstName $formattedLastName'.trim();
            
            if (approverName.isNotEmpty && approverName != ' ') {
              return approverName;
            }
          }
          else if (approved is String && approved.isNotEmpty) {
            return approved;
          }
        }
        
        final nameField = response['name'] ?? response['approver_name'] ?? response['approverName'];
        if (nameField != null && nameField is String && nameField.isNotEmpty) {
          return nameField;
        }
      }
      
      final String? storedManagerName = managerName;
      if (storedManagerName != null && storedManagerName.isNotEmpty) {
        return storedManagerName;
      }
      
      return 'Manager not Assigned';
    } catch (e) {
      final String? storedManagerName = managerName;
      if (storedManagerName != null && storedManagerName.isNotEmpty) {
        return storedManagerName;
      }
      return 'Manager not Assigned';
    }
  }
 Future<void> updateComOffRequest(
    String? comoffId,
    String status, {
    String? reason,
  }) async {
    if (comoffId == null) {
      ToastServices.error("Error", "Comoff ID is missing");
      return;
    }

    try {
      showLoadingDialog();

      Map<String, dynamic> data = {"status": status};
      if (reason != null && reason.isNotEmpty) {
        data["reason"] = reason;
      }

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null || clientId.isEmpty) {
        hideLoadingDialog();
        ToastServices.error("Error", "Client ID is missing");
        return;
      }

      final response = await _regulationRepo.updateComOffRequest(
        data: data,
        clientId: clientId,
        ids: [comoffId.toString()],
      );

      _selectedComOffIds.clear();
      _comOffSelectionMode = false;
      _masterComOffChecked = false;
      
      _selectionRebuildKey++;
      
      update([uiUpdate, selectionUpdate]);
      update();
      
      await getAllComOffRequest(
        page: 1,
        pageSize: pageSize,
        reset: true,
      );
      
      _selectedComOffIds.clear();
      _comOffSelectionMode = false;
      _masterComOffChecked = false;
      
      update([uiUpdate, selectionUpdate]);
      update();
      
      Future.microtask(() {
        update([uiUpdate, selectionUpdate]);
        update([selectionUpdate]);
        update();
      });
      
      Future.delayed(const Duration(milliseconds: 10), () {
        update([uiUpdate, selectionUpdate]);
        update([selectionUpdate]);
      });
      
      Future.delayed(const Duration(milliseconds: 100), () {
        update([selectionUpdate]);
      });
      
      Future.delayed(const Duration(milliseconds: 200), () {
        update([selectionUpdate]);
      });
      
      ToastServices.success(
        "Success",
        "Comoff request $status successfully",
      );
    } on DioException catch (dioError) {
      final data = dioError.response?.data;
      String errorMessage = 'Failed to $status regularization request';
      if (data != null) {
        if (data['message'] != null) {
          errorMessage = data['message'].toString();
        } else if (data['error'] != null) {
          errorMessage = data['error'].toString();
        } else if (data['detail'] != null) {
          errorMessage = data['detail'].toString();
        }
      } else if (dioError.message != null && dioError.message!.isNotEmpty) {
        errorMessage = dioError.message!;
      }
      ToastServices.error('Error', errorMessage);
    } catch (e) {
      ToastServices.error(
        "Error",
        "Something went wrong. Please try again later!",
      );
    } finally {
      hideLoadingDialog();
    }
  }

  Future<void> bulkApproveSelected() async {
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    if (clientId == null || clientId.isEmpty) {
      ToastServices.error("Error", "Client ID is missing");
      return;
    }
    try {
      showLoadingDialog();
      if (selectedType == 'regularization') {
        final ids = _selectedRegularizationIds.toList();
        if (ids.isEmpty) return;
        await _regulationRepo.updateRegulizationRequest(
          data: {"status": "approved"},
          clientId: clientId,
          ids: ids,
        );
        await getAllRegulizationRequest(page: 1, pageSize: pageSize, reset: true);
      } else if (selectedType == 'comp-off') {
        final ids = _selectedComOffIds.toList();
        if (ids.isEmpty) return;
        await _regulationRepo.updateComOffRequest(
          data: {"status": "approved"},
          clientId: clientId,
          ids: ids,
        );
        await getAllComOffRequest(page: 1, pageSize: pageSize, reset: true);
      }
      clearSelectionsForCurrentTab();
      ToastServices.success("Success", "Requests approved successfully");
    } on DioException catch (e) {
      ToastServices.error('Error', e.message ?? 'Approval failed');
    } catch (_) {
      ToastServices.error('Error', 'Something went wrong. Please try again later!');
    } finally {
      hideLoadingDialog();
    }
  }

  Future<void> getAllBreakAdjustmentRequest({
    required int page,
    required int pageSize,
    bool reset = false,
  }) async {
    final originalSearchQuery = searchQuery;
    try {
      if (page == 1 || reset) {
        isLoading = true;
        allBreakAdjustmentRequests.clear();
        totalRequests = 0;
      } else {
        isPaginationLoading = true;
      }
      update([uiUpdate]);

      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      final status = getSelectedStatusForTab('break-adjustment');
      Map<String, dynamic> queryParams = {
        "page": page.toString(),
        "limit": pageSize.toString(),
        "client_id": clientId,
      };

      if (status != 'all') {
        queryParams["status"] = status;
      }

      if (searchQuery.isNotEmpty) {
        queryParams["k"] = searchQuery;
      }
      if (breakAdjustmentStartDate != null) {
        queryParams["startDate"] = DateFormat('yyyy-MM-dd').format(breakAdjustmentStartDate!);
      }
      if (breakAdjustmentEndDate != null) {
        queryParams["endDate"] = DateFormat('yyyy-MM-dd').format(breakAdjustmentEndDate!);
      }

      final response = await _regulationRepo.getAllBreakAdjustmentRequests(data: queryParams);

      if (searchQuery != originalSearchQuery && page == 1) {
        return;
      }

      if (response != null) {
        allBreakAdjustmentRequests.addAll(response.data);
        totalRequests = response.pagination.total;
        hasMoreData = allBreakAdjustmentRequests.length < totalRequests;
        currentPage = page;
      } else {
        totalRequests = 0;
        hasMoreData = false;
      }
      resetCardExpansion();
    } catch (e) {
      ToastServices.error("Error", "Something went wrong. Please try again later!");
    } finally {
      isLoading = false;
      isPaginationLoading = false;
      update([uiUpdate]);
    }
  }

  Future<void> fetchBreakAdjustmentRequests(int page, int limit) async {
    if (isPaginationLoading || !hasMoreData) return;
    await getAllBreakAdjustmentRequest(page: page, pageSize: limit);
  }

  Future<void> updateBreakAdjustmentRequest(
    String? adjustmentId,
    String status, {
    String? reason,
  }) async {
    if (adjustmentId == null) {
      ToastServices.error("Error", "Adjustment ID is missing");
      return;
    }

    try {
      showLoadingDialog();

      Map<String, dynamic> data = {"status": status};
      if (status == "rejected" && reason != null) {
        data["rejection_reason"] = reason;
      }

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null || clientId.isEmpty) {
        hideLoadingDialog();
        ToastServices.error("Error", "Client ID is missing");
        return;
      }

      final response = await _regulationRepo.updateBreakAdjustmentRequest(
        data: data,
        clientId: clientId,
        adjustmentId: adjustmentId,
      );

      await getAllBreakAdjustmentRequest(page: 1, pageSize: pageSize, reset: true);
      
      String msg = "Break adjustment $status successfully";
      bool isSuccess = true;
      if (response is Map) {
        if (response['message'] != null || response['msg'] != null) {
          msg = (response['message'] ?? response['msg']).toString();
        }
        if (response['success'] == false) {
          isSuccess = false;
        }
      }

      if (isSuccess) {
        ToastServices.success("Success", msg);
      } else {
        ToastServices.error("Error", msg);
      }
    } on DioException catch (dioError) {
      final data = dioError.response?.data;
      String errorMessage = 'Failed to $status break adjustment request';
      if (data != null) {
        if (data['message'] != null) {
          errorMessage = data['message'].toString();
        } else if (data['error'] != null) {
          errorMessage = data['error'].toString();
        } else if (data['detail'] != null) {
          errorMessage = data['detail'].toString();
        }
      } else if (dioError.message != null && dioError.message!.isNotEmpty) {
        errorMessage = dioError.message!;
      }
      ToastServices.error('Error', errorMessage);
    } catch (e) {
      ToastServices.error("Error", "Something went wrong. Please try again later!");
    } finally {
      hideLoadingDialog();
    }
  }

  Future<void> viewProofAttachment(List<String> proofs, BuildContext context) async {
    try {
      if (proofs.isEmpty) {
        ToastServices.error("Error", "No attachments available");
        return;
      }

      String extractFilename(String url) {
        try {
          final uri = Uri.parse(url);
          final pathSegments = uri.pathSegments;
          if (pathSegments.isNotEmpty) {
            return Uri.decodeComponent(pathSegments.last);
          }
          return 'Attachment';
        } catch (e) {
          return 'Attachment';
        }
      }

      Future<void> openAttachment(String urlOrKey) async {
        try {
          String finalUrl;
          if (urlOrKey.startsWith('http://') || urlOrKey.startsWith('https://')) {
            finalUrl = urlOrKey;
          } else {
            final leaveRepo = LeaveRepo();
            final presignedUrl = await leaveRepo.getPresignedUrl(leaveDocumentUrl: urlOrKey);
            
            if (presignedUrl == null || presignedUrl.isEmpty) {
              ToastServices.error("Error", "Unable to load attachment");
              return;
            }
            finalUrl = presignedUrl;
          }
          
          await launchWebUrl(finalUrl);
        } catch (e) {
          LoggerService.error("Error opening attachment: $e");
          ToastServices.error("Error", "Failed to open attachment");
        }
      }
      if (proofs.length == 1) {
        await openAttachment(proofs.first);
        return;
      }

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.backgroundColor,
        builder: (_) {
          return SafeArea(
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              decoration: const BoxDecoration(
                color: AppColors.backgroundColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  12.height,
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                 16.height,
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Text(
                          'Attachments',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                        8.width,
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.parentBgColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${proofs.length}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      itemCount: proofs.length,
                      separatorBuilder: (_, __) => const SizedBox.shrink(),
                      itemBuilder: (ctx, index) {
                        final url = proofs[index];
                        final fileName = extractFilename(url);

                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.textGreyColor.withValues(alpha:0.3),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            color: AppColors.backgroundColor,
                          ),
                          child: ListTile(
                            dense: false,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.textGreyColor.withValues(alpha:0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.attachment,
                                size: 24,
                                color: AppColors.white,
                              ),
                            ),
                            title: Text(
                              fileName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.parentBgColor,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              'Attachment: ${index + 1}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textGreyColor,
                              ),
                            ),
                            onTap: () async {
                              Navigator.of(context).pop();
                              await openAttachment(url);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                 16.height,
                ],
              ),
            ),
          );
        },
      );
    } catch (e) {
      LoggerService.log("Failed to open proof: $e");
      ToastServices.error("Error", "Failed to open attachment");
    }
  }

  Future<void> getAllHybridApprovalRequest({
    required int page,
    required int pageSize,
    bool reset = false,
  }) async {
    final originalSearchQuery = searchQuery;
    try {
      if (page == 1 || reset) {
        isLoading = true;
        allHybridApprovalRequests.clear();
        totalRequests = 0;
        currentPage = 1;
      } else {
        isPaginationLoading = true;
      }
      update([uiUpdate]);

      final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null || clientId.isEmpty) return;

      final String status = getSelectedStatusForTab('hybrid-work');
      final Map<String, dynamic> queryParams = {
        "page": page.toString(),
        "limit": pageSize.toString(),
      };

    if (status.toLowerCase() != 'all') {
      queryParams["status"] = status.toLowerCase(); 
    }

      if (searchQuery.isNotEmpty) {
        queryParams["k"] = searchQuery;
      }

      final response = await _regulationRepo.getHybridApprovalRequestsData(data: queryParams, clientId: clientId);

      if (searchQuery != originalSearchQuery && page == 1) {
        return;
      }

      if (response != null) {
        allHybridApprovalRequests.addAll(response.data);
        totalRequests = response.pagination.total;
        hasMoreData = allHybridApprovalRequests.length < totalRequests;
        currentPage = page;
      } else {
        totalRequests = 0;
        hasMoreData = false;
      }
      resetCardExpansion();
    } catch (e) {
      ToastServices.error("Error", "Something went wrong. Please try again later!");
    } finally {
      isLoading = false;
      isPaginationLoading = false;
      update([uiUpdate]);
    }
  }

  Future<void> fetchHybridApprovalRequests(int page, int limit) async {
    if (isPaginationLoading || !hasMoreData) return;
    await getAllHybridApprovalRequest(page: page, pageSize: limit);
  }

  Future<void> getAllOutdoorDutyRequest({
    required int page,
    required int pageSize,
    bool reset = false,
  }) async {
    final originalSearchQuery = searchQuery;
    try {
      if (page == 1 || reset) {
        isLoading = true;
        allOutdoorDutyRequests.clear();
        totalRequests = 0;
      } else {
        isPaginationLoading = true;
      }
      update([uiUpdate]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      Map<String, dynamic> queryParams = {
        "page": page.toString(),
        "limit": pageSize.toString(),
      };
      
      final String status = getSelectedStatusForTab('outdoor');
      if (status.toLowerCase() != 'all') {
        queryParams["status"] = status.toLowerCase(); 
      }

      if (searchQuery.isNotEmpty) {
        queryParams["k"] = searchQuery;
      }

      final response = await _regulationRepo.getOutdoorDutyRequestsData(data: queryParams, clientId: clientId ?? '');

      if (searchQuery != originalSearchQuery && page == 1) {
        return;
      }

      if (response != null && response.data.isNotEmpty) {
        allOutdoorDutyRequests.addAll(response.data);
        totalRequests = response.pagination.total;
        hasMoreData = allOutdoorDutyRequests.length < totalRequests;
        currentPage = page;
      } else {
        totalRequests = 0;
        hasMoreData = false;
      }
      resetCardExpansion();
    } catch (e) {
      ToastServices.error("Error", "Something went wrong. Please try again later!");
    } finally {
      isLoading = false;
      isPaginationLoading = false;
      update([uiUpdate]);
    }
  }

  Future<void> fetchOutdoorDutyRequests(int page, int limit) async {
    if (isPaginationLoading || !hasMoreData) return;
    await getAllOutdoorDutyRequest(page: page, pageSize: limit);
  }

  Future<void> updateHybridApprovalStatus(String id, String status, {String? reason}) async {
    try {
      showLoadingDialog();
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null || clientId.isEmpty) {
        hideLoadingDialog();
        ToastServices.error("Error", "Client ID is missing");
        return;
      }

      final Map<String, dynamic> data = {"status": status};
      if (reason != null && reason.isNotEmpty) {
        data["reason"] = reason;
      }

      await _regulationRepo.updateHybridApprovalStatus(
        clientId: clientId.toString(),
        id: id,
        data: data,
      );

      hideLoadingDialog();
      ToastServices.success("Success", "Hybrid request $status successfully");
      await getAllHybridApprovalRequest(page: 1, pageSize: pageSize, reset: true);
    } catch (e) {
      hideLoadingDialog();
      ToastServices.error("Error", "Failed to update hybrid request status");
    }
  }

  Future<void> getAllInvalidAttendanceRequest({
    required int page,
    required int pageSize,
    bool reset = false,
  }) async {
    final originalSearchQuery = searchQuery;
    try {
      if (page == 1 || reset) {
        isLoading = true;
        allInvalidAttendanceRequests.clear();
        totalRequests = 0;
        currentPage = 1;
      } else {
        isPaginationLoading = true;
      }
      update([uiUpdate]);

      final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null || clientId.isEmpty) return;

      final String status = getSelectedStatusForTab('invalid-attendance');
      final Map<String, dynamic> queryParams = {
        "page": page.toString(),
        "limit": pageSize.toString(),
      };

     if (status.toLowerCase() != 'all') {
      queryParams["status"] = status.toLowerCase();
    }
      if (searchQuery.isNotEmpty) {
        queryParams["k"] = searchQuery;
      }

      final response = await _regulationRepo.getInvalidAttendanceRequestsData(data: queryParams, clientId: clientId);

      if (searchQuery != originalSearchQuery && page == 1) {
        return;
      }

      if (response != null) {
        allInvalidAttendanceRequests.addAll(response.data);
        totalRequests = response.pagination.total;
        hasMoreData = allInvalidAttendanceRequests.length < totalRequests;
        currentPage = page;
      } else {
        totalRequests = 0;
        hasMoreData = false;
      }
      resetCardExpansion();
    } catch (e) {
      ToastServices.error("Error", "Something went wrong. Please try again later!");
    } finally {
      isLoading = false;
      isPaginationLoading = false;
      update([uiUpdate]);
    }
  }

  Future<void> fetchInvalidAttendanceRequests(int page, int limit) async {
    if (isPaginationLoading || !hasMoreData) return;
    await getAllInvalidAttendanceRequest(page: page, pageSize: limit);
  }
}

