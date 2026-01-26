import 'package:get/get.dart';
import 'dart:async';
import 'package:get_storage/get_storage.dart';

import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/getepass_reqeust_response.dart';
import '../repo/gatepass_repo.dart';

class GatepassRequestController extends GetxController {
  // Widget key for GetBuilder
  String gatepassRequestWidgetKey = 'gatepass_request_widget';

  // Loading state
  bool isLoading = false;
  bool isPaginationLoading = false;

  // Pagination properties
  int currentPage = 1;
  int pageSize = 10;
  int totalRecords = 0; 
  int totalPages = 0; 
  bool hasMoreData = true;


  String _selectedStatus = 'pending';
  String get selectedStatus => _selectedStatus;

  void setSelectedStatus(String status) {
    _selectedStatus = status;
    getAllGatepassRequest(page: 1, pageSize: pageSize);
  }

  void resetFilterToDefault() {
    if (_selectedStatus != 'pending') {
      _selectedStatus = 'pending';
      getAllGatepassRequest(page: 1, pageSize: pageSize);
    }
  }

  // Response data
  GatepassRequestResponse? gatepassRequestResponse;
  List<Gatepass> allGatepassRequests = [];
  

  final Set<String> _actedUponApprovalIds = {};
  
  bool hasUserAlreadyActed(String? gatepassApprovalId) {
    if (gatepassApprovalId == null || gatepassApprovalId.isEmpty) {
      return false;
    }
    return _actedUponApprovalIds.contains(gatepassApprovalId);
  }
  
  void markAsActedUpon(String? gatepassApprovalId) {
    if (gatepassApprovalId != null && gatepassApprovalId.isNotEmpty) {
      _actedUponApprovalIds.add(gatepassApprovalId);
      update([gatepassRequestWidgetKey]);
    }
  }

  @override
  void onInit() {
    super.onInit();
    getAllGatepassRequest(page: currentPage,pageSize: pageSize);
  }

    final IGatepassRepo _gatepassRepo = GatepassRepo();

  /// Fetch all gatepass requests (initial load)
  Future<void> getAllGatepassRequest({required int page, required int pageSize}) async {
    try {
      isLoading = true;
      currentPage = 1;
      totalPages = 0;
      totalRecords = 0;
      allGatepassRequests.clear(); 
      hasMoreData = true;
      update([gatepassRequestWidgetKey]);

      await _fetchGatepassRequests(page: 1, pageSize: pageSize);

      isLoading = false;
      update([gatepassRequestWidgetKey]);
    } catch (e) {
      isLoading = false;
      update([gatepassRequestWidgetKey]);
      ToastServices.error('Error', 'Failed to fetch gatepass requests: $e');
    }
  }

  /// Fetch gatepass requests for pagination
  Future<void> fetchGatepassRequestsPaginated(int page, int limit) async {
    if (isPaginationLoading || !hasMoreData) return;

    try {
      isPaginationLoading = true;
      update([gatepassRequestWidgetKey]);

      await _fetchGatepassRequests(page: page, pageSize: limit);
      isPaginationLoading = false;
      currentPage = page;
      update([gatepassRequestWidgetKey]);

    } catch (e) {
      isPaginationLoading = false;
      update([gatepassRequestWidgetKey]);

      ToastServices.error(
          'Error', 'Failed to fetch more gatepass requests: $e');
    }
  }

