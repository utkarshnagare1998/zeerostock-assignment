import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/employee_pip_card_controller.dart';
import '../model/employee_pip_model.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../leave/repo/leave_repo.dart';
import 'package:office_book_app/utils/mic/office_book_webluncher.dart';


class PipCustomCard extends StatelessWidget {
  final Pip pip;
  final PipCardController cardController;

  PipCustomCard({
    super.key,
    required this.pip,
  }) : cardController = PipCardController(pip: pip);

  Widget _pairItem(String title, String value, {Color? valueColor}) {
    return Row(
      children: [
        Text(
          "$title: ",
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: valueColor ?? AppColors.parentBgColor,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _statusPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: AppTextStyle.smallNormalText.copyWith(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Future<void> _onViewAttachmentTap() async {
    try {
      if (pip.attachments.isEmpty) {
        ToastServices.error("Error", "No attachments available");
        return;
      }

      final firstAttachment = pip.attachments.first;
      String finalUrl = firstAttachment.presignedUrl;

      if (finalUrl.isEmpty) {
        final key = firstAttachment.key;
        if (key.isEmpty) {
          ToastServices.error("Error", "No attachments available");
          return;
        }

        final presignedUrl =
            await LeaveRepo().getPresignedUrl(leaveDocumentUrl: key);
        if (presignedUrl == null || presignedUrl.isEmpty) {
          ToastServices.error("Error", "Unable to load attachment");
          return;
        }
        finalUrl = presignedUrl;
      }

      await launchWebUrl(finalUrl);
    } catch (_) {
      ToastServices.error("Error", "Failed to open attachment");
    }
  }

  Widget _detailItem(
    String title,
    String value, {
    VoidCallback? onTap,
    bool isExpanded = false,
  }) {
    final displayValue = value.isNotEmpty ? value : "-";

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "$title: ",
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.textGreyColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            Expanded(
              child: Text(
                displayValue,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: isExpanded ? null : 1,
                overflow: isExpanded ? null : TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PipCardController>(
      id: cardController.assetWidgetKey,
      init: cardController,
      builder: (controller) {
        final statusColor = controller.getStatusColor();
        final statusText = controller.statusText;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [              Row(
                children: [
                  Expanded(
                    child: _pairItem(
                      "Start",
                      controller.formatDate(pip.startDate),
                      valueColor: AppColors.white,
                    ),
                  ),
                  8.width,
                  Expanded(
                    child: _pairItem(
                      "End",
                      controller.formatDate(pip.endDate),
                      valueColor: AppColors.white,
                    ),
                  ),
                ],
              ),
              8.height,
              Row(
                children: [
                  Expanded(
                    child: _pairItem(
                      "Duration",
                      controller.formatDuration(pip.pipDurationDays),
                      valueColor: AppColors.white,
                    ),
                  ),
                ],
              ),
              8.height,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _detailItem(
                    "Reason",
                    pip.reason,
                    onTap: controller.reasonFun,
                    isExpanded: controller.isreason,
                  ),
                  10.width,
                  _detailItem(
                    "Plan",
                    pip.improvementPlan,
                    onTap: controller.planFun,
                    isExpanded: controller.isplan,
                  ),
                ],
              ),
              10.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _statusPill(statusText, statusColor),
                  100.width,
                  if (pip.attachments.isNotEmpty)
                    ElevatedButton(
                      onPressed: () async {
                        await _onViewAttachmentTap();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.parentBgColor,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        minimumSize: Size.zero,
                        elevation: 0,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        "View",
                        style: AppTextStyle.largeHeader.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  10.width,
                  InkWell(
                    onTap: () => LocalStorageKeyStrings
                        .appNavKey.currentContext
                        ?.push(AppRoutes.employeePipTaskScreen, extra: pip),
                    borderRadius: BorderRadius.circular(8),
                    child: Text(
                      "Tasks",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.parentBgColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              10.height,
            ],
          ),
        );
      },
    );
  }
}
