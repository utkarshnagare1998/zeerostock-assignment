import 'package:flutter/material.dart';
import 'package:get/instance_manager.dart';
import 'package:get/route_manager.dart';
import 'package:get/state_manager.dart';
import 'package:office_book_app/features/asset_managment/widget/assets_pending.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../controller/asset_management_controller.dart';
import '../controller/assets_requiest_controller.dart';
import 'asset_request_details_dialog.dart';
import '../model/assets_pending_requiest_model.dart' as pending;
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

class AssetRequestCard extends StatelessWidget {
  final AssetRequest request;
  final VoidCallback onApprove;
  final ValueChanged<String> onReject;
  final pending.Request? fullRequest;

  const AssetRequestCard({
    Key? key,
    required this.request,
    required this.onApprove,
    required this.onReject,
    this.fullRequest,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    final AssetsController assetController = Get.find<AssetsController>();
    final bool currentUserPendingApprover = _isCurrentUserPendingApprover(fullRequest);
    return InkWell(
      onTap: () {
        if (fullRequest != null) {
          AssetRequestDetailsDialog.showForPending(context, fullRequest!);
        } else {
          // Fallback minimal mapping
          AssetRequestDetailsDialog.showForPending(
            context,
            pending.Request(
              assetRequestId: request.id,
              status: request.status,
              priority: request.priority,
              requestType: '-',
              description: '-',
              user: pending.User(firstName: request.memberName, lastName: ''),
              assetCategory: pending.AssetCategory(name: request.assetType),
              approvers: [],
              createdAt: null,
            ),
          );
        }
      },
      child: Card(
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
                      color: AppColors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            8.height,

            // Asset Info
            _buildInfoRow(
               "Asset", request.assetType),
            4.height,
            _buildInfoRow(
              "Priority", request.priority),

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
    ));
  }

  bool _isCurrentUserPendingApprover(pending.Request? req) {
    if (req == null || req.approvers == null || req.approvers!.isEmpty) {
      return false;
    }

    final storage = GetStorage();
    final String? currentUserId = storage.read(LocalStorageKeyStrings.loggedInUserId);
    if (currentUserId == null || currentUserId.isEmpty) {
      return false;
    }

    final approver = req.approvers!.firstWhere(
      (a) => (a.approverId ?? '') == currentUserId,
      orElse: () => pending.Approver(),
    );

    final String status = (approver.status ?? '').toLowerCase();
    return status.isEmpty || status == 'pending';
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
    switch (status.toLowerCase()) {
      case "approved":
        return Colors.green.shade400;
      case "pending":
        return Colors.orange.shade400;
      case "rejected":
        return Colors.red.shade400;
      default:
        return Colors.grey.shade400;
    }
  }
}
