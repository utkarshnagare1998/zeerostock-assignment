import 'package:flutter/material.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomLeaveBalanceCardWidget extends StatelessWidget {
  final String title;
  final double used;
  final double total;
  final bool isExpanded;
  final VoidCallback onTap;
  final double? width;

  const CustomLeaveBalanceCardWidget({
    super.key,
    required this.title,
    required this.used,
    required this.total,
    this.isExpanded = false,
    required this.onTap,
    this.width,
  });

  String _formatNumber(double value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    } else {
      return value.toStringAsFixed(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width ?? 90,
        height: 90,
        margin: width == null ? const EdgeInsets.only(right: 10) : null,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.bottomBarBackColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              maxLines: isExpanded ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            5.height,
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "${_formatNumber(used)} / ",
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: used > total ? AppColors.redColor : AppColors.greenColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    _formatNumber(total),
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.greenColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
