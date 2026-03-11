import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/profile/controller/resignation_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';

import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';

class ResignationRequestsList extends StatelessWidget {
  const ResignationRequestsList({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ResignationController>();
    controller.getResignationConfiguration();
    controller.getResignationRequests();

    final bottomNavBarController = Get.find<BottomNavBarController>();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Resignation Requests",
                style: AppTextStyle.largeHeader.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              4.height,
              GetBuilder<ResignationController>(
                id: 'resignation_list',
                builder: (ctrl) => Text(
                  "${ctrl.resignationRequests.length} Total Requests",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ),
              20.height,
              Expanded(
                child: GetBuilder<ResignationController>(
                  id: 'resignation_list',
                  builder: (ctrl) {
                    if (ctrl.isLoadingRequests) {
                      return const Center(child: CircularProgressIndicator(color: AppColors.parentBgColor,));
                    }
                    if (ctrl.resignationRequests.isEmpty) {
                      return const   Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                           
                            DataNotFoundButtonWidget(title:  "No resignation requests found",des: '',buttonActive: false,),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      itemCount: ctrl.resignationRequests.length,
                      itemBuilder: (context, index) {
                        final item = ctrl.resignationRequests[index];
                        final status = item.status.trim().toLowerCase();

                        final isPending = status == 'pending';
                        final isApproved = status == 'approved';
                        final isRejected = status == 'rejected';
                        final isRevoked = status == 'revoked';


                        final bool canRevoke = bottomNavBarController
                            .hasPermissionAction('RK', 'create');
                        final bool canDownload = bottomNavBarController
                            .hasPermissionAction('DL', 'create');

                            final showRevokeButton = (canRevoke || (item.allowedRevoke ?? false)) && 
                                !isRejected &&
                                !isRevoked;
                        final showViewDownload = isApproved;
                            final anyActionVisible = showViewDownload || showRevokeButton;       

                        Color statusColor;
                        if (isApproved) {
                          statusColor = Colors.green;
                        } else if (isRejected) {
                          statusColor = Colors.red;
                        } else if (isPending) {
                          statusColor = AppColors.yellowColor;
                        } else if (isRevoked) {
                          statusColor = const Color(0xfff07f43);
                        } else {
                          statusColor = Colors.grey;
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackgroundColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: statusColor.withValues(alpha:0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha:0.1),
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(12)),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.end,
                                  children: [
                                    
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color:statusColor.withValues(alpha:0.1),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color:statusColor,
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        item.status.toUpperCase(),
                                        style: AppTextStyle.mediumNormalText
                                            .copyWith(
                                          color: statusColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.calendar_today_outlined,
                                            "Resignation Date",
                                            DateFormat('dd/MM/yyyy')
                                                .format(item.resignationDate),
                                          ),
                                        ),
                                        12.width,
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.calendar_today_outlined,
                                            "Last Working Date",
                                            DateFormat('dd/MM/yyyy')
                                                .format(item.lastWorkingDate),
                                          ),
                                        ),
                                      ],
                                    ),
                                    16.height,
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.description_outlined,
                                            "Reason",
                                            item.resignationReason,
                                            maxLines: 2,
                                          ),
                                        ),
                                        12.width,
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.timer_outlined,
                                            "Notice Period",
                                         (item.noticePeriodDays == null || item.noticePeriodDays == 0)
                                                ? "-"
                                                : "${item.noticePeriodDays} Days",
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (anyActionVisible)
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                        color: AppColors.divideColor
                                            .withValues(alpha:0.3),
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      if (showViewDownload) ...[
                                        _buildActionButton(
                                          Icons.remove_red_eye_outlined,
                                          "View",
                                          () => controller.viewResignationLetter(
                                                  context, item.id),
                                        ),
                                        8.width,
                                        if (canDownload) ...[
                                          _buildActionButton(
                                            Icons.download_rounded,
                                            "Download",
                                         () => controller.downloadResignationLetter(
                                              item.id,
                                            ),
                                          ),
                                        ],
                                      ],
                                      8.width,
                                      if (showRevokeButton) ...[
                                        if (showViewDownload) 12.width,
                                        _buildActionButton(
                                          Icons.update,
                                          "Revoke",
                                          () => controller
                                              .showRevokeConfirmationDialog(
                                                  context, item),
                                          horizontalPadding: 10,
                                          verticalPadding: 6,
                                          iconSize: 16,
                                          fontSize: 12,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


Widget _buildInfoRow(
  IconData icon,
  String label,
  String value, {
  int maxLines = 1,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Icon(
        icon,
        color: AppColors.textGreyColor,
        size: 18,
      ),
      8.width,
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: Colors.grey,
                fontSize: 11,
              ),
            ),
            2.height,
            Text(
              value,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: Colors.white,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
Widget _buildActionSection(
  BuildContext context,
  ResignationController controller,
  item,
  bool showViewDownload,
  bool showRevoke,
) {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.backgroundColor.withValues(alpha:0.3),
        borderRadius:
            const BorderRadius.vertical(bottom: Radius.circular(12)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (showViewDownload) ...[
          _buildActionButton(
            Icons.remove_red_eye_outlined,
            "View",
            () => controller.viewResignationLetter(context, item.id),
          ),
          12.width,
          _buildActionButton(
            Icons.download_rounded,
            "Download",
            () => controller.downloadResignationLetter(item.id),
          ),
        ],
        if (showRevoke) ...[
          12.width,
          ElevatedButton(
            onPressed: () =>
                controller.showRevokeConfirmationDialog(context, item),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.redColorDark.withValues(alpha:0.1),
              side: const BorderSide(color: AppColors.redColorDark),
              elevation: 0,
            ),
            child: Text(
              'Revoke',
              style: AppTextStyle.smallNormalText.copyWith(
                color: AppColors.redColorDark,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

Widget _buildActionButton(
  IconData icon,
  String label,
  VoidCallback onTap, {
  double horizontalPadding = 12,
  double verticalPadding = 12,
  double iconSize = 20,
  double fontSize = 14,
}) {
  return Container(
    decoration: BoxDecoration(
      color: AppColors.greenColor,
      borderRadius: BorderRadius.circular(14),
    ),
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
          
            6.width,
            Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ),
  );
  
}
