import 'package:flutter/material.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomInOutRowHistoryWidget extends StatelessWidget {
  final String title;
  final String location;
  final String buttonText;
  final Color buttonColor;
  final Function() onTap;
  final bool showAdjustmentIcon;
  final VoidCallback? onAdjustmentTap;

  const CustomInOutRowHistoryWidget({
    super.key,
    required this.title,
    required this.location,
    required this.buttonText,
    required this.buttonColor,
    required this.onTap,
    this.showAdjustmentIcon = false,
    this.onAdjustmentTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
            title,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: buttonColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
          SizedBox(
            width: 85,
            child: Row(
                 mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                  buttonText,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: buttonColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                    5.width,
                if (showAdjustmentIcon) ...[
                    InkWell(
                      onTap: onAdjustmentTap,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: AppColors.parentBgColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add,
                          color: AppColors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
          )],
          ),
          if (location.isNotEmpty) ...[
            4.height,
            Text(
              location,
              style: AppTextStyle.smallNormalText.copyWith(
                color: AppColors.textGreyColor,
                fontSize: 14, 
              ),
            ),
          ],
        ],
      ),
    );
  }
}