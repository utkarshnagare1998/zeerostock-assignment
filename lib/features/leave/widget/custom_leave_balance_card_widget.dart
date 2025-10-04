import 'package:flutter/material.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomLeaveBalanceCardWidget extends StatelessWidget {
  final String title;
  final double used;
  final double total;

  String _formatNumber(double value) {
  if (value % 1 == 0) {
    return value.toInt().toString(); 
  } else {
    return value.toStringAsFixed(1); 
  }
}


  const CustomLeaveBalanceCardWidget({
    super.key,
    required this.title,
    required this.used,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            "…….",
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
  mainAxisSize: MainAxisSize.max,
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
        color: AppColors.white,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    ),
  ],
),
        ],
      ),
    );
  }
}
