import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/model/assets_approved_requiest_model.dart';
import 'package:office_book_app/features/asset_managment/model/assets_pending_requiest_model.dart';
import 'package:office_book_app/features/asset_managment/model/get_all_requiest_model.dart';
import 'package:office_book_app/features/asset_managment/repo/assets_requiest_repo.dart';
import 'package:office_book_app/features/asset_managment/widget/assets_alloketed.dart';
import 'package:office_book_app/features/asset_managment/widget/assets_pending.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';

class AssetsController extends GetxController {
  /// Observables
  var pendingRequests = <AssetRequest>[].obs;
  var allocatedAssets = <AllocatedAsset>[].obs;
  var allRequests = <GetAllocatedAsset>[].obs;

  /// Repo
  final IAssetRequestRepo _assetsRepo = AssetRequestRepo();

  /// Keys
  static const String assetsKey = 'assets_key';

  /// Models
  AssetsPendingRequiersResponseModel? _assetsPendingRequiersResponseModel;
  AssetsPendingRequiersResponseModel? get assetsPendingRequiersResponseModel =>
      _assetsPendingRequiersResponseModel;

  AssetsApprovedRequiersResponseModel? _assetsApprovedRequiersResponseModel;
  AssetsApprovedRequiersResponseModel? get assetsApprovedRequiersResponseModel =>
      _assetsApprovedRequiersResponseModel;

  GetAllRequiersResponseModel? _getAllRequiersResponseModel;
  GetAllRequiersResponseModel? get getAllRequiersResponseModel =>
      _getAllRequiersResponseModel;

  /// State
  bool isLoaddingCount = true;
  String? errorMessage;

  @override
  void onInit() {
    super.onInit();
    getPendingAssets();
    getApprovedRequiest();
    getAllRequiest();
  }

  /// Fetch Pending Assets
  Future<void> getPendingAssets() async {
    try {
      isLoaddingCount = true;
      update([assetsKey]);

      Map<String, dynamic> data = {
        "type": "approver",
        "status": "pending"
      };

      _assetsPendingRequiersResponseModel =
          await _assetsRepo.assetsRequiestPending(data: data);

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

  /// Fetch Approved / Allocated Assets
  Future<void> getApprovedRequiest() async {
    try {
      isLoaddingCount = true;
      errorMessage = null;
      update([assetsKey]);

      Map<String, dynamic> data = {
        "type": "approver",
        "status": "approved"
      };

      _assetsApprovedRequiersResponseModel =
          await _assetsRepo.assetsRequiestApproved(data: data);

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
          );
        }).toList();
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

  /// Fetch All Requests (exclude pending & approved)
  Future<void> getAllRequiest() async {
    try {
      isLoaddingCount = true;
      errorMessage = null;
      update([assetsKey]);

      Map<String, dynamic> data = {
        "exclude_status": ["pending", "approved"],
        "type": "approver"
      };

      _getAllRequiersResponseModel =
          await _assetsRepo.getAllRequiest(data: data);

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

      isLoaddingCount = false;
      update([assetsKey]);
    } catch (e) {
      isLoaddingCount = false;
      update([assetsKey]);
      ToastServices.error(
        "Error",
        "Something went wrong. Please try again later!",
      );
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
      "remarks": remarks
    };

    _getAllRequiersResponseModel = await _assetsRepo.approverdrequest(
      data: data,
      approverId: approvedId,
    );

    // ✅ Success check
    if (_getAllRequiersResponseModel != null &&
        _getAllRequiersResponseModel!.message == true) {
      await getPendingAssets();
      LocalStorageKeyStrings.appNavKey.currentState?.pop();
    } else {
      ToastServices.error("Error", "Approval request failed!");
    }

    isLoaddingCount = false;
    update([assetsKey]);
  } catch (e) {
    isLoaddingCount = false;
    update([assetsKey]);
    ToastServices.error(
      "Error",
      "Something went wrong. Please try again later!",
    );
  } finally {
    hideLoadingDialog();
  }
}

}
