import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:get_storage/get_storage.dart';

import 'package:intl/intl.dart';
import '../../../../utils/mic/download_utility.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/getepass_reqeust_response.dart';
import '../model/get_all_in_out_gatepass_model.dart' as in_out_model;
import '../repo/gatepass_repo.dart';

class GatepassRequestController extends GetxController {
  // Widget key for GetBuilder
  String gatepassRequestWidgetKey = 'gatepass_request_widget';

  // Loading state
  bool isLoading = false;
  bool isInOutLoading = false;
  bool isPaginationLoading = false;

  // Pagination properties
  int currentPage = 1;
  int pageSize = 10;
  int totalRecords = 0;
  int totalPages = 0;
  bool hasMoreData = true;

  String downloadingGatepassId = "";

  int inOutCurrentPage = 1;
  int inOutTotalRecords = 0;
  int inOutTotalPages = 0;
  bool inOutHasMoreData = true;

  List<in_out_model.Gatepass> _allFetchedInOutRequests = [];

  String _selectedStatus = 'pending';
  String get selectedStatus => _selectedStatus;

  String _inOutSelectedStatus = 'all';
  String get inOutSelectedStatus => _inOutSelectedStatus;

  void setSelectedStatus(String status) {
    _selectedStatus = status;
    getAllGatepassRequest(page: 1, pageSize: pageSize);
  }

  void setInOutSelectedStatus(String status) {
    _inOutSelectedStatus = status;
    fetchAllInOutGatepassRequests(page: 1, reset: true);
  }

  void resetFilterToDefault() {
    searchQuery = '';
    _inOutSelectedStatus = 'all';
    if (_selectedStatus != 'pending') {
      _selectedStatus = 'pending';
      getAllGatepassRequest(page: 1, pageSize: pageSize);
    }
  }

