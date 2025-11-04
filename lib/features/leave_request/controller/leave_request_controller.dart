import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/mic/office_book_webluncher.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../../leave/repo/leave_repo.dart';
import '../model/leave_approve_reject_model.dart';
import '../repo/leave_request_repo.dart';

class LeaveRequestController extends GetxController {
  // widget rebuild key
  final String leaveRequestShimmerKey = 'leaveRequestShimmerKey';
  static const String leaveRequestWidgetKey = 'leaveRequestWidgetKey';

  bool isLoading = true;
  bool isPaginationLoading = false;

  // Pagination properties
  List<LeaveRequest> _allLeaveRequests = [];
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalLeaveRequests = 0;
  final int _pageSize = 20; // Updated to match your URL

  @override
  void onInit() {
    super.onInit();
      expandedCardIndex = null;
      expandedSection = null;
    Timer(const Duration(seconds: 1), () {
      _safeUpdate(() {
        isLoading = false;
      }, [leaveRequestShimmerKey]);
    });
  }
  @override
   void dispose() {
  resetCardExpansion();
    super.dispose();
  }
   void resetCardExpansion() {
  expandedCardIndex = null; 
  expandedSection = null;
  update([leaveRequestWidgetKey]);
}
   int? expandedCardIndex;
   String? expandedSection;

  void toggleCardSection(int index, String section) {
    if (expandedCardIndex == index && expandedSection == section) {
      expandedCardIndex = null;
      expandedSection = null;
    } else {
      expandedCardIndex = index;
      expandedSection = section;
    }
    update([leaveRequestWidgetKey]);
  }

  bool isSectionExpanded(int index, String section) {
    return expandedCardIndex == index && expandedSection == section;
  }


  final ILeaveRequestRepo leaveRequestRepo = LeaveRequestRepo();
  LeaveApproveRejectModel? _leaveRequestResponse;

  LeaveApproveRejectModel? get leaveRequestResponse => _leaveRequestResponse;
  
  // Getters for pagination (matching your model property names)
  List<LeaveRequest> get allLeaveRequests => _allLeaveRequests;
  int get totalLeaveRequests => _totalLeaveRequests;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get pageSize => _pageSize;

