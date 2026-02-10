import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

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
  bool _isFetching = false;

  // Pagination properties
  List<LeaveRequest> _allLeaveRequests = [];
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalLeaveRequests = 0;
  final int _pageSize = 20; // Updated to match your URL

  //List<LeaveAttachmentMapping> allAttachments = [];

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
  Future<void> getAllLeaveRequest({String? searchQuery}) async {
    if (_isFetching) return;
    _isFetching = true;
    try {
      _safeUpdate(() {
        isLoading = true;
        _currentPage = 1;
        _allLeaveRequests.clear();
      }, [leaveRequestWidgetKey]);

      await _fetchLeaveRequests(page: 1, pageSize: _pageSize, searchQuery: searchQuery);

      _safeUpdate(() {
        isLoading = false;
      }, [leaveRequestWidgetKey]);
      
    } catch (e) {
      _safeUpdate(() {
        isLoading = false;
      }, [leaveRequestWidgetKey]);

      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    } finally {
      _isFetching = false;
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
  Future<void> _fetchLeaveRequests({required int page, required int pageSize, String? searchQuery}) async {
    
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
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      data["k"] = searchQuery;
    }

    try {
      final response = await leaveRequestRepo.getLeaveRequestData(data: data);

      if (response != null) {
        _safeUpdate(() {
          _leaveRequestResponse = response;
          // Using your model property names
          _totalLeaveRequests = response.pagination?.total ?? 0;
          _totalPages = response.pagination?.totalPages ?? 1;
          _currentPage = response.pagination?.page ?? page;

          if (response.data != null) {
            if (page == 1) {
              _allLeaveRequests = List<LeaveRequest>.from(response.data!);
            } else {
              _allLeaveRequests.addAll(response.data!);
            }
          }

          // Update the response model with all accumulated data for backward compatibility
          _leaveRequestResponse = LeaveApproveRejectModel(
            success: response.success,
            message: response.message,
            data: _allLeaveRequests,
            pagination: response.pagination,
          );
          
          if (_selectedLeaveIds.isNotEmpty) {
            final existingIds = _allLeaveRequests
                .map((r) => r.id)
                .where((id) => id != null)
                .cast<String>()
                .toSet();
            _selectedLeaveIds.retainWhere((id) => existingIds.contains(id));
            
            if (_selectedLeaveIds.isEmpty) {
              _selectionMode = false;
              _masterChecked = false;
            } else {
              _updateMasterCheckboxState();
            }
          } else {
            _selectionMode = false;
            _masterChecked = false;
          }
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
    update();
  }

  void toggleMasterCheckbox(bool value) {
    if (value) {
      _selectionMode = true;
      _selectedLeaveIds.clear();
      for (final r in _allLeaveRequests) {
        final statusLower = (r.status ?? '').toLowerCase();
        final hasCancelReason = (r.cancelReason != null && r.cancelReason!.isNotEmpty);
        if (statusLower == 'pending' && !hasCancelReason && r.id != null) {
          _selectedLeaveIds.add(r.id!);
        }
      }
      _masterChecked = _selectedLeaveIds.isNotEmpty;
    } else {
      _selectedLeaveIds.clear();
      _selectionMode = false;
      _masterChecked = false;
    }
    update([leaveRequestWidgetKey]);
    update();
  }

  void _updateMasterCheckboxState() {
    final eligibleIds = <String>[];
    for (final r in _allLeaveRequests) {
      final statusLower = (r.status ?? '').toLowerCase();
      final hasCancelReason = (r.cancelReason != null && r.cancelReason!.isNotEmpty);
      if (statusLower == 'pending' && !hasCancelReason && r.id != null) {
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
    // Force UI update with both specific ID and global update
    update([leaveRequestWidgetKey]);
    update();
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
Future<void> viewLeaveAttachment(dynamic attachmentData, BuildContext context) async {
  try {
    List<String> attachmentUrls = [];

    if (attachmentData is List<LeaveAttachmentMapping>) {      
      for (var mapping in attachmentData) {
        final url = mapping.leaveAttachment;
        if (url != null && url.isNotEmpty) {
          attachmentUrls.add(url);
        }
      }
    } 
    else if (attachmentData is List) {
      LoggerService.log("📎 Processing generic List with ${attachmentData.length} items");
      
      for (var item in attachmentData) {
        String? url;
        
        if (item is LeaveAttachmentMapping) {
          url = item.leaveAttachment;
        } else if (item is Map<String, dynamic>) {
          url = item['leave_attachment'] ?? 
                item['key'] ?? 
                item['attachment_key'] ?? 
                item['file_key'];
        } else if (item is String) {
          url = item;
        }
        
        if (url != null && url.isNotEmpty) {
          attachmentUrls.add(url);
        }
      }
    }
    else if (attachmentData is String && attachmentData.isNotEmpty) {
      LoggerService.log(" Processing single String");
      attachmentUrls.add(attachmentData);
    }
    else if (attachmentData is LeaveAttachmentMapping) {
      final url = attachmentData.leaveAttachment;
      if (url != null && url.isNotEmpty) {
        attachmentUrls.add(url);
      }
    }


    if (attachmentUrls.isEmpty) {
      LoggerService.error(" No attachment URLs found");
      ToastServices.error("Error", "No attachments available");
      return;
    }

    String extractFilename(String url) {
      try {
        final uri = Uri.parse(url);
        
        final contentDisposition = uri.queryParameters['response-content-disposition'];
        final pathSegments = uri.pathSegments;
        if (pathSegments.isNotEmpty) {
          final lastSegment = pathSegments.last;
          return Uri.decodeComponent(lastSegment);
        }
        
        return 'Attachment';
      } catch (e) {
        LoggerService.error("Error extracting filename: $e");
        return 'Attachment';
      }
    }

    Future<void> openAttachment(String urlOrKey) async {
      try {
        LoggerService.log(" Opening attachment: ${urlOrKey.substring(0, urlOrKey.length > 100 ? 100 : urlOrKey.length)}...");
        
        String finalUrl;
        
        if (urlOrKey.startsWith('http://') || urlOrKey.startsWith('https://')) {
          LoggerService.log(" Using URL directly (presigned URL from API)");
          finalUrl = urlOrKey;
        } else {
          LoggerService.log("Getting presigned URL for key: $urlOrKey");
          final leaveRepo = LeaveRepo();
          final presignedUrl = await leaveRepo.getPresignedUrl(
            leaveDocumentUrl: urlOrKey,
          );
          
          if (presignedUrl == null || presignedUrl.isEmpty) {
            LoggerService.error(" Failed to get presigned URL");
            ToastServices.error("Error", "Unable to load attachment");
            return;
          }
          
          LoggerService.log("Presigned URL received");
          finalUrl = presignedUrl;
        }
        
        LoggerService.log(" Opening URL: ${finalUrl.substring(0, finalUrl.length > 100 ? 100 : finalUrl.length)}...");
        await launchWebUrl(finalUrl);
        
      } catch (e, stackTrace) {
        LoggerService.error(" Error opening attachment: $e");
        LoggerService.error("Stack trace: $stackTrace");
        ToastServices.error("Error", "Failed to open attachment: ${e.toString()}");
      }
    }

    if (attachmentUrls.length == 1) {
      LoggerService.log(" Single attachment - opening directly");
      await openAttachment(attachmentUrls.first);
      return;
    }

    LoggerService.log(" Multiple attachments (${attachmentUrls.length}) - showing bottom sheet");
    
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
                      color: AppColors.white
                    ),
                  ),
                 8.width,
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color:AppColors.parentBgColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${attachmentUrls.length}',
                      style:const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          12.height,
        
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                itemCount: attachmentUrls.length,
                separatorBuilder: (_, __) => const SizedBox.shrink(),
                itemBuilder: (ctx, index) {
                  final url = attachmentUrls[index];
                  final fileName = extractFilename(url);
        
                  return Container(
                     margin: const EdgeInsets.symmetric(vertical: 6), 
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.textGreyColor.withOpacity(0.3),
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
                       
                        padding:const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.textGreyColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child:const Icon(
                          Icons.attachment,
                          size: 24,
                          color: AppColors.white,
                        ),
                      ),
                      title: Text(
                        fileName,
                        style:const  TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.parentBgColor
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        'Attachment: ${index + 1}',
                        style:const TextStyle(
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
        
           16.height
          ],
        ),
      ),
    );
  },
);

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