  // Response data
  GatepassRequestResponse? gatepassRequestResponse;
  List<Gatepass> allGatepassRequests = [];
  List<Gatepass> _allFetchedRequests = [];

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
    getAllGatepassRequest(page: currentPage, pageSize: pageSize);
  }

  final IGatepassRepo _gatepassRepo = GatepassRepo();

  /// Fetch all gatepass requests (initial load)
  Future<void> getAllGatepassRequest(
      {required int page, required int pageSize}) async {
    try {
      isLoading = true;
      allGatepassRequests = []; 
      update([gatepassRequestWidgetKey]);
      currentPage = 1;
      totalPages = 0;
      totalRecords = 0;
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

  String searchQuery = '';

  void updateSearchQuery(String query) {
    searchQuery = query;
    getAllGatepassRequest(page: 1, pageSize: pageSize);
  }

  void updateInOutSearchQuery(String query) {
    searchQuery = query;
    fetchAllInOutGatepassRequests(page: 1, reset: true);
  }

  void clearSearch() {
    searchQuery = '';
  }

  /// Private method to fetch gatepass requests from API
  Future<void> _fetchGatepassRequests(
      {required int page, required int pageSize}) async {
    String clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId).toString();

    String apiStatus = _selectedStatus;

    Map<String, dynamic> queryParams = {
      "page": page.toString(),
      "limit": pageSize.toString(),
    };

    if (searchQuery.isNotEmpty) {
      queryParams["k"] = searchQuery;
    }

    if (apiStatus.toLowerCase() != 'all') {
      queryParams["status"] = apiStatus;
    }
    final response = await _gatepassRepo.getAllGatepassesReqeust(
        clientId: clientId, data: queryParams);

    if (response != null) {
      gatepassRequestResponse = response;

      totalRecords = response.totalGatepass ?? 0;
      totalPages = response.totalPages ?? 0;
      currentPage = response.currentPage ?? page;

      List<Gatepass> fetchedItems = response.gatepass ?? [];

      if (page == 1) {
        _allFetchedRequests = fetchedItems;
      } else {
        _allFetchedRequests.addAll(fetchedItems);
      }

      if (_selectedStatus.toLowerCase() == 'in') {
        allGatepassRequests = _allFetchedRequests
            .where((g) =>
                g.status?.toLowerCase() == 'in' ||
                (g.status?.toLowerCase() == 'approved' &&
                    g.returnedDate != null))
            .toList();
        totalRecords = allGatepassRequests.length;
      } else if (_selectedStatus.toLowerCase() == 'out') {
        allGatepassRequests = _allFetchedRequests
            .where((g) =>
                g.status?.toLowerCase() == 'out' ||
                (g.status?.toLowerCase() == 'approved' &&
                    g.outDate != null &&
                    g.returnedDate == null))
            .toList();
        totalRecords = allGatepassRequests.length;
      } else if (_selectedStatus.toLowerCase() == 'late') {
        allGatepassRequests = _allFetchedRequests
            .where((g) =>
                g.status?.toLowerCase() == 'late' ||
                (g.status?.toLowerCase() == 'approved' &&
                    g.outDate != null &&
                    g.returnedDate == null))
            .toList();
        totalRecords = allGatepassRequests.length;
      } else {
        allGatepassRequests = List.from(_allFetchedRequests);
      }
      final bool hasMorePagesFromAPI = currentPage < totalPages;
      final bool lastPageHadItems = fetchedItems.isNotEmpty;
      hasMoreData = hasMorePagesFromAPI && lastPageHadItems;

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
      await getAllGatepassRequest(page: currentPage, pageSize: pageSize);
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
        hideLoadingDialog();
        isLoading = false;
        update([gatepassRequestWidgetKey]);
        ToastServices.error('Error', 'Client ID not found');
        return false;
      }

      final success = await _gatepassRepo.updateAttendanceGatepass(
        clientId: clientId.toString(),
        gatepassId: gatepassId,
        data: data,
      );

      hideLoadingDialog();
      isLoading = false;
      update([gatepassRequestWidgetKey]);

      if (success) {
        String action = data['action'] as String;
        if (action == 'hostel_out') {
          ToastServices.success('Success', 'Checked out successfully');
        } else if (action == 'hostel_in') {
          ToastServices.success('Success', 'Checked in successfully');
        } else {
          ToastServices.success('Success', 'Updated successfully');
        }

        await getAllGatepassRequest(page: currentPage, pageSize: pageSize);
        await fetchAllInOutGatepassRequests(
            page: inOutCurrentPage, reset: false);

        return true;
      }

      return false;
    } on DioException catch (e) {
      hideLoadingDialog();
      isLoading = false;
      update([gatepassRequestWidgetKey]);

      String errorMessage = 'Something went wrong';
      if (e.response?.data != null) {
        if (e.response!.data is Map) {
          final errorData = e.response!.data as Map<String, dynamic>;
          errorMessage =
              errorData['message'] ?? errorData['error'] ?? errorMessage;
        } else if (e.response!.data is String) {
          errorMessage = e.response!.data;
        }
      }

      ToastServices.error('Error', errorMessage);

      return false;
    } catch (e) {
      hideLoadingDialog();
      isLoading = false;
      update([gatepassRequestWidgetKey]);

      String errorMessage = e
          .toString()
          .replaceAll('Exception: ', '')
          .replaceAll('Error: ', '')
          .trim();

      ToastServices.error('Error', errorMessage);

      return false;
    }
  }

  List<in_out_model.Gatepass> allInOutGatepassRequests = [];

  Future<void> fetchAllInOutGatepassRequests(
      {int page = 1, bool reset = true}) async {
    try {
      if (reset) {
        isInOutLoading = true;
        allInOutGatepassRequests = []; 
        update([gatepassRequestWidgetKey]);
        inOutCurrentPage = 1;
        inOutTotalPages = 0;
        inOutTotalRecords = 0;
        inOutHasMoreData = true;
      } else {
        isPaginationLoading = true;
        update([gatepassRequestWidgetKey]);
      }

      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();

      Map<String, dynamic> queryParams = {
        'page': page.toString(),
        'limit': pageSize.toString(),
      };

      if (searchQuery.isNotEmpty) {
        queryParams['k'] = searchQuery;
      }

      if (_inOutSelectedStatus.toLowerCase() != 'all') {
        queryParams['status'] = _inOutSelectedStatus;
      }

      final response = await _gatepassRepo.getAllInOutGatepasses(
        clientId,
        page: page,
        limit: pageSize,
        queryParams: queryParams,
      );

      if (response != null) {
        inOutTotalRecords = response.totalGatepass;
        inOutTotalPages = response.totalPages;
        inOutCurrentPage = response.currentPage;

        List<in_out_model.Gatepass> fetchedItems = response.gatepass;

        if (reset) {
          _allFetchedInOutRequests = fetchedItems;
        } else {
          _allFetchedInOutRequests.addAll(fetchedItems);
        }

        if (_inOutSelectedStatus.toLowerCase() == 'fine_cancelled') {
          allInOutGatepassRequests = _allFetchedInOutRequests
              .where((gatepass) => isFineCancelled(gatepass))
              .toList();
          inOutTotalRecords = allInOutGatepassRequests.length;
        } else if (_inOutSelectedStatus.toLowerCase() == 'late') {
          allInOutGatepassRequests = _allFetchedInOutRequests
              .where((gatepass) =>
                  !isFineCancelled(gatepass) &&
                  (gatepass.fineAmount > 0) &&
                  gatepass.paidStatus != true)
              .toList();
          inOutTotalRecords = allInOutGatepassRequests.length;
        } else if (_inOutSelectedStatus.toLowerCase() == 'paid') {
          allInOutGatepassRequests = _allFetchedInOutRequests
              .where((gatepass) => gatepass.paidStatus == true)
              .toList();
          inOutTotalRecords = allInOutGatepassRequests.length;
        } else if (_inOutSelectedStatus.toLowerCase() == 'all') {
          allInOutGatepassRequests = List.from(_allFetchedInOutRequests);
        } else {
          allInOutGatepassRequests = _allFetchedInOutRequests.where((gatepass) {
            final bool statusMatch = gatepass.status.toLowerCase() ==
                _inOutSelectedStatus.toLowerCase();
            if (!statusMatch) return false;

            if (_inOutSelectedStatus.toLowerCase() == 'rejected') return true;

            return !isFineCancelled(gatepass) &&
                (gatepass.fineAmount == 0) &&
                gatepass.paidStatus != true;
          }).toList();
          inOutTotalRecords = allInOutGatepassRequests.length;
        }

        final bool hasMorePagesFromAPI = inOutCurrentPage < inOutTotalPages;
        final bool lastPageHadItems = fetchedItems.isNotEmpty;
        inOutHasMoreData = hasMorePagesFromAPI && lastPageHadItems;
      }
    } catch (e) {
      if (reset) {
        ToastServices.error('Error', 'Failed to fetch in/out gatepasses: $e');
      }
    } finally {
      isInOutLoading = false;
      isPaginationLoading = false;
      isLoading = false;
      update([gatepassRequestWidgetKey]);
    }
  }

  Future<void> fetchInOutGatepassRequestsPaginated(int page, int limit) async {
    if (isInOutLoading || !inOutHasMoreData) return;
    await fetchAllInOutGatepassRequests(page: page, reset: false);
  }

  bool isFineCancelled(in_out_model.Gatepass gatepass) {
    return gatepass.fineCancelReason != null &&
        gatepass.fineCancelReason!.isNotEmpty;
  }

  Future<bool> fineCancel({
    required String gatepassId,
    required String reason,
  }) async {
    try {
      showLoadingDialog();
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null) {
        hideLoadingDialog();
        ToastServices.error('Error', 'Client ID not found');
        return false;
      }

      final response = await _gatepassRepo.fineCancel(
        clientId: clientId.toString(),
        gatepassId: gatepassId,
        data: {'cancel_reason': reason},
      );

      hideLoadingDialog();

      if (response != null) {
        ToastServices.success('Success', 'Fine cancelled successfully');
        await getAllGatepassRequest(page: currentPage, pageSize: pageSize);
        await fetchAllInOutGatepassRequests(
            page: inOutCurrentPage, reset: false);
        return true;
      }
      return false;
    } catch (e) {
      hideLoadingDialog();
      String errorMessage = e.toString().replaceAll('Exception: ', '').trim();
      ToastServices.error('Error', 'Failed to cancel fine: $errorMessage');
      return false;
    }
  }

  bool isGatepassDownloading(String gatepassId) {
    return downloadingGatepassId == gatepassId;
  }

  Future<bool> downloadGatepassReceipt({
    required String paymentId,
    required String clientId,
    required String admissionId,
  }) async {
    if (paymentId.isEmpty || clientId.isEmpty || admissionId.isEmpty) {
    
      ToastServices.error(
        'Download Failed',
        'Download Failed',
      );
      return false;
    }

    try {
      downloadingGatepassId = paymentId;
      update([gatepassRequestWidgetKey]);

      final formatter = DateFormat('dd-MM-yyyy_HHmmss');
      final formattedDate = formatter.format(DateTime.now());
      final filename = 'gatepass_receipt_$formattedDate.pdf';
      
      final url = 'https://${EndPoint.appBaseUrl}/auth/api/pdf-templates/generate';

      final queryParams = {
        'template_type': 'gatepass',
        'client_id': clientId,
        'admission_id': admissionId,
        'payment_id': paymentId,
        'type': 'gatepass',
        'language': 'english',
      };

      final result = await DownloadUtility.downloadFile(
        url: url,
        filename: filename,
        queryParams: queryParams,
      );

      downloadingGatepassId = "";
      update([gatepassRequestWidgetKey]);
      return result;
    } catch (e) {
      downloadingGatepassId = "";
      update([gatepassRequestWidgetKey]);
      ToastServices.error('Error', 'Failed to download receipt');
      return false;
    }
  }
}