  /// Safe update method to prevent layout conflicts
  void _safeUpdate(VoidCallback updateFunction, [List<String>? ids]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
        updateFunction();
        if (ids != null) {
          update(ids);
        } else {
          update();
        }
      
    });
  }

  String _selectedStatus = 'pending';
  String get selectedStatus => _selectedStatus;
  void setSelectedStatus(String status) {
    _selectedStatus = status;
    clearSelections();
    update([leaveRequestWidgetKey]);
  }

  void resetToPendingDefault() {
    _selectedStatus = 'pending';
    _allLeaveRequests.clear();
    _currentPage = 1;
    _totalPages = 1;
    _totalLeaveRequests = 0;
    _selectedLeaveIds.clear();
    _masterChecked = false;
    update([leaveRequestWidgetKey]);
  }

  /// Initial load of leave requests (first page)
  Future<void> getAllLeaveRequest() async {
    try {
      _safeUpdate(() {
        isLoading = true;
        _currentPage = 1;
        _allLeaveRequests.clear();
      }, [leaveRequestWidgetKey]);
      
      await _fetchLeaveRequests(page: 1, pageSize: _pageSize);
      
      _safeUpdate(() {
        isLoading = false;
      }, [leaveRequestWidgetKey]);
      
    } catch (e) {
      _safeUpdate(() {
        isLoading = false;
      }, [leaveRequestWidgetKey]);
      
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    }
  }

  /// Fetch leave requests for pagination
  Future<void> fetchLeaveRequestsForPagination(int page, int pageSize) async {
    
    if (isPaginationLoading || page > _totalPages) {
      return;
    }
    
    try {
      isPaginationLoading = true;
      await _fetchLeaveRequests(page: page, pageSize: pageSize);
      isPaginationLoading = false;
    } catch (e) {
      isPaginationLoading = false;
      ToastServices.error(
          "Error", "Failed to load more leave requests");
    }
  }

  /// Private method to fetch leave requests
  Future<void> _fetchLeaveRequests({required int page, required int pageSize}) async {
    
    String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
    
    if (clientId == null || clientId.isEmpty) {
      ToastServices.error("Error", "Client ID not found. Please login again.");
      return;
    }
    
    // Fix: Ensure all values are strings and not null
    Map<String, String> data = {
      "client_id": clientId.toString(),
      "page": page.toString(),
      "limit": pageSize.toString(),
    };
    if (_selectedStatus.isNotEmpty && _selectedStatus.toLowerCase() != 'all') {
      data["status"] = _selectedStatus;
    }
    
    try {     
       final response = await leaveRequestRepo.getLeaveRequestData(data: data);
       
      if (response != null) {
        _safeUpdate(() {
          _leaveRequestResponse = response;
          // Using your model property names
          _totalLeaveRequests = response.totalRecords ?? 0;
          _totalPages = response.totalPages ?? 1;
          _currentPage = response.currentPage ?? page;
          
          if (response.leaveRequests != null) {
            if (page == 1) {
              _allLeaveRequests = List<LeaveRequest>.from(response.leaveRequests!);
            } else {
              _allLeaveRequests.addAll(response.leaveRequests!);
            }
          }
          
          // Update the response model with all accumulated data for backward compatibility
          _leaveRequestResponse = LeaveApproveRejectModel(
            success: response.success,
            message: response.message,
            leaveRequests: _allLeaveRequests,
            totalRecords: _totalLeaveRequests,
            totalPages: _totalPages,
            currentPage: _currentPage,
          );
        }, [leaveRequestWidgetKey]);
        
      } else {
        ToastServices.error("Error", "No data received from server");
      }
    } catch (e) {
      LoggerService.log("Error in _fetchLeaveRequests: $e");
      rethrow;
    }
  }

  /// Refresh leave requests (pull to refresh)
  Future<void> refreshLeaveRequests() async {
    await getAllLeaveRequest();
  }

  /// Add approve leave functionality
  Future<void> approveLeave(String? leaveId, String status, {String? reason}) async {
    
    if (leaveId == null) {
      ToastServices.error("Error", "Leave ID is missing");
      return;
    }
    
    try {
      showLoadingDialog();
      
      Map<String, dynamic> data = {"status": status};
      if (reason != null && reason.isNotEmpty) {
        data["reason"] = reason;
      }
      
      final response = await leaveRequestRepo.updateLeaveStatus(
          data: data, leaveId: leaveId.toString());
      
      if (response == true) {
        _safeUpdate(() {
          refreshLeaveRequests();
        }, [leaveRequestWidgetKey]);
        
        ToastServices.success("Success", "Leave request $status successfully");
      } else {
        ToastServices.error("Error", "Failed to $status leave");
      }
    } catch (e) {
      print("Error in approveLeave: $e");
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    } finally {
      hideLoadingDialog();
    }
  }


  final Set<String> _selectedLeaveIds = {};
  bool _masterChecked = false;
  bool _selectionMode = false; 

  bool get hasAnySelection => _selectedLeaveIds.isNotEmpty;
  bool get masterChecked => _masterChecked;
  bool get shouldShowCheckboxes => _selectionMode;

  void clearSelections() {
    _selectedLeaveIds.clear();
    _masterChecked = false;
    _selectionMode = false;
    update([leaveRequestWidgetKey]);
  }

  void toggleMasterCheckbox(bool value) {
    _masterChecked = value;
    _selectedLeaveIds.clear();
    if (value) {
      _selectionMode = true; 
      for (final r in _allLeaveRequests) {
        if ((r.status ?? '').toLowerCase() == 'pending' && r.id != null) {
          _selectedLeaveIds.add(r.id!);
        }
      }
    } else {
      _selectionMode = false;
    }
    _updateMasterCheckboxState();
    update([leaveRequestWidgetKey]);
  }

  void _updateMasterCheckboxState() {
    final eligibleIds = <String>[];
    for (final r in _allLeaveRequests) {
      if ((r.status ?? '').toLowerCase() == 'pending' && r.id != null) {
        eligibleIds.add(r.id!);
      }
    }
    _masterChecked = eligibleIds.isNotEmpty && 
        eligibleIds.every((id) => _selectedLeaveIds.contains(id));
  }

  bool isCardSelected(String id) => _selectedLeaveIds.contains(id);

  void toggleCardSelection(String id, bool selected) {
    _selectionMode = true; // Enable selection mode
    if (selected) {
      _selectedLeaveIds.add(id);
    } else {
      _selectedLeaveIds.remove(id);
    }
 
    _updateMasterCheckboxState();
    if (_selectedLeaveIds.isEmpty) {
      _selectionMode = false;
      _masterChecked = false;
    }
    update([leaveRequestWidgetKey]);
  }

  Future<void> bulkApproveSelected() async {
    final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
    if (clientId == null || clientId.isEmpty) {
      ToastServices.error("Error", "Client ID not found. Please login again.");
      return;
    }
    try {
      showLoadingDialog();
      final ids = _selectedLeaveIds.toList();
      if (ids.isEmpty) return;
      final ok = await leaveRequestRepo.bulkApproveLeaves(clientId: clientId, ids: ids, status: 'approved');
      if (ok) {
        clearSelections();
        await refreshLeaveRequests();
        ToastServices.success("Success", "Requests approved successfully");
      } else {
        ToastServices.error("Error", "Failed to approve selected requests");
      }
    } catch (e) {
      ToastServices.error("Error", "Something went wrong. Please try again later!");
    } finally {
      hideLoadingDialog();
    }
  }

  bool shouldShowManagerCancelButton(LeaveRequest leave) {
    if (leave.status == null || leave.leaveFrom == null) return false;

    final status = leave.status!.toLowerCase();

    if (status == 'cancelled' || status == 'canceled') return false;

    // Managers can cancel approved leaves regardless of date (past, current, or future)
    return status == 'approved';
  }

  bool shouldShowCancelIcon(LeaveRequest leave) {
    if (leave.status == null) return false;
    final status = leave.status!.toLowerCase();
    // Show cancel icon for pending_for_cancel OR pending with cancelReason
    if (status == 'cancelled' || status == 'canceled') return false;
    return status == 'pending_for_cancel' ||
           (status == 'pending' &&
            leave.cancelReason != null &&
            leave.cancelReason!.isNotEmpty);
  }

  bool shouldShowAnyActionButtons(LeaveRequest leave) {
    if (leave.status == null) return false;
    final status = leave.status!.toLowerCase();

    if (status == 'cancelled') return false;

    return true;
  }

  /// View leave attachment
  Future<void> viewLeaveAttachment(String attachmentKey) async {
    LoggerService.log("Opening leave attachment: $attachmentKey");
    try {
      final leaveRepo = LeaveRepo();
      final presignedUrl = await leaveRepo.getPresignedUrl(
        leaveDocumentUrl: attachmentKey,
      );

      if (presignedUrl != null &&
          presignedUrl is String &&
          presignedUrl.isNotEmpty) {
        LoggerService.log("Presigned URL to launch: $presignedUrl");
        await launchWebUrl(presignedUrl);
      } else {
        ToastServices.error("Error", "Unable to load attachment");
        LoggerService.log("Invalid or empty presigned URL");
      }
    } catch (e, stackTrace) {
      LoggerService.log("Failed to open attachment: $e");
      LoggerService.log(stackTrace.toString());
      ToastServices.error("Error", "Failed to open attachment");
    }
  }

  @override
  void onClose() {
    _allLeaveRequests.clear();
    super.onClose();
  }
}