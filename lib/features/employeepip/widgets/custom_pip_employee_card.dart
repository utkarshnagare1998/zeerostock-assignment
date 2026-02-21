import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/employee_pip_card_controller.dart';
import '../model/employee_pip_model.dart';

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

  Widget _pill(String text, Color color) {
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
            children: [
              Row(
                children: [
                  const Spacer(),
                  _pill(statusText, statusColor),
                ],
              ),
              12.height,
              Row(
                children: [
                  Expanded(
                    child: _pairItem(
                      "Date",
                      controller.formatTopDate(pip.startDate),
                      valueColor: AppColors.white,
                    ),
                  ),
                  8.width,
                  Expanded(
                    child: _pairItem(
                      "Start",
                      controller.formatDate(pip.startDate),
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
            ],
          ),
        );
      },
    );
  }
}
