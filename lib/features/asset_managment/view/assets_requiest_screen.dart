import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/pagination/pagination_widget.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/add_allocation_controller.dart';
import '../controller/assets_requiest_controller.dart';
import '../controller/new_assets_controller.dart';
import '../model/asset_request_details_model.dart';
import '../widget/all_requiest_card.dart';
import '../widget/allocated_asset_card.dart';
import '../widget/asset_draggable_filter_fad.dart';
import '../widget/assets_alloketed.dart';
import '../widget/assets_requiest_pending_widget.dart';
import '../widget/assets_pending.dart';

class AssetRequestScreen extends StatefulWidget with BackNavigationHandler {
  const AssetRequestScreen({super.key});

  @override
  State<AssetRequestScreen> createState() => _AssetRequestScreenState();
}

class _AssetRequestScreenState extends State<AssetRequestScreen> {
  final AssetsController controller = Get.put(AssetsController());
  final AddAllocationController addAllocationController =
      Get.find<AddAllocationController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getSelectedStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    return GetBuilder<AssetsController>(
      id:controller.assetsKey,
      builder: (controller) {
        return PopScope(
          canPop: false,
          onPopInvoked: (bool didPop) async {
            if (didPop) return;
            bool shouldExit = await widget.handleBackPress(context);
            if (shouldExit && context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: Stack(
              children: [
                Column(
                  children: [
                    const BackgroundImageWidget(
                      mobileHeightFactor: 0.25,
                      webHeight: 0.2,
                      imagePath: AppImages.dashboardScreenBgImage,
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: 20,
                          left: 20,
                          right: 20,
                          bottom: bottomPadding > 0 ? bottomPadding : 16,
                        ),
                        child: RefreshIndicator.adaptive(
                          backgroundColor: AppColors.cardBackgroundColor,
                          color: AppColors.parentBgColor,
                          onRefresh: () async {
                            await controller.getFilteredAssetRequests();
                          },
                          child: _buildUnifiedContent(controller),
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HcNormalAppbarWidget(title: 'Assets Request'),
                        20.height,
                        Text(
                          "REQUESTS",
                          style: AppTextStyle.mediumHeader.copyWith(
                            fontSize: 15,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AssetDraggableFilterFab(
                  onTap: () => _openFilterBottomSheet(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildUnifiedContent(AssetsController controller) {
    if (controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.parentBgColor,
        ),
      );
    }

    List<dynamic> requests = [];
    
    if (controller.selectedStatus == 'pending') {
      requests = controller.assetsPendingRequiersResponseModel?.requests ?? [];
    } else if (controller.selectedStatus == 'approved') {
      requests = controller.assetsApprovedRequiersResponseModel?.requests ?? [];
    } else {
      requests = controller.getAllRequiersResponseModel?.requests ?? [];
    }

    if (requests.isEmpty) {
      return SingleChildScrollView(
        child: DataNotFoundButtonWidget(
          title: "No ${_getStatusLabel(controller.selectedStatus)} Found",
          buttonActive: false,
        ),
      );
    }

    return ListView.builder(
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        final statusString = _getStatusAsString(request.status);
        final status = statusString.toLowerCase();

        return _buildRequestCard(controller, request, index, status);
      },
    );
  }

  Widget _buildRequestCard(
    AssetsController controller,
    dynamic request,
    int index,
    String status,
  ) {
    switch (status) {
      case 'pending':
        return _buildPendingCard(controller, request, index);

      case 'approved':
        return _buildApprovedCard(controller, request, index);

      default:
        return _buildGenericCard(request);
    }
  }

  Widget _buildPendingCard(
    AssetsController controller,
    dynamic request,
    int index,
  ) {
    final AssetRequest assetRequest = AssetRequest(
      id: request.assetRequestId ?? '',
      approverId: (request.approvers != null && request.approvers!.isNotEmpty)
          ? (request.approvers!.first.id ?? '')
          : '',
      memberName: "${_getFirstNameAsString(request.user?.firstName ?? '')} ${_getLastNameAsString(request.user?.lastName ?? '')}".trim(),
      assetType: request.assetCategory?.name ?? '',
      status: _getStatusAsString(request.status),
      priority: _getPriorityAsString(request.priority),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.push(
          AppRoutes.assetRequestDetailWithTabsScreen,
          extra: {
            'requestId': request.assetRequestId ?? '',
            'request': request.clientId ?? '',
          },
        );
      },
      child: AssetRequestCard(
        onApprove: () async {
          String? approverEntryId = _getApproverEntryId(request);

          await controller.approvedRequiest(
            requiestId: request.assetRequestId ?? '',
            approvedId: approverEntryId ?? request.approvers?.first.id?.toString(),
            status: "approved",
          );
        },
        onReject: (value) async {
          String? approverEntryId = _getApproverEntryId(request);

          await controller.approvedRequiest(
            requiestId: request.assetRequestId ?? '',
            approvedId: approverEntryId ?? request.approvers?.first.id?.toString(),
            status: "rejected",
            remarks: value,
          );
        },
        request: assetRequest,
        fullRequest: request,
      ),
    );
  }

  Widget _buildApprovedCard(
    AssetsController controller,
    dynamic request,
    int index,
  ) {
    AllocatedAsset? allocatedAsset;

    try {
      allocatedAsset = controller.allocatedAssets.firstWhere(
        (asset) => asset.assetRequestId == (request.assetRequestId ?? ''),
      );
    } catch (e) {
      allocatedAsset = AllocatedAsset(
        memberName: [
          _getFirstNameAsString(request.user?.firstName),
          _getLastNameAsString(request.user?.lastName)
        ].where((e) => e.isNotEmpty).join(' '),
        assetType: () {
          try {
            if (request.items != null && request.items.isNotEmpty) {
              final category = request.items.first.assetCategory;
              if (category != null) {
                final nameObj = category.name;
                if (nameObj != null) {
                  return (nameObj is String)
                      ? nameObj
                      : nameObj.toString();
                }
              }
            }
          } catch (e) {}
          return '-';
        }(),
        status: _getStatusAsString(request.status),
        priority: _getPriorityAsString(request.priority),
        assetRequestId: request.assetRequestId ?? '',
        id: (request.items != null && request.items.isNotEmpty && request.items.first.assetCategory != null)
            ? (request.items.first.assetCategory.assetCategoryId ?? '')
            : '',
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        
        context.push(
          AppRoutes.assetRequestDetailWithTabsScreen,
          extra: {
            'requestId': request.assetRequestId ?? '',
            'request': request.clientId ?? '',
          },
        );
      },
      child: AllocatedAssetCard(
        asset: allocatedAsset,
        onTap: null, 
        onAllocate: () async {
          LocalStorageKeyStrings.appNavKey.currentContext!
              .push(AppRoutes.addAllocationScreen, extra: {
            'memberName': allocatedAsset?.memberName ?? '',
            'assetType': allocatedAsset?.assetType ?? '',
            'assetRequestId': allocatedAsset?.assetRequestId ?? '',
          });
        },
      ),
    );
  }

  Widget _buildGenericCard(dynamic request) {
    String getAssetTypeName() {
      try {
        if (request.items != null && request.items.isNotEmpty && request.items.first.assetCategory != null) {
          final category = request.items.first.assetCategory;
          final nameObj = category.name;
          String assetName = '';
          
          if (nameObj == null) {
            assetName = '-';
          } else if (nameObj is String) {
            assetName = nameObj;
          } else {
            switch (nameObj.toString()) {
              case 'Name.LAPTOP':
                assetName = 'Laptop';
                break;
              case 'Name.CHAIR':
                assetName = 'Chair';
                break;
              case 'Name.CHARGER':
                assetName = 'Charger';
                break;
              case 'Name.REMOTE':
                assetName = 'Remote';
                break;
              default:
                assetName = nameObj.toString();
            }
          }
          
          if (category.subType != null && category.subType!.isNotEmpty) {
            assetName = '$assetName - ${category.subType!.toUpperCase()}';
          }
          
          return assetName;
        }
      } catch (e) {
        print('Error getting asset type: $e');
      }
      return '-';
    }

    final asset = GetAllocatedAsset(
      memberName: "${_getFirstNameAsString(request.user?.firstName)} ${_getLastNameAsString(request.user?.lastName)}".trim(),
      assetType: getAssetTypeName(),
      status: _getStatusAsString(request.status),
      priority: _getPriorityAsString(request.priority),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.push(
          AppRoutes.assetRequestDetailWithTabsScreen,
          extra: {
            'requestId': request.assetRequestId ?? '',
            'request': request.clientId ?? '',
          },
        );
      },
      child: GetAllAssetCard(
        asset: asset,
        fullRequest: request,
      ),
    );
  }

  String _getStatusAsString(dynamic status) {
    if (status == null) return '';
    
    if (status is String) {
      return status;
    }
    return status.toString();
  }

  String _getPriorityAsString(dynamic priority) {
    if (priority == null) return '';
    
    if (priority is String) {
      return priority;
    }

    return priority.toString();
  }

  String _getRequestTypeAsString(dynamic requestType) {
    if (requestType == null) return 'new';
    
    if (requestType is String) {
      return requestType;
    }

    return requestType.toString();
  }

  String _getFirstNameAsString(dynamic firstName) {
    if (firstName == null) return '';
    
    if (firstName is String) {
      return firstName;
    }
    
    return firstName.toString();
  }

  String _getLastNameAsString(dynamic lastName) {
    if (lastName == null) return '';
    
    if (lastName is String) {
      return lastName;
    }
    return lastName.toString();
  }

  String? _getApproverEntryId(dynamic request) {
    try {
      final storage = GetStorage();
      final String? currentUserId =
          storage.read(LocalStorageKeyStrings.loggedInUserId);

      if (currentUserId != null && request.approvers != null) {
        final match = request.approvers!.firstWhere(
          (a) => (a.approverId ?? '') == currentUserId,
        );
        return match.id;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  void _openFilterBottomSheet(BuildContext context) {
    final List<Map<String, dynamic>> statuses = [
      {
        'value': 'all',
        'label': 'All Requests',
        'icon': Icons.list_alt_rounded,
        'color': Colors.blue,
      },
      {
        'value': 'pending_approval',
        'label': 'Pending Approval',
        'icon': Icons.schedule_rounded,
        'color': Colors.orange,
      },
      {
        'value': 'replaced',
        'label': 'Replaced',
        'icon': Icons.autorenew_rounded,
        'color': Colors.purple,
      },
      {
        'value': 'approved',
        'label': 'Approved',
        'icon': Icons.check_circle_rounded,
        'color': Colors.green,
      },
      {
        'value': 'rejected',
        'label': 'Rejected',
        'icon': Icons.cancel_rounded,
        'color': Colors.red,
      },
      {
        'value': 'in_progress',
        'label': 'In Progress',
        'icon': Icons.hourglass_empty_rounded,
        'color': Colors.amber,
      },
      {
        'value': 'resolved',
        'label': 'Resolved',
        'icon': Icons.task_alt_rounded,
        'color': Colors.teal,
      },
      {
        'value': 'repaired',
        'label': 'Repaired',
        'icon': Icons.build_rounded,
        'color': Colors.cyan,
      },
      {
        'value': 'allocated',
        'label': 'Allocated',
        'icon': Icons.assignment_turned_in_rounded,
        'color': Colors.indigo,
      },
      {
        'value': 'disallocated',
        'label': 'Disallocated',
        'icon': Icons.assignment_return_rounded,
        'color': Colors.brown,
      },
      {
        'value': 'returned',
        'label': 'Returned',
        'icon': Icons.keyboard_return_rounded,
        'color': Colors.blueGrey,
      },
    ];

    String currentStatus = controller.selectedStatus;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        String tempSelection = currentStatus;
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              decoration: BoxDecoration(
                color: AppColors.cardBackgroundColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 8,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.parentBgColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.filter_list_rounded,
                              color: AppColors.parentBgColor,
                              size: 24,
                            ),
                          ),
                          12.width,
                          Text(
                            'Filter Requests',
                            style: AppTextStyle.mediumHeader.copyWith(
                              color: AppColors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      20.height,
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.5,
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: statuses.length,
                          itemBuilder: (context, i) {
                            final statusData = statuses[i];
                            final statusValue = statusData['value'] as String;
                            final selected = tempSelection == statusValue;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    setState(() => tempSelection = statusValue);
                                  },
                                  borderRadius: BorderRadius.circular(16),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.parentBgColor
                                              .withOpacity(0.15)
                                          : Colors.white.withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.parentBgColor
                                            : Colors.white.withOpacity(0.1),
                                        width: selected ? 2 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: (statusData['color']
                                                    as Color)
                                                    .withOpacity(0.15),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Icon(
                                            statusData['icon'] as IconData,
                                            color: statusData['color'] as Color,
                                            size: 22,
                                          ),
                                        ),
                                        16.width,
                                        Expanded(
                                          child: Text(
                                            statusData['label'] as String,
                                            style: AppTextStyle.mediumNormalText
                                                .copyWith(
                                              color: AppColors.white,
                                              fontSize: 15,
                                              fontWeight: selected
                                                  ? FontWeight.w600
                                                  : FontWeight.normal,
                                            ),
                                          ),
                                        ),
                                        AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 200),
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: selected
                                                ? AppColors.parentBgColor
                                                : Colors.transparent,
                                            border: Border.all(
                                              color: selected
                                                  ? AppColors.parentBgColor
                                                  : Colors.white
                                                      .withOpacity(0.4),
                                              width: 2,
                                            ),
                                          ),
                                          child: selected
                                              ? const Icon(
                                                  Icons.check,
                                                  color: Colors.white,
                                                  size: 16,
                                                )
                                              : null,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      20.height,
                      SizedBox(
                        width: double.infinity,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.parentBgColor,
                                AppColors.parentBgColor.withOpacity(0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.parentBgColor.withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            onPressed: () async {
                              controller.setSelectedStatus(tempSelection);
                              await controller.getFilteredAssetRequests();
                              if (context.mounted) Navigator.of(context).pop();
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                8.width,
                                Text(
                                  'Apply Filter',
                                  style:
                                      AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Pending Requests';
      case 'approved':
        return 'Approved Requests';
      case 'rejected':
        return 'Rejected Requests';
      case 'in progress':
        return 'In Progress Requests';
      case 'resolved':
        return 'Resolved Requests';
      case 'allocated':
        return 'Allocated Requests';
      case 'all':
      default:
        return 'Requests';
    }
  }
}