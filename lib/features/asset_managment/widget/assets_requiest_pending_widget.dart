import 'package:flutter/material.dart';
import 'package:get/instance_manager.dart';
import 'package:get/state_manager.dart';
import 'package:office_book_app/features/asset_managment/widget/assets_pending.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../controller/assets_requiest_controller.dart';
import 'asset_request_details_dialog.dart';
import '../model/assets_pending_requiest_model.dart' as pending;
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

class AssetRequestCard extends StatelessWidget {
  final AssetRequest request;
  final VoidCallback onApprove;
  final ValueChanged<String> onReject;
  final dynamic fullRequest;

  const AssetRequestCard({
    super.key,
    required this.request,
    required this.onApprove,
    required this.onReject,
    this.fullRequest,
  });

  @override
  Widget build(BuildContext context) {
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    final AssetsController assetController = Get.find<AssetsController>();
    final bool currentUserPendingApprover = _isCurrentUserPendingApprover(fullRequest);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 3,
      shadowColor: Colors.black12,
      color: AppColors.bottomBarBackColor,
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header: Member + Status
            Row(
              children: [
                Expanded(
                  child: Text(
                    request.memberName,
                    style: AppTextStyle.largeHeader.copyWith(
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color:
                          _getStatusColor(request.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color:_getStatusColor(request.status),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    request.status.toUpperCase(),
                    style:  AppTextStyle.largeHeader.copyWith(
                      fontSize: 11,
                      color: _getStatusColor(request.status),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            8.height,

            if (request.assetType.isNotEmpty)
              _buildInfoRow("Asset Type", request.assetType),
            if (request.assetType.isNotEmpty && request.quantity != null) 4.height,
            if (request.quantity != null)
              _buildInfoRow("Quantity", request.quantity.toString()),
            if (request.quantity != null && request.priority.isNotEmpty) 4.height,
            if (request.priority.isNotEmpty)
              _buildInfoRow("Priority", request.priority),
            if (request.priority.isNotEmpty && request.requestType != null && request.requestType!.isNotEmpty) 4.height,
            if (request.requestType != null && request.requestType!.isNotEmpty)
              _buildInfoRow("Request Type", request.requestType!),

            const SizedBox(height: 10),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GetBuilder<AssetsController>(
                  id: assetController.assetsKey,
                  builder: (controller) {
                    if (bottomNavController.hasPermissionAction(
                            'ASRT', 'reject') &&
                        currentUserPendingApprover) {
                      return OutlinedButton(
                        onPressed: () {
                          _showRejectDialog(context);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                    side: const BorderSide(color: AppColors.redColor, width: 1),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text("Reject",
                            style: AppTextStyle.largeHeader.copyWith(
                                fontSize: 12, color: AppColors.redColor)),
                      );
                    } else {
                      return const SizedBox.shrink();
                    }
                  },
                ),
                13.width,
                GetBuilder<AssetsController>(
                  id: assetController.assetsKey,
                  builder: (controller) {

                  if (bottomNavController.hasPermissionAction(
                          'ASRT', 'approve') &&
                      currentUserPendingApprover) {
                    return ElevatedButton(
                      onPressed: onApprove,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text("Approve",
                          style: AppTextStyle.largeHeader
                              .copyWith(fontSize: 12, color: AppColors.white)),
                    );
                  } else {
                    return const SizedBox.shrink();
                  }
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  bool _isCurrentUserPendingApprover(dynamic req) {
    if (req == null) {
      return false;
    }

    dynamic approvers;
    try {
      approvers = req.approvers;
    } catch (e) {
      return false;
    }

    if (approvers == null || (approvers is List && approvers.isEmpty)) {
      return false;
    }

    final storage = GetStorage();
    final String? currentUserId = storage.read(LocalStorageKeyStrings.loggedInUserId);
    if (currentUserId == null || currentUserId.isEmpty) {
      return false;
    }

    String requestStatus = '';
    try {
      requestStatus = (req.status ?? '').toString().toLowerCase();
    } catch (e) {
      return false;
    }
    
    final bool isRequestPending = requestStatus == 'pending' || 
                                   requestStatus == 'pending_approval' ||
                                   requestStatus.contains('pending');

    if (!isRequestPending) {
      return false;
    }

    try {
      if (approvers is List && approvers.isNotEmpty) {
        final approver = approvers.firstWhere(
          (a) {
            try {
              return (a.approverId ?? '').toString() == currentUserId;
            } catch (e) {
              return false;
            }
          },
        );

        String approverStatus = '';
        try {
          approverStatus = (approver.status ?? '').toString().toLowerCase();
        } catch (e) {
          return false;
        }
        
        return approverStatus.isEmpty || approverStatus == 'pending';
      }
    } catch (e) {
      return false;
    }
    
    return false;
  }
  void _showRejectDialog(BuildContext context) {
    final TextEditingController _remarksController = TextEditingController();
    final ValueNotifier<String?> errorText = ValueNotifier(null);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title:  Text(
          "Reject Request",
        style:  AppTextStyle.largeHeader.copyWith(color: AppColors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
            children:  [
                Text(
                  "Reason for Rejection",
                  style:
                      AppTextStyle.hintStyle.copyWith(color: AppColors.white),
                ),
              ],
            ),
            13.height,
            ValueListenableBuilder<String?>(
              valueListenable: errorText,
              builder: (context, error, _) {
                return TextField(
                  controller: _remarksController,
                style:  AppTextStyle.largeHeader.copyWith(
                    color: AppColors.white,
                  ),
                  decoration: InputDecoration(
                  hintStyle:   AppTextStyle.largeHeader.copyWith(color: AppColors.hintTextColor),
                    hintText: "Enter reason...",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Colors.grey,
                      ),
                    ),
                    errorText: error,
                  ),
                  maxLines: 3,
                );
              },
            ),
          ],
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                  onPressed: (){
                  Navigator.of(ctx).pop();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white, width: 1),
                    padding: const EdgeInsets.symmetric(horizontal: 27, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                  child:  Text("Cancle", style:  AppTextStyle.largeHeader.copyWith(color: AppColors.white)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.redColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 27, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  if (_remarksController.text.trim().isEmpty) {
                    errorText.value = "Reason are required!";
                    return;
                  }

                  errorText.value = null;
                  Navigator.of(ctx).pop();
                  onReject(_remarksController.text.trim());
                },
          child:  Text(
                  "Reject",
            style:  AppTextStyle.largeHeader.copyWith(color: AppColors.white),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildInfoRow(
      // IconData icon,
    String title, String value) {
    Color textColor = AppColors.textGreyColor;
    if (title.toLowerCase() == "priority") {
      if (value.toLowerCase() == "high") {
        textColor = Colors.red.shade400;
      } else if (value.toLowerCase() == "medium") {
        textColor = AppColors.blueColor;
      } else if (value.toLowerCase() == "low") {
        textColor = AppColors.yellowColor;
      } else if (value.toLowerCase() == "urgent") {
        textColor = Colors.orange.shade400;
      }
    }

    return Row(
      children: [
        Text(
          "$title: ",
          style: AppTextStyle.hintStyle.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 15,
            color: AppColors.white,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyle.largeNormalText
                .copyWith(fontSize: 14, color: textColor),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    final statusLower = status.toLowerCase();
    switch (statusLower) {
      case "approved":
        return Color(0xff4ade80);
      case "pending":
      case "pending_approval":
      case "pending approval":
        return Color(0xfffacc15);
      case "rejected":
        return Color(0xffef4444);
      case "allocated":
        return Color(0xff60a5fa);
      case "replaced":
        return Color(0xff22d3ee);
      case "in_progress":
      case "in progress":
        return Color(0xffc084fc);
      case "returned":
        return Color(0xff818cf8);
      case "disallocated":
        return Color(0xfffb923c);
      case "resolved":
        return Color(0xff22c55e);
      case "repaired":
        return Color(0xff2dd4bf);
      default:
        return Colors.grey.shade400;
    }
  }
}
