import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/model/assets_approved_requiest_model.dart'
    as approved;
import 'package:office_book_app/features/asset_managment/model/assets_pending_requiest_model.dart'
    as pending;
import 'package:office_book_app/features/asset_managment/model/get_all_requiest_model.dart'
    as all;
import 'package:office_book_app/features/asset_managment/repo/assets_requiest_repo.dart';
import 'package:office_book_app/features/asset_managment/widget/assets_alloketed.dart';
import 'package:office_book_app/features/asset_managment/widget/assets_pending.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';

import '../../../utils/logger_service.dart';

class AssetsController extends GetxController {
  /// Observables
  var pendingRequests = <AssetRequest>[].obs;
  var allocatedAssets = <AllocatedAsset>[].obs;
  var allRequests = <GetAllocatedAsset>[].obs;

  /// Repo
  final IAssetRequestRepo _assetsRepo = AssetRequestRepo();

  /// Keys
  final String assetsKey = 'assets_key';

  /// Models
  pending.AssetsPendingRequiersResponseModel?
      _assetsPendingRequiersResponseModel;
  pending.AssetsPendingRequiersResponseModel?
      get assetsPendingRequiersResponseModel =>
          _assetsPendingRequiersResponseModel;

  approved.AssetsApprovedRequiersResponseModel?
      _assetsApprovedRequiersResponseModel;
  approved.AssetsApprovedRequiersResponseModel?
      get assetsApprovedRequiersResponseModel =>
          _assetsApprovedRequiersResponseModel;

  all.GetAllRequiersResponseModel? _getAllRequiersResponseModel;
  all.GetAllRequiersResponseModel? get getAllRequiersResponseModel =>
      _getAllRequiersResponseModel;

  /// State
  bool isLoaddingCount = true;
  String? errorMessage;

  int pageSize = 10;

  int totalPendingRecords = 0;
  int totalApprovedRecords = 0;
  int totalAllRecords = 0;

  int pendingPage = 1;
  int approvedPage = 1;
  int allPage = 1;

  bool isPendingPaginating = false;
  bool isApprovedPaginating = false;
  bool isAllPaginating = false;

  bool hasMorePending = true;
  bool hasMoreApproved = true;
  bool hasMoreAll = true;

  List<approved.Request> approvedRequests = [];
  List<pending.Request> allPendingRequests = [];
  List<all.Request> allAllocatedRequests = [];

  @override
  void onInit() {
    super.onInit();
  }

  /// Fetch Pending Assets
  Future<void> getPendingAssets() async {
    try {
      isLoaddingCount = true;
      pendingPage = 1;
      hasMorePending = true;
      pendingRequests.clear();
      update([assetsKey]);

      Map<String, dynamic> data = {
        "type": "approver",
        "status": "pending",
      };

      _assetsPendingRequiersResponseModel =
          await _assetsRepo.assetsRequiestPending(
        data: data,
        page: pendingPage,
        limit: pageSize,
      );

      pendingRequests.value =
          _assetsPendingRequiersResponseModel?.requests?.map((req) {
                return AssetRequest(
                  id: req.assetRequestId ?? '',
                  approverId: (req.approvers != null &&
                          req.approvers!.isNotEmpty)
                          ? (req.approvers!.first.id ?? '')
                          : '',
                  memberName:
                      "${req.user?.firstName ?? ''} ${req.user?.lastName ?? ''}",
                  assetType: req.assetCategory?.name ?? '',
                  status: req.status ?? '',
                  priority: req.priority ?? '',
                );
              }).toList() ??
              [];
      totalPendingRecords =
          _assetsPendingRequiersResponseModel!.totalCount ?? 0;
      hasMorePending = pendingRequests.length < totalPendingRecords;

      isLoaddingCount = false;
      update([assetsKey]);
    } catch (e) {
      isLoaddingCount = false;
      update([assetsKey]);
      ToastServices.error(
        "Error",
        "Something went wrong. Please try after some time (pending)!",
      );
    }
  }

// fetch pending requests for pagination
  Future<void> fetchPendingRequests(int page, int pageSize) async {
    if (isPendingPaginating || !hasMorePending) return;

    try {
      isPendingPaginating = true;
      update([assetsKey]);

      _assetsPendingRequiersResponseModel =
          await _assetsRepo.assetsRequiestPending(
        data: {
          "type": "approver",
          "status": "pending",
        },
        page: page,
        limit: pageSize,
      );

      if (_assetsPendingRequiersResponseModel != null &&
          _assetsPendingRequiersResponseModel!.requests != null &&
          _assetsPendingRequiersResponseModel!.requests!.isNotEmpty) {
        final newItems = _assetsPendingRequiersResponseModel!.requests!
            .map((req) => AssetRequest(
                  id: req.assetRequestId ?? '',
                  approverId:
                      (req.approvers != null && req.approvers!.isNotEmpty)
                          ? (req.approvers!.first.id ?? '')
                          : '',
                  memberName:
                      "${req.user?.firstName ?? ''} ${req.user?.lastName ?? ''}",
                  assetType: req.assetCategory?.name ?? '',
                  status: req.status ?? '',
                  priority: req.priority ?? '',
                ))
            .toList();

        pendingRequests.addAll(newItems);

        pendingPage = page;
        totalPendingRecords =
            _assetsPendingRequiersResponseModel!.totalCount ?? 0;
        hasMorePending = pendingRequests.length < totalPendingRecords;
      } else {
        hasMorePending = false;
      }

      isPendingPaginating = false;
      update([assetsKey]);
    } catch (e) {
      isPendingPaginating = false;
      update([assetsKey]);
      ToastServices.error("Error", "Failed to load pending requests!");
    }
  }

  /// Fetch Approved / Allocated Assets
  Future<void> getApprovedRequiest() async {
    try {
      isLoaddingCount = true;
      approvedPage = 1;
      hasMoreApproved = true;
      allocatedAssets.clear();

      errorMessage = null;
      update([assetsKey]);

      Map<String, dynamic> data = {
        "type": "approver",
        "status": "approved"
      };

      _assetsApprovedRequiersResponseModel =
          await _assetsRepo.assetsRequiestApproved(
        data: data,
        page: approvedPage,
        limit: pageSize,
      );

      if (_assetsApprovedRequiersResponseModel?.requests == null ||
          _assetsApprovedRequiersResponseModel!.requests!.isEmpty) {
        allocatedAssets.clear();
      } else {
        allocatedAssets.value =
            _assetsApprovedRequiersResponseModel!.requests!.map((req) {
          return AllocatedAsset(
            assetType: req.assetCategory?.name ?? '',
            memberName:
                "${req.user?.firstName ?? ''} ${req.user?.lastName ?? ''}",
            status: req.status ?? '',
            priority: req.priority ?? '',
            id: req.assetCategoryId ?? "",
            assetRequestId: req.assetRequestId ?? '',
          );
        }).toList();
        totalApprovedRecords =
            _assetsApprovedRequiersResponseModel!.totalCount ?? 0;
        hasMoreApproved = allocatedAssets.length < totalApprovedRecords;
      }

      isLoaddingCount = false;
      update([assetsKey]);
    } catch (e) {
      isLoaddingCount = false;
      allocatedAssets.clear();
      update([assetsKey]);
      ToastServices.error(
        "Error",
        "Something went wrong. Please try again later!",
      );
    }
  }
  // fetch approved requests for pagination

  Future<void> fetchApprovedRequests(int page, int pageSize) async {
    if (isApprovedPaginating || !hasMoreApproved) return;

    try {
      isApprovedPaginating = true;
      update([assetsKey]);

      _assetsApprovedRequiersResponseModel =
          await _assetsRepo.assetsRequiestApproved(data: {
        "type": "approver",
        "status": "approved",
      }, page: page, limit: pageSize);

      if (_assetsApprovedRequiersResponseModel != null &&
          _assetsApprovedRequiersResponseModel!.requests != null &&
          _assetsApprovedRequiersResponseModel!.requests!.isNotEmpty) {
        final newItems = _assetsApprovedRequiersResponseModel!.requests!
            .map((req) => AllocatedAsset(
                  assetType: req.assetCategory?.name ?? '',
                  memberName:
                      "${req.user?.firstName ?? ''} ${req.user?.lastName ?? ''}",
                  status: req.status ?? '',
                  priority: req.priority ?? '',
                  id: req.assetCategoryId ?? "",
                  assetRequestId: req.assetRequestId ?? '',
                ))
            .toList();

        allocatedAssets.addAll(newItems);

        approvedPage = page;
        totalApprovedRecords =
            _assetsApprovedRequiersResponseModel!.totalCount ?? 0;
        hasMoreApproved = allocatedAssets.length < totalApprovedRecords;
      } else {
        hasMoreApproved = false;
      }

      isApprovedPaginating = false;
      update([assetsKey]);
    } catch (e) {
      isApprovedPaginating = false;
      update([assetsKey]);
      ToastServices.error("Error", "Failed to load approved requests!");
    }
  }

