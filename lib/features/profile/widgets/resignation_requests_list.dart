import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/profile/controller/resignation_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../view/resignation_request_details_screen.dart';

class ResignationRequestsList extends StatelessWidget {
  const ResignationRequestsList({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ResignationController>();
    controller.getResignationRequests();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardBackgroundColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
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
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: GetBuilder<ResignationController>(
                id: 'resignation_list',
                builder: (ctrl) {
                  if (ctrl.isLoadingRequests) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (ctrl.resignationRequests.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inbox_outlined,
                              size: 64, color: Colors.grey.shade700),
                          16.height,
                          Text(
                            "No resignation requests found",
                            style: AppTextStyle.mediumNormalText
                                .copyWith(color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: ctrl.resignationRequests.length,
                    itemBuilder: (context, index) {
                      final item = ctrl.resignationRequests[index];
                      final isPending = item.status.toLowerCase() == 'pending';
                      final status = item.status.trim().toLowerCase();
                      final showActions =
                          status == 'approved' || status == 'rejected';

                      return InkWell(
                        onTap: () {
                          if (item.id != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ResignationRequestDetailsScreen(
                                  resignationRequestId: item.id!,
                                ),
                              ),
                            );
                          }
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackgroundColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isPending
                                  ? AppColors.yellowColor.withOpacity(0.3)
                                  : AppColors.divideColor,
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.backgroundColor
                                      .withOpacity(0.5),
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(12)),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 24,
                                      backgroundColor: AppColors.redColorDark
                                          .withOpacity(0.2),
                                      child: Text(
                                        "${item.user.firstName?[0] ?? ''}${item.user.lastName?[0] ?? ''}",
                                        style: AppTextStyle.mediumNormalText
                                            .copyWith(
                                          color: AppColors.redColorDark,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    12.width,
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "${item.user.firstName ?? ''} ${item.user.lastName ?? ''}",
                                            style: AppTextStyle.mediumNormalText
                                                .copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: isPending
                                            ? AppColors.yellowColor
                                                .withOpacity(0.2)
                                            : Colors.green.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: isPending
                                              ? AppColors.yellowColor
                                              : Colors.green,
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        item.status ?? 'Pending',
                                        style: AppTextStyle.mediumNormalText
                                            .copyWith(
                                          color: isPending
                                              ? AppColors.yellowColor
                                              : Colors.green,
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
                                            controller.formatDate(
                                                item.resignationDate),
                                          ),
                                        ),
                                        12.width,
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.event_outlined,
                                            "Last Working Date",
                                            controller.formatDate(
                                                item.lastWorkingDate),
                                          ),
                                        ),
                                      ],
                                    ),
                                    12.height,
                                    _buildInfoRow(
                                      Icons.description_outlined,
                                      "Reason",
                                      item.resignationReason ?? 'Not specified',
                                      maxLines: 2,
                                    ),
                                  ],
                                ),
                              ),
                              if (showActions) ...[
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.backgroundColor
                                        .withOpacity(0.3),
                                    borderRadius: const BorderRadius.vertical(
                                      bottom: Radius.circular(12),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      _buildActionButton(
                                        Icons.remove_red_eye_outlined,
                                        "View",
                                        () async {
                                          if (item.id != null) {
                                            await controller
                                                .viewResignationLetter(
                                                    context, item.id!);
                                          }
                                        },
                                        isEnabled: true,
                                      ),
                                      12.width,
                                      _buildActionButton(
                                        Icons.download_rounded,
                                        "Download",
                                        () async {
                                          if (item.id != null) {
                                            await controller
                                                .downloadResignationLetter(
                                                    item.id!);
                                          }
                                        },
                                        isEnabled: true,
                                      ),
                                      12.width,
                                      ElevatedButton(
                                        onPressed: () {
                                          controller
                                              .showRevokeConfirmationDialog(
                                                  context, item);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors
                                              .redColorDark
                                              .withOpacity(0.1),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 8),
                                          side: BorderSide(
                                              color: AppColors.redColorDark),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                        ),
                                        child: Text(
                                          'Revoke',
                                          style: AppTextStyle.smallNormalText
                                              .copyWith(
                                            color: AppColors.redColorDark,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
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
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value,
      {int maxLines = 1}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.redColorDark, size: 18),
        8.width,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.white,
                  fontSize: 13,
                ),
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    IconData icon,
    String label,
    VoidCallback? onTap, {
    bool isEnabled = true,
  }) {
    return InkWell(
      onTap: isEnabled ? onTap : null,
      child: Opacity(
        opacity: isEnabled ? 1.0 : 0.5,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isEnabled
                  ? AppColors.divideColor
                  : AppColors.divideColor.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isEnabled
                    ? AppColors.parentBgColor
                    : Colors.grey.withOpacity(0.5),
                size: 16,
              ),
              6.width,
              Text(
                label,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: isEnabled
                      ? AppColors.parentBgColor
                      : Colors.grey.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
