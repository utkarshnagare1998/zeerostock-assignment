import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../model/asset_request_details_model.dart';
import '../model/assets_approved_requiest_model.dart'
    as approved;
import '../model/assets_pending_requiest_model.dart'
    as pending;
import '../model/get_all_requiest_model.dart'
    as all hide Request;
import '../repo/asset_managment_repo.dart';
import '../repo/assets_requiest_repo.dart';
import '../widget/assets_alloketed.dart';
import '../widget/assets_pending.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/get_asset_user_response.dart';
import '../model/workflow_trigger_response_model.dart';
import 'asset_filter_controller.dart';

class AssetsController extends GetxController {
  String capFirst(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  /// Observables
  var pendingRequests = <AssetRequest>[].obs;
  var allocatedAssets = <AllocatedAsset>[].obs;
  var allRequests = <GetAllocatedAsset>[].obs;

  Set<int> expandedLevels = {};

  /// Repo
  final IAssetRequestRepo _assetsRepo = AssetRequestRepo();

  final IAssetRepo assetsRepo = AssetRepo();

  TextEditingController rejectReasonController = TextEditingController();
  TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  /// Keys
  final String assetsKey = 'assets_key';

  String selectedStatus = 'all';
  String? selectedUser;
  String? selectedUserName;
  String? selectedPriority;
  String? selectedRequestType;
  int? totalAllRecords;
  bool isLoadingWorkflow = false;
  String? workflowError;
  
  bool isAll(String value) => value.toLowerCase().startsWith('all');

  List<Map<String, String>> users = [];

  void setSelectedStatus(String status) {
    selectedStatus = status;
    update([assetsKey]);
  }

  String _extractEnumValue(dynamic value) {
    if (value == null) return '';
    if (value is String) {
      if (value.contains('.')) {
        return value.split('.').last;
      }
      return value;
    }
    String valueStr = value.toString();
    if (valueStr.contains('.')) {
      return valueStr.split('.').last;
    }
    return valueStr;
  }

  String _sanitizeAssetValue(dynamic value) {
    final text = _extractEnumValue(value).trim();
    if (text.isEmpty ||
        text == '-' ||
        text == '--' ||
        text.toLowerCase() == 'unknown' ||
        text.toLowerCase() == 'null') {
      return '';
    }
    return text;
  }

  String _formatApprovedAssetType(approved.Request req) {
    try {
      final items = _readRawField(req, 'items');
      if (items is List && items.isNotEmpty) {
        final category = _readRawField(items.first, 'assetCategory') ??
            _readRawField(items.first, 'asset_category');
        final name = _sanitizeAssetValue(_readRawField(category, 'name'));
        final subType = _sanitizeAssetValue(_readRawField(category, 'subType'));
        if (name.isNotEmpty && subType.isNotEmpty) {
          return '$name - $subType';
        }
        if (name.isNotEmpty) {
          return name;
        }
        if (subType.isNotEmpty) {
          return subType;
        }
      }
    } catch (_) {}

    try {
      final name = _sanitizeAssetValue(req.assetCategory?.name);
      final subType = _sanitizeAssetValue(req.assetCategory?.subType);
      if (name.isNotEmpty && subType.isNotEmpty) {
        return '$name - $subType';
      }
      if (name.isNotEmpty) {
        return name;
      }
      if (subType.isNotEmpty) {
        return subType;
      }
    } catch (_) {}

    try {
      final category = _readRawField(
            _readRawField(req, 'asset'),
            'assetCategory',
          ) ??
          _readRawField(
            _readRawField(req, 'asset'),
            'asset_category',
          );
      final name = _sanitizeAssetValue(_readRawField(category, 'name'));
      final subType = _sanitizeAssetValue(_readRawField(category, 'subType'));
      if (name.isNotEmpty && subType.isNotEmpty) {
        return '$name - $subType';
      }
      if (name.isNotEmpty) {
        return name;
      }
      if (subType.isNotEmpty) {
        return subType;
      }
    } catch (_) {}

    try {
      final details = _readRawField(req, 'details');
      if (details is List && details.isNotEmpty) {
        final asset = _readRawField(details.first, 'asset');
        final category = _readRawField(asset, 'assetCategory') ??
            _readRawField(asset, 'asset_category');
        final name = _sanitizeAssetValue(_readRawField(category, 'name'));
        final subType = _sanitizeAssetValue(_readRawField(category, 'subType'));
        if (name.isNotEmpty && subType.isNotEmpty) {
          return '$name - $subType';
        }
        if (name.isNotEmpty) {
          return name;
        }
        if (subType.isNotEmpty) {
          return subType;
        }
      }
    } catch (_) {}

    final description = _sanitizeAssetValue(req.description);
    if (description.isNotEmpty) {
      return description;
    }

    return '';
  }

  dynamic _readRawField(dynamic source, String key) {
    if (source is Map<String, dynamic>) {
      return source[key];
    }
    if (source is Map) {
      return source[key];
    }
    try {
      switch (key) {
        case 'assetCategory':
          return source?.assetCategory;
        case 'asset':
          return source?.asset;
        case 'items':
          return source?.items;
        case 'details':
          return source?.details;
        case 'name':
          return source?.name;
        case 'subType':
          return source?.subType;
        case 'uniqueIdentifier':
          return source?.uniqueIdentifier;
        case 'quantity':
          return source?.quantity;
      }
    } catch (_) {}
    return null;
  }

  String _formatRawAssetType(dynamic category) {
    if (category == null) return '';
    final name = _sanitizeAssetValue(_readRawField(category, 'name'));
    final subType = _sanitizeAssetValue(
      _readRawField(category, 'subType') ?? _readRawField(category, 'sub_type'),
    );

    if (name.isNotEmpty && subType.isNotEmpty) {
      return '$name - $subType';
    }
    if (name.isNotEmpty) {
      return name;
    }
    return subType;
  }

  String _formatPendingAssetType(pending.Request req) {
    try {
      final items = _readRawField(req, 'items');
      if (items is List && items.isNotEmpty) {
        final firstItem = items.first;
        final assetType = _formatRawAssetType(
          _readRawField(firstItem, 'assetCategory') ??
              _readRawField(firstItem, 'asset_category'),
        );
        if (assetType.isNotEmpty) {
          return assetType;
        }
      }
    } catch (_) {}

    try {
      final assetType = _formatRawAssetType(_readRawField(req, 'assetCategory'));
      if (assetType.isNotEmpty) {
        return assetType;
      }
    } catch (_) {}

    try {
      final assetType = _formatRawAssetType(
        _readRawField(_readRawField(req, 'asset'), 'assetCategory') ??
            _readRawField(_readRawField(req, 'asset'), 'asset_category'),
      );
      if (assetType.isNotEmpty) {
        return assetType;
      }
    } catch (_) {}

    try {
      final details = _readRawField(req, 'details');
      if (details is List && details.isNotEmpty) {
        final firstDetail = details.first;
        final assetType = _formatRawAssetType(
          _readRawField(
            _readRawField(firstDetail, 'asset'),
            'assetCategory',
          ) ??
              _readRawField(
                _readRawField(firstDetail, 'asset'),
                'asset_category',
              ),
        );
        if (assetType.isNotEmpty) {
          return assetType;
        }
      }
    } catch (_) {}

    try {
      final uniqueIdentifier = _sanitizeAssetValue(
            _readRawField(_readRawField(req, 'asset'), 'uniqueIdentifier'),
          )
          .isNotEmpty
          ? _sanitizeAssetValue(
              _readRawField(_readRawField(req, 'asset'), 'uniqueIdentifier'),
            )
          : _sanitizeAssetValue(
              _readRawField(_readRawField(req, 'asset'), 'unique_identifier'),
            );
      if (uniqueIdentifier.isNotEmpty) {
        return uniqueIdentifier;
      }
    } catch (_) {}

    final description = _sanitizeAssetValue(req.description);
    if (description.isNotEmpty) {
      return description;
    }

    return '';
  }

  int? _extractPendingQuantity(pending.Request req) {
    try {
      final items = _readRawField(req, 'items');
      if (items is List && items.isNotEmpty) {
        final total = items.fold<int>(0, (sum, item) {
          final quantity = _readRawField(item, 'quantity');
          final parsedQuantity =
              quantity is int ? quantity : int.tryParse(quantity.toString());
          return sum + (parsedQuantity ?? 0);
        });
        if (total > 0) {
          return total;
        }
      }
    } catch (_) {}

    try {
      final quantity = _readRawField(_readRawField(req, 'asset'), 'quantity');
      if (quantity is int) {
        return quantity;
      }
      return int.tryParse(quantity.toString());
    } catch (_) {}

    return null;
  }

  /// Models
  pending.AssetsPendingRequiersResponseModel?
      _assetsPendingRequiersResponseModel;
  pending.AssetsPendingRequiersResponseModel?
      get assetsPendingRequiersResponseModel =>
          _assetsPendingRequiersResponseModel;

  WorkflowTriggerResponseModel? _workflowTriggerResponseModel;
  WorkflowTriggerResponseModel? get workflowTriggerResponseModel =>
      _workflowTriggerResponseModel;

  AssetRequestDetailsModel? _assetRequestDetailsModel;
  AssetRequestDetailsModel? get assetRequestDetailsModel =>
      _assetRequestDetailsModel;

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
  //List<Request> fullAllRequestsList = [];

  List<GetAllocatedAsset> allAssetRequests = <GetAllocatedAsset>[].obs;
  bool isLoading = true;

  bool isUserLoading = false;

 Future<List<Map<String, String>>?> getAssetUsers([String? search]) async {
    try {
      isUserLoading = true;
      update([assetsKey]);
      
      final storage = GetStorage();
      final dynamic rawClientId = storage.read(LocalStorageKeyStrings.clientId);
      
      if (rawClientId == null) {
         LoggerService.log("Error: Client ID not found in storage.");
         users = [];
         isUserLoading = false;
         update([assetsKey]);
         return [];
      }
      
      String clientId = rawClientId.toString();

      Map<String, dynamic> data = {
        'status': 'active',
      };
      
      if (search != null && search.isNotEmpty) {
        data['k'] = search;
      }

      final dynamic response = await assetsRepo.getAssetUsers(clientId: clientId, data: data);
      
      if (response != null) {
        LoggerService.log("Raw API Response type: ${response.runtimeType}");
        
        List<Map<String, String>> fetchedUsers = [];
        List<dynamic> usersData = [];

        if (response is GetAssetUserResponse) {
             for (var datum in response.data!) {
                fetchedUsers.add({
                  'id': datum.id.toString(),
                  'name': "${datum.firstName} ${datum.lastName}".trim(),
                });
             }
        } else if (response is List) {
           usersData = response;
        } else if (response is Map<String, dynamic>) {
           if (response.containsKey('data') && response['data'] is List) {
             usersData = response['data'];
           } else if (response.containsKey('users') && response['users'] is List) {
             usersData = response['users'];
           } else {
           }
        }


        for (var userData in usersData) {
           if (userData is Map<String, dynamic>) {
             try {
               String id = userData['id']?.toString() ?? '';
               if (id.isEmpty) id = userData['_id']?.toString() ?? '';

               String firstName = userData['first_name']?.toString() ?? '';
               String lastName = userData['last_name']?.toString() ?? '';
               String fullName = "$firstName $lastName".trim();
               
               if (fullName.isEmpty) {
                 fullName = userData['name']?.toString() ?? '';
               }
               if (fullName.isEmpty) {
                  fullName = userData['username']?.toString() ?? 'Unknown User';
               }
               
               if (id.isNotEmpty) {
                  fetchedUsers.add({
                    'id': id,
                    'name': fullName,
                  });
               }
             } catch (e) {
               LoggerService.log("Error parsing user item: $e");
             }
           }
        }
        
        users = fetchedUsers;
        isUserLoading = false;
        update([assetsKey]); 
        return fetchedUsers;
      }

      users = [];
      isUserLoading = false;
      update([assetsKey]); 
      return [];
    } catch (e, stackTrace) {
      users = [];
      isUserLoading = false;
      update([assetsKey]); 
      return null;
    }
  }
  @override
  void onInit() {
    searchController.clear();
    searchQuery = '';
    clearAllFilters(); // Ensure all filters are cleared on first entry
    super.onInit();
  }
  void getSelectedStatus() {
    selectedStatus = 'all';
    getFilteredAssetRequests();
  }

  void onSearchChanged(String query) {
    searchQuery = query.trim().toLowerCase();
    pendingPage = 1;
    approvedPage = 1;
    allPage = 1;
    hasMorePending = true;
    hasMoreApproved = true;
    hasMoreAll = true;
    allPendingRequests.clear();
    approvedRequests.clear();
    allRequests.clear();
    pendingRequests.clear();
    allocatedAssets.clear();
    getFilteredAssetRequests();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery = '';
    pendingPage = 1;
    approvedPage = 1;
    allPage = 1;
    hasMorePending = true;
    hasMoreApproved = true;
    hasMoreAll = true;
    // Clear existing data
    allPendingRequests.clear();
    approvedRequests.clear();
    allRequests.clear();
    pendingRequests.clear();
    allocatedAssets.clear();
    getFilteredAssetRequests();
  }

  Future<void> getFilteredAssetRequests() async {
    isLoading = true;
    update([assetsKey]);

    switch (selectedStatus) {
      case 'pending':
      case 'pending_approval':
        await getPendingAssets(selectedStatus);
        allAssetRequests.clear();
        for (var req in pendingRequests) {
          allAssetRequests.add(GetAllocatedAsset(
            id: req.id,
            memberName: req.memberName,
            assetType: req.assetType,
            status: req.status,
            priority: req.priority,
            quantity: req.quantity,
            requestType: req.requestType,
          ));
        }
        break;
      case 'approved':
        await getApprovedRequiest(selectedStatus);
        allAssetRequests.clear();
        for (var req in allocatedAssets) {
          allAssetRequests.add(GetAllocatedAsset(
            id: req.id,
            memberName: req.memberName,
            assetType: req.assetType,
            status: req.status,
            priority: req.priority,
            quantity: req.quantity,
            requestType: req.requestType,
          ));
        }
        break;
      case 'all':
      default:
        await getAllRequiest(selectedStatus);
        _applyAdditionalFilters();
        break;
    }

    isLoading = false;
    update([assetsKey]);
    update();
  }

  bool _matchesUser(String memberName, String filterUser) {
    return memberName.toLowerCase().contains(filterUser.toLowerCase());
  }

  bool _matchesSearch(String memberName, String assetType) {
    if (searchQuery.isEmpty) return true;
    return memberName.toLowerCase().contains(searchQuery) ||
           assetType.toLowerCase().contains(searchQuery);
  }



  void _applyAdditionalFilters() {
    if ((selectedUser != null && selectedUser!.isNotEmpty) ||
        (selectedPriority != null && selectedPriority!.isNotEmpty) ||
        (selectedRequestType != null && selectedRequestType!.isNotEmpty)) {
      List<GetAllocatedAsset> filteredRequests = [];

      for (var req in allAssetRequests) {
        bool matchesFilters = true;

        if (selectedUser != null && selectedUser!.isNotEmpty) {
          if (!_matchesUser(req.memberName, selectedUser!)) {
            matchesFilters = false;
          }
        }

        if (matchesFilters &&
            selectedPriority != null &&
            selectedPriority!.isNotEmpty) {
          if (req.priority.toLowerCase() != selectedPriority!.toLowerCase()) {
            matchesFilters = false;
          }
        }

        if (matchesFilters &&
            selectedRequestType != null &&
            selectedRequestType!.isNotEmpty) {
        }

      if (matchesFilters && searchQuery.isNotEmpty) {
        if (!_matchesSearch(req.memberName, req.assetType)) {
          matchesFilters = false;
        }
      }

        if (matchesFilters) {
          filteredRequests.add(req);
        }
      }

      allAssetRequests.assignAll(filteredRequests);
    }
  }

  Future<void> applyAdvancedFilters({
    String? user,
    String? userName,
    String? priority,
    String? requestType,
    String? status,
  }) async {
    selectedUser = user;
    selectedUserName = userName;
    selectedPriority = priority;
    selectedRequestType = requestType;
    if (status != null) {
      selectedStatus = status;
    } else {
      selectedStatus = 'all';
    }
    await getFilteredAssetRequests();
  }

  void clearAllFilters() {
    selectedStatus = 'all';
    selectedUser = null;
    selectedUserName = null;
    selectedPriority = null;
    selectedRequestType = null;
    update([assetsKey]);
  }

  Future<void> getWorkflowTriggerData({
    required String clientId,
    required String triggerId,
  }) async {
    try {
      isLoadingWorkflow = true;
      workflowError = null;
      update([assetsKey]);

      _workflowTriggerResponseModel = await _assetsRepo.getWorkflowTriggerData(
        clientId: clientId,
        triggerId: triggerId,
      );

      if (_workflowTriggerResponseModel == null) {
        workflowError = "Failed to load workflow data";
      } else {
        LoggerService.log(
            "Workflow data loaded successfully - ${_workflowTriggerResponseModel!.data!.length.toString()} workflows found");
      }

      isLoadingWorkflow = false;
      update([assetsKey]);
    } catch (e) {
      isLoadingWorkflow = false;
      workflowError = "Error loading workflow data";
      LoggerService.log("Error fetching workflow data: $e");
      update([assetsKey]);

      ToastServices.error(
        "Error",
        "Failed to load workflow information!",
      );
    }
  }

  void clearWorkflowData() {
    _workflowTriggerResponseModel = null;
    isLoadingWorkflow = false;
    workflowError = null;
    update([assetsKey]);
  }

  /// Fetch Pending Assets
  Future<void> getPendingAssets([String? status]) async {
    try {
      isLoaddingCount = true;
      pendingPage = 1;
      hasMorePending = true;
      pendingRequests.clear();
      update([assetsKey]);

      Map<String, dynamic> data = {
        "type": "approver",
        "exclude_request_type":"purchase"
      };
      
      if (searchQuery.isNotEmpty) {
        data['k'] = searchQuery;
      }

      if (status != null && status != 'pending' && status != 'all') {
        if (status == 'pending_approval' || status == 'pending approval') {
          data["status"] = "pending_approval";
        } else {
          data["status"] = status;
        }
      } else {
        data["status"] = "pending_approval";
      }

      if (selectedUser != null && selectedUser!.isNotEmpty) {
        data["requester_id"] = selectedUser;
      }
      if (selectedPriority != null && selectedPriority!.isNotEmpty) {
        data["priority"] = selectedPriority;
      }
      if (selectedRequestType != null && selectedRequestType!.isNotEmpty) {
        data["request_type"] = selectedRequestType;
      }

      _assetsPendingRequiersResponseModel =
          await _assetsRepo.assetsRequiestPending(
        data: data,
        page: 1,
        limit: pageSize,
      );

      // Populate full list
      allPendingRequests.clear();
      if (_assetsPendingRequiersResponseModel?.requests != null) {
        allPendingRequests.addAll(_assetsPendingRequiersResponseModel!.requests!);
      }

      pendingRequests.value =
          _assetsPendingRequiersResponseModel?.requests?.map((req) {
                String statusStr = _extractEnumValue(req.status);
                String priorityStr = _extractEnumValue(req.priority);
                String firstNameStr = _extractEnumValue(req.user?.firstName);
                String lastNameStr = _extractEnumValue(req.user?.lastName);

                return AssetRequest(
                  id: req.assetRequestId ?? '',
                  approverId:
                      (req.approvers != null && req.approvers!.isNotEmpty)
                          ? (req.approvers!.first.id ?? '')
                          : '',
                  memberName: [firstNameStr, _extractEnumValue(req.user?.middleName), lastNameStr].where((e) => e.isNotEmpty).join(' '),
                  assetType: _formatPendingAssetType(req),
                  status: statusStr,
                  priority: priorityStr,
                  quantity: _extractPendingQuantity(req),
                  requestType: _extractEnumValue(req.requestType),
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
          "exclude_request_type": "purchase",
          "type": "approver",
          "status": "pending",
        },
        
        page: 1,
        limit: 100000,
      );

      if (_assetsPendingRequiersResponseModel != null &&
          _assetsPendingRequiersResponseModel!.requests != null &&
          _assetsPendingRequiersResponseModel!.requests!.isNotEmpty) {
        
        // Append to full list
        allPendingRequests.addAll(_assetsPendingRequiersResponseModel!.requests!);

        final newItems = _assetsPendingRequiersResponseModel!.requests!
            .map((req) {
          String statusStr = _extractEnumValue(req.status);
          String priorityStr = _extractEnumValue(req.priority);
          String firstNameStr = _extractEnumValue(req.user?.firstName);
          String lastNameStr = _extractEnumValue(req.user?.lastName);

          return AssetRequest(
            id: req.assetRequestId ?? '',
                approverId:
                    (req.approvers != null && req.approvers!.isNotEmpty)
                ? (req.approvers!.first.id ?? '')
                : '',
            memberName: [firstNameStr, _extractEnumValue(req.user?.middleName), lastNameStr].where((e) => e.isNotEmpty).join(' '),
            assetType: _formatPendingAssetType(req),
            status: statusStr,
            priority: priorityStr,
            quantity: _extractPendingQuantity(req),
            requestType: _extractEnumValue(req.requestType),
          );
            })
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
  Future<void> getApprovedRequiest([String? status]) async {
    try {
      isLoaddingCount = true;
      approvedPage = 1;
      hasMoreApproved = true;
      allocatedAssets.clear();

      errorMessage = null;
      update([assetsKey]);

      Map<String, dynamic> data = {
        "exclude_request_type": "purchase",
        "type": "approver",
        "status": status ?? "approved"
      };

      if (selectedUser != null && selectedUser!.isNotEmpty) {
        data["requester_id"] = selectedUser;
      }
      if (selectedPriority != null && selectedPriority!.isNotEmpty) {
        data["priority"] = selectedPriority;
      }
      if (selectedRequestType != null && selectedRequestType!.isNotEmpty) {
        data["request_type"] = selectedRequestType;
      }
      
      if (searchQuery.isNotEmpty) {
        data['k'] = searchQuery;
      }

      _assetsApprovedRequiersResponseModel =
          await _assetsRepo.assetsRequiestApproved(
        data: data,
        page: 1,
        limit: 10000,
      );

      // Populate full list
      approvedRequests.clear();
      if (_assetsApprovedRequiersResponseModel?.requests != null) {
        approvedRequests.addAll(_assetsApprovedRequiersResponseModel!.requests!);
      }

      if (_assetsApprovedRequiersResponseModel?.requests == null ||
          _assetsApprovedRequiersResponseModel!.requests!.isEmpty) {
        allocatedAssets.clear();
      } else {
        allocatedAssets.value =
            _assetsApprovedRequiersResponseModel!.requests!.map((req) {
          String statusStr = _extractEnumValue(req.status);
          String priorityStr = _extractEnumValue(req.priority);
          String firstNameStr = _extractEnumValue(req.user?.firstName);
          String middleNameStr = _extractEnumValue(req.user?.middleName);
          String lastNameStr = _extractEnumValue(req.user?.lastName);

          final assetTypeName = _formatApprovedAssetType(req);

          return AllocatedAsset(
            assetType: assetTypeName.isNotEmpty ? assetTypeName : 'Unknown',
            memberName: [firstNameStr, middleNameStr, lastNameStr].where((e) => e.isNotEmpty).join(' '),
            status: statusStr,
            priority: priorityStr,
            id: req.assetCategoryId ?? "",
            assetRequestId: req.assetRequestId ?? '',
            requestType: _extractEnumValue(req.requestType),
          );
        }).toList();
        totalApprovedRecords =
            _assetsApprovedRequiersResponseModel!.totalCount ?? 0;
        hasMoreApproved = allocatedAssets.length < totalApprovedRecords;
      }

      if (selectedStatus == 'approved') {
        allAssetRequests.clear();
        for (var req in allocatedAssets) {
          allAssetRequests.add(GetAllocatedAsset(
            id: req.id,
            memberName: req.memberName,
            assetType: req.assetType,
            status: req.status,
            priority: req.priority,
            quantity: req.quantity,
            requestType: req.requestType,
          ));
        }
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
        "exclude_request_type": "purchase",
        "type": "approver",
        "status": "approved",
      }, page: page, limit: pageSize);

      if (_assetsApprovedRequiersResponseModel != null &&
          _assetsApprovedRequiersResponseModel!.requests != null &&
          _assetsApprovedRequiersResponseModel!.requests!.isNotEmpty) {
            
        // Append to full list
        approvedRequests.addAll(_assetsApprovedRequiersResponseModel!.requests!);

        final newItems = _assetsApprovedRequiersResponseModel!.requests!
            .map((req) {
          String statusStr = _extractEnumValue(req.status);
          String priorityStr = _extractEnumValue(req.priority);
          String firstNameStr = _extractEnumValue(req.user?.firstName);
          String middleNameStr = _extractEnumValue(req.user?.middleName);
          String lastNameStr = _extractEnumValue(req.user?.lastName);

          final assetTypeName = _formatApprovedAssetType(req);

          return AllocatedAsset(
            assetType: assetTypeName.isNotEmpty ? assetTypeName : 'Unknown',
            memberName: [firstNameStr, middleNameStr, lastNameStr].where((e) => e.isNotEmpty).join(' '),
            status: statusStr,
            priority: priorityStr,
            id: req.assetCategoryId ?? "",
            assetRequestId: req.assetRequestId ?? '',
            requestType: _extractEnumValue(req.requestType),
          );
            })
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

 Future<void> getAssetFilteredRequests() async {
  try {
    isLoading = true;
    allPage = 1;
    hasMoreAll = true;
    allRequests.clear();
    errorMessage = null;
    update([assetsKey]);

    Map<String, dynamic> data = {
      "exclude_request_type": "purchase",
      "type": "approver",
      "page": 1,
      "limit": 10000,
    };

    if (searchQuery.isNotEmpty) {
      data['k'] = searchQuery;
    }

    if (selectedStatus.isNotEmpty && 
        selectedStatus != 'all status' && 
        selectedStatus != 'all') {
      String normalizedStatus = selectedStatus;
      if (selectedStatus == 'in progress') {
        normalizedStatus = 'in_progress';
      } else if (selectedStatus == 'pending_approval') {
        normalizedStatus = 'pending_approval';
      }
      data["status"] = normalizedStatus;
    }

    if (selectedUser != null && selectedUser!.isNotEmpty) {
      data["requester_id"] = selectedUser;
    }
    
    if (selectedPriority != null && 
        selectedPriority!.isNotEmpty && 
        selectedPriority != 'all priority') {
      data["priority"] = selectedPriority;
    }
    
    if (selectedRequestType != null && 
        selectedRequestType!.isNotEmpty && 
        selectedRequestType != 'all request type') {
      data["request_type"] = selectedRequestType;
    }

    _getAllRequiersResponseModel = await _assetsRepo.getAllRequiest(
      data: data,
      page: allPage,
      limit: pageSize,
    );

    final rawRequests = _getAllRequiersResponseModel?.requests ?? [];

    if (_getAllRequiersResponseModel?.requests == null ||
        _getAllRequiersResponseModel!.requests.isEmpty) {
      allRequests.clear();
    } else {
      allRequests.value = rawRequests.map((req) {
        String statusStr = _extractEnumValue(req.status);
        String priorityStr = _extractEnumValue(req.priority);

        String assetTypeName = '';
        try {
          if (req.items.isNotEmpty) {
            final category = req.items.first.assetCategory;
            assetTypeName = _extractEnumValue(category.name);
            if (category.subType != null && category.subType!.isNotEmpty) {
              assetTypeName = '$assetTypeName - ${category.subType!.toUpperCase()}';
            }
          }
        } catch (e) {}

        String memberName = '';
        try {
          String firstName = _extractEnumValue(req.user.firstName);
          String middleName = _extractEnumValue(req.user.middleName);
          String lastName = _extractEnumValue(req.user.lastName);
          memberName = [firstName, middleName, lastName].where((e) => e.isNotEmpty).join(' ');
                } catch (e) {}

        return GetAllocatedAsset(
          memberName: memberName.isEmpty ? 'Unknown' : memberName,
          assetType: assetTypeName.isEmpty ? 'Unknown' : assetTypeName,
          status: statusStr,
          priority: priorityStr,
        );
      }).toList();
    }

    totalAllRecords = _getAllRequiersResponseModel?.totalCount ?? 0;
    hasMoreAll = allRequests.length < totalAllRecords!;

    allAssetRequests.clear();
    allAssetRequests.addAll(allRequests);

    isLoading = false;
    update([assetsKey]);
    
    // Clear filter UI state after successful API call
    try {
      if (Get.isRegistered<AssetFilterController>()) {
        Get.find<AssetFilterController>().onClearAll();
      }
    } catch (e) {
      LoggerService.log('Error clearing filters: $e');
    }
  } catch (e) {
    isLoading = false;
    allRequests.clear();
    update([assetsKey]);
    ToastServices.error("Error", "Failed to load requests!");
    
    // Clear filter UI state even on failure
    try {
      if (Get.isRegistered<AssetFilterController>()) {
        Get.find<AssetFilterController>().onClearAll();
      }
    } catch (e) {
      LoggerService.log('Error clearing filters: $e');
    }
  }
}

  Future<void> getAllRequiest([String? status]) async {
    try {
      isLoaddingCount = true;
      allPage = 1;
      hasMoreAll = true;
      allRequests.clear();

      errorMessage = null;
      update([assetsKey]);

      Map<String, dynamic> data = {
        "type": "approver",
        "exclude_request_type": "purchase",
      };
      
      if (searchQuery.isNotEmpty) {
        data['k'] = searchQuery;
      }

      if (status != null && status != 'all') {
        String normalizedStatus = status;
        if (status == 'in progress') {
          normalizedStatus = 'in_progress';
        } else if (status == 'pending_approval') {
          normalizedStatus = 'pending_approval';
        }
        data["status"] = normalizedStatus;
      }

      if (selectedUser != null && selectedUser!.isNotEmpty) {
        data["user_id"] = selectedUser;
      }
      
      if (selectedPriority != null && selectedPriority!.isNotEmpty) {
        data["priority"] = selectedPriority;
      }
      
      if (selectedRequestType != null && selectedRequestType!.isNotEmpty) {
        data["request_type"] = selectedRequestType;
      }

      LoggerService.log("=== ALL TAB API CALL ===");
      LoggerService.log("Request data: $data");
      LoggerService.log("Page: $allPage, Limit: $pageSize");

      _getAllRequiersResponseModel = await _assetsRepo.getAllRequiest(
        data: data,
        page: 1,
        limit: 10000,
      );

      final rawRequests = _getAllRequiersResponseModel?.requests ?? [];
      LoggerService.log("=== PROCESSING RAW REQUESTS ===");
      LoggerService.log("Raw requests count: ${rawRequests.length}");
      if (_getAllRequiersResponseModel != null) {
        LoggerService.log("Total count: ${_getAllRequiersResponseModel!.totalCount}");
      }

      if (_getAllRequiersResponseModel?.requests == null ||
          _getAllRequiersResponseModel!.requests.isEmpty) {
        allRequests.clear();
      } else {
        allRequests.value = rawRequests.map((req) {
          String statusStr = _extractEnumValue(req.status);
          String priorityStr = _extractEnumValue(req.priority);

          String assetTypeName = '';
          try {
            if (req.items.isNotEmpty) {
              final category = req.items.first.assetCategory;
              assetTypeName = _extractEnumValue(category.name);
              if (category.subType != null && category.subType!.isNotEmpty) {
                assetTypeName = '$assetTypeName - ${category.subType!.toUpperCase()}';
              }
            }
          } catch (e) {}

          String memberName = '';
          try {
            String firstName = _extractEnumValue(req.user.firstName);
            String middleName = _extractEnumValue(req.user.middleName);
            String lastName = _extractEnumValue(req.user.lastName);
            memberName = [firstName, middleName, lastName].where((e) => e.isNotEmpty).join(' ');
                    } catch (e) {
            LoggerService.log("Error getting user name: $e");
          }

          return GetAllocatedAsset(
            memberName: memberName.isEmpty ? 'Unknown' : memberName,
            assetType: assetTypeName.isEmpty ? 'Unknown' : assetTypeName,
            status: statusStr,
            priority: priorityStr,
          );
        }).toList();
      }

      totalAllRecords = _getAllRequiersResponseModel?.totalCount ?? 0;
      hasMoreAll = allRequests.length < totalAllRecords!;

      LoggerService.log("=== PROCESSED REQUESTS ===");
      LoggerService.log("Processed requests count: ${allRequests.length}");

      allAssetRequests.clear();
      allAssetRequests.addAll(allRequests);

      isLoaddingCount = false;
      update([assetsKey]);
      
    } catch (e) {
      isLoaddingCount = false;
      allRequests.clear();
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

    Map<String, dynamic> requestData = {
      "exclude_request_type": "purchase",
      "type": "approver",
      "page": page,
      "limit": pageSize,
    };
     if (searchQuery.isNotEmpty) {
        requestData['k'] = searchQuery;
      }

    if (selectedStatus.isNotEmpty && 
        selectedStatus != 'all status' && 
        selectedStatus != 'all') {
      String normalizedStatus = selectedStatus;
      if (selectedStatus == 'in progress') {
        normalizedStatus = 'in_progress';
      } else if (selectedStatus == 'pending_approval') {
        normalizedStatus = 'pending_approval';
      }
      requestData["status"] = normalizedStatus;
    }

    if (selectedUser != null && selectedUser!.isNotEmpty) {
      requestData["requester_id"] = selectedUser;
    }
    
    if (selectedPriority != null && 
        selectedPriority!.isNotEmpty && 
        selectedPriority != 'all priority') {
      requestData["priority"] = selectedPriority;
    }
  
    if (selectedRequestType != null && 
        selectedRequestType!.isNotEmpty && 
        selectedRequestType != 'all request type') {
      requestData["request_type"] = selectedRequestType;
    }

    final response = await _assetsRepo.getAllRequiest(
      data: requestData, 
      page: page, 
      limit: pageSize
    );

      if (response != null && response.requests != null) {
        if (response.requests!.isNotEmpty) {
          // Append new items to existing list instead of replacing
          final newItems = response.requests!
              .map((req) {
            String statusStr = _extractEnumValue(req.status);
            String priorityStr = _extractEnumValue(req.priority);

            String memberName = '';
            try {
              if (req.user != null) {
                String firstName = _extractEnumValue(req.user.firstName);
                String middleName = _extractEnumValue(req.user.middleName);
                String lastName = _extractEnumValue(req.user.lastName);
                memberName = [firstName, middleName, lastName].where((e) => e.isNotEmpty).join(' ');
              }
            } catch (e) {
              LoggerService.log("Error getting user name: $e");
            }

            String assetTypeName = '';
            try {
              if (req.items != null && req.items.isNotEmpty && req.items.first.assetCategory != null) {
                final category = req.items.first.assetCategory;
                assetTypeName = _extractEnumValue(category.name);
                if (category.subType != null && category.subType!.isNotEmpty) {
                  assetTypeName = '$assetTypeName - ${category.subType!.toUpperCase()}';
                }
              }
            } catch (e) {
              LoggerService.log("Error getting asset type: $e");
            }

            return GetAllocatedAsset(
              memberName: memberName.isEmpty ? 'Unknown' : memberName,
              assetType: assetTypeName.isEmpty ? 'Unknown' : assetTypeName,
              status: statusStr,
              priority: priorityStr,
            );
              })
              .toList();

          allRequests.addAll(newItems);

          // Update the response model with the new data
          if (_getAllRequiersResponseModel == null) {
            _getAllRequiersResponseModel = response;
          } else {
            // Append new requests to existing list
            _getAllRequiersResponseModel!.requests = [
              ...(_getAllRequiersResponseModel!.requests ),
              ...response.requests!
            ];
            _getAllRequiersResponseModel!.totalCount = response.totalCount;
          }

          allPage = page;
          totalAllRecords = response.totalCount ?? 0;
          hasMoreAll = allRequests.length < totalAllRecords!;

          LoggerService.log("All tab pagination - Page: $page, New items: ${newItems.length}, Total loaded: ${allRequests.length}, Total records: $totalAllRecords, HasMore: $hasMoreAll");
        } else {
          hasMoreAll = false;
        }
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
void applyFiltersFromWidget(Map<String, dynamic> filters) {
  String? user = filters['user']?.toString();
  String? priority = filters['priority']?.toString();
  String? requestType = filters['requestType']?.toString();
  String? status = filters['status']?.toString();
  applyAdvancedFilters(
    user: user,
    priority: priority,
    requestType: requestType,
    status: status,
  );
}

void clearAllFiltersFromWidget() {
  clearAllFilters();
  getFilteredAssetRequests();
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
      
      if (response["success"] == true) {
        ToastServices.success("Success", response["message"] ?? "Approval request successful!");
        await getFilteredAssetRequests();
      } else {
        ToastServices.error("Error", response["message"] ?? "Approval request failed!");
      }

    } catch (e) {
      final displayMessage = e.toString().replaceAll("Exception:", "").trim();
      ToastServices.error(
        "Error",
        displayMessage.isEmpty ? "Something went wrong. Please try again later!" : displayMessage,
      );
    } finally {
      isLoaddingCount = false;
      update([assetsKey]);
      hideLoadingDialog();
      // Clear all filters from this controller
      clearAllFilters();
      // Clear filters from filter controller after API completion
      try {
        if (Get.isRegistered<AssetFilterController>()) {
          Get.find<AssetFilterController>().onClearAll();
        }
      } catch (e) {
        LoggerService.log('Error clearing filters: $e');
      }
    }
  }

  Future<void> approveWorkflowRequest({
    required String clientId,
    required String approverId,
    required String requestId,
  }) async {
    try {
      showLoadingDialog();

      Map<String, dynamic> data = {
        "status": "approved",
      };

      final response = await _assetsRepo.approveWorkflowTriggerRequest(
        clientId: clientId,
        approverId: approverId,
        data: data,
      );
      
      if (response["success"] == true) {
        ToastServices.success("Success", response["message"] ?? "Request approved successfully");

        _workflowTriggerResponseModel = null;
        expandedLevels.clear();

        update([assetsKey]);
        
        await getWorkflowTriggerData(
          clientId: clientId,
          triggerId: requestId,
        );

        update([assetsKey]);
        update();

        update([assetsKey]);
      } else {
        ToastServices.error("Error", response["message"] ?? "Failed to approve request");
      }
    } catch (e) {
      LoggerService.log("Error approving workflow request: $e");
      final displayMessage = e.toString().replaceAll("Exception:", "").trim();
      ToastServices.error("Error", displayMessage.isEmpty ? "Failed to approve request" : displayMessage);
    } finally {
      hideLoadingDialog();
    }
  }

  Future<void> rejectWorkflowRequest({
    required String clientId,
    required String approverId,
    required String requestId,
    required String reason,
  }) async {
    try {
      if (reason.trim().isEmpty) {
        ToastServices.error("Error", "Please provide a reason for rejection");
        return;
      }

      showLoadingDialog();

      Map<String, dynamic> data = {
        "status": "rejected",
        "reason": reason.trim(),
      };

      final response = await _assetsRepo.approveWorkflowTriggerRequest(
        clientId: clientId,
        approverId: approverId,
        data: data,
      );

      if (response["success"] == true) {
        ToastServices.success("Success", response["message"] ?? "Request rejected successfully");
        rejectReasonController.clear();

        _workflowTriggerResponseModel = null;
        expandedLevels.clear();
        update([assetsKey]);

        await getWorkflowTriggerData(
          clientId: clientId,
          triggerId: requestId,
        );

        update([assetsKey]);
        update();

        update([assetsKey]);
      } else {
        ToastServices.error("Error", response["message"] ?? "Failed to reject request");
      }
    } catch (e) {
      LoggerService.log("Error rejecting workflow request: $e");
      final displayMessage = e.toString().replaceAll("Exception:", "").trim();
      ToastServices.error("Error", displayMessage.isEmpty ? "Failed to reject request" : displayMessage);
    } finally {
      hideLoadingDialog();
    }
  }

  void showRejectDialog({
    required BuildContext context,
    required String clientId,
    required String approverId,
    required String requestId,
  }) {
    rejectReasonController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackgroundColor,
        title: Text(
          'Reject Request',
          style: AppTextStyle.mediumHeader.copyWith(
            color: AppColors.white,
            fontSize: 18,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Please provide a reason for rejection:',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.textGreyColor,
                fontSize: 14,
              ),
            ),
            16.height,
            TextField(
              controller: rejectReasonController,
              maxLines: 3,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
              ),
              decoration: InputDecoration(
                hintText: 'Enter rejection reason...',
                hintStyle: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor.withValues(alpha:0.5),
                ),
                filled: true,
                fillColor: AppColors.backgroundColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: AppColors.textGreyColor.withValues(alpha:0.3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: AppColors.textGreyColor.withValues(alpha:0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: AppColors.parentBgColor,
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.textGreyColor,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              rejectWorkflowRequest(
                clientId: clientId,
                approverId: approverId,
                requestId: requestId,
                reason: rejectReasonController.text,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xffef4444),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Reject',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // void onSearchChanged(String query) {
  //   searchQuery = query.toLowerCase();
  //   _applySearchFilter();
  // }

  void _applySearchFilter() {
    getFilteredAssetRequests();
  }

  // void clearSearch() {
  //   searchController.clear();
  //   searchQuery = '';
  //   getFilteredAssetRequests();
  // }

  @override
  void dispose() {
    rejectReasonController.dispose();
    searchController.dispose(); 
    super.dispose();
  }
 
}