  /// Fetch All Requests (exclude pending & approved)
  Future<void> getAllRequiest() async {
    try {
      isLoaddingCount = true;
      allPage = 1;
      hasMoreAll = true;
      allRequests.clear();

      errorMessage = null;
      update([assetsKey]);

      Map<String, dynamic> data = {
        "exclude_status": ["pending", "approved"],
        "type": "approver"
      };

      _getAllRequiersResponseModel = await _assetsRepo.getAllRequiest(
        data: data,
        page: allPage,
        limit: pageSize,
      );

      allRequests.value =
          _getAllRequiersResponseModel?.requests?.map((req) {
            return GetAllocatedAsset(
              memberName:
                  "${req.user?.firstName ?? ''} ${req.user?.lastName ?? ''}",
              assetType: req.assetCategory?.name ?? '',
              status: req.status ?? '',
              priority: req.priority ?? '',
            );
          }).toList() ??
          [];
      totalAllRecords = _getAllRequiersResponseModel!.totalCount ?? 0;
      hasMoreAll = allRequests.length < totalAllRecords;

      isLoaddingCount = false;
      update([assetsKey]);
    } catch (e) {
      isLoaddingCount = false;
      update([assetsKey]);
      LoggerService.log("Error fetching all requests: $e");
      ToastServices.error(
        "Error",
        "Failed to load requests. Please try again.",
      );
    }
  }

  Future<void> fetchAllRequests(int page, int pageSize) async {
    if (isAllPaginating || !hasMoreAll) return;

    try {
      isAllPaginating = true;
      update([assetsKey]);

      final response = await _assetsRepo.getAllRequiest(data: {
        "exclude_status": ["pending", "approved"],
        "type": "approver",
      }, page: page, limit: pageSize);

      if (response != null &&
          response.requests != null &&
          response.requests!.isNotEmpty) {
        // Append new items to existing list instead of replacing
        final newItems = response.requests!
            .map((req) => GetAllocatedAsset(
                  memberName:
                      "${req.user?.firstName ?? ''} ${req.user?.lastName ?? ''}",
                  assetType: req.assetCategory?.name ?? '',
                  status: req.status ?? '',
                  priority: req.priority ?? '',
                ))
            .toList();

        allRequests.addAll(newItems);
        
        // Update the response model with the new data
        if (_getAllRequiersResponseModel == null) {
          _getAllRequiersResponseModel = response;
        } else {
          // Append new requests to existing list
          _getAllRequiersResponseModel!.requests = [
            ...(_getAllRequiersResponseModel!.requests ?? []),
            ...response.requests!
          ];
          _getAllRequiersResponseModel!.totalCount = response.totalCount;
        }

        allPage = page;
        totalAllRecords = response.totalCount ?? 0;
        hasMoreAll = allRequests.length < totalAllRecords;
      } else {
        hasMoreAll = false;
      }

      isAllPaginating = false;
      update([assetsKey]);
    } catch (e) {
      isAllPaginating = false;
      update([assetsKey]);
      LoggerService.log("Error fetching all requests pagination: $e");
      
      // Don't show error toast for pagination - just stop loading more
      hasMoreAll = false;
    }
  }

  /// Approve/Reject Request
  Future<void> approvedRequiest({
    required String requiestId,
    required String? status,
    String? remarks,
    String? approvedId,
  }) async {
    try {
      showLoadingDialog();
      isLoaddingCount = true;
      errorMessage = null;
      update([assetsKey]);

      Map<String, dynamic> data = {
        "request_id": requiestId,
        "status": status,
        "remarks": remarks,
      };

      final response = await _assetsRepo.approverdrequest(
        data: data,
        approverId: approvedId,
      );
      if (response != null &&
          response['message'] != null &&
          response['message'].toString().isNotEmpty) {
        ToastServices.success("Success", response['message']);
        await getPendingAssets();
      } else {
        ToastServices.error("Error", "Approval request failed!");
      }

    } catch (e) {
      ToastServices.error(
        "Error",
        "Something went wrong. Please try again later!",
      );
    } finally {
      isLoaddingCount = false;
      update([assetsKey]);
      hideLoadingDialog();
    }
  }

}