  /// Private method to fetch gatepass requests from API
 Future<void> _fetchGatepassRequests({required int page, required int pageSize}) async {
  String clientId = GetStorage().read(LocalStorageKeyStrings.clientId).toString();

  String apiStatus = _selectedStatus;
  if (_selectedStatus.toLowerCase() == 'late') {
    apiStatus = 'in'; 
  } else if (_selectedStatus.toLowerCase() == 'approved') {
    apiStatus = 'approved'; 
  } else if (_selectedStatus.toLowerCase() == 'in') {
    apiStatus = 'in'; 
  }

  Map<String, dynamic> queryParams = {
    "page": page.toString(),
    "limit": pageSize.toString(),
  };

  if (apiStatus.toLowerCase() != 'all') {
    queryParams["status"] = apiStatus;
  }
  final response = await _gatepassRepo.getAllGatepassesReqeust(
    clientId: clientId, 
    data: queryParams
  ); 

  if (response != null) {
    gatepassRequestResponse = response;

    totalRecords = response.totalGatepass ?? 0;
    totalPages = response.totalPages ?? 0;
    currentPage = response.currentPage ?? page;

    List<Gatepass> fetchedItems = response.gatepass ?? [];

   if (_selectedStatus.toLowerCase() == 'in') {
      fetchedItems = fetchedItems.where((gatepass) {
        if (gatepass.returnedDate != null && gatepass.startDate != null) {
          final returned = gatepass.returnedDate!.toLocal();
          final start = gatepass.startDate!.toLocal();
          
          final returnedDay = DateTime(returned.year, returned.month, returned.day);
          final startDay = DateTime(start.year, start.month, start.day);

          return !returnedDay.isAfter(startDay);
        }
        return true; 
      }).toList();
    } else if (_selectedStatus.toLowerCase() == 'late') {
      fetchedItems = fetchedItems.where((gatepass) {
        if (gatepass.returnedDate != null && gatepass.startDate != null) {
          final returned = gatepass.returnedDate!.toLocal();
          final start = gatepass.startDate!.toLocal();
          
          final returnedDay = DateTime(returned.year, returned.month, returned.day);
          final startDay = DateTime(start.year, start.month, start.day);

          return returnedDay.isAfter(startDay); 
        }
        return false; 
      }).toList();
    }


    // Add new items to the list
    if (page == 1) {
      // First page - replace all data
      allGatepassRequests = fetchedItems;
    } else {
      // Subsequent pages - append data
      allGatepassRequests.addAll(fetchedItems);
    }
    final bool hasMorePagesFromAPI = currentPage < totalPages;
    final bool lastPageHadItems = fetchedItems.isNotEmpty;
    if (_selectedStatus.toLowerCase() == 'in' || _selectedStatus.toLowerCase() == 'late') {
      hasMoreData = hasMorePagesFromAPI;
    } else {
      hasMoreData = hasMorePagesFromAPI && lastPageHadItems;
    }

    update([gatepassRequestWidgetKey]);
  }
}

  /// Approve or reject gatepass request
  Future<void> approveGatepass(String? gatepassId, String action,
      {String? reason}) async {
    if (gatepassId == null) return;
    try {
      showLoadingDialog();
      Map<String, dynamic> data = {"action": action};
      if (reason != null && reason.isNotEmpty) {
        data["rejected_reason"] = reason;
      }
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      await _gatepassRepo.approveRejectGatepass(
          clientId: clientId, data: data, gatepassId: gatepassId);
      
      markAsActedUpon(gatepassId);
      
      ToastServices.success(
        'Success',
        'Gatepass ${action == "approved" ? "approved" : "rejected"} successfully',
      );
      await getAllGatepassRequest(page: currentPage,pageSize: pageSize);
      hideLoadingDialog();
    } catch (e) {
      hideLoadingDialog();
      ToastServices.error('Error', 'Failed to $action gatepass: $e');
    }
  }

  /// Refresh data (for pull-to-refresh)
  Future<void> refreshGatepassRequests() async {
    await getAllGatepassRequest(page: 1, pageSize: pageSize);
  }
  Future<bool> updateGatepassStatus({
    required String gatepassId,
    required Map<String, dynamic> data,
  }) async {
    try {
       showLoadingDialog();
      isLoading = true; 
      update([gatepassRequestWidgetKey]);
      
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null) {
        ToastServices.error('Error', 'Client ID not found');
        return false;
      }

      final success = await _gatepassRepo.updateAttendanceGatepass(
          clientId: clientId.toString(),
          gatepassId: gatepassId,
          data: data,
      );

      if (success) {
        ToastServices.success('Success', 'Updated successfully');
        await getAllGatepassRequest(page: currentPage,pageSize: pageSize);
        return true;
      } else {
        ToastServices.error('Error', 'Failed to update');
        return false;
      }
      
    } catch (e) {
      ToastServices.error('Error', e.toString());
      return false;
    } finally {
       hideLoadingDialog();
      isLoading = false;
      update([gatepassRequestWidgetKey]);
    }
  }
}