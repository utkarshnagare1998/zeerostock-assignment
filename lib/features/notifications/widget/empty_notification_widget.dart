import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';

class EmptyNotificationWidget extends StatelessWidget {
  const EmptyNotificationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(
          AppImages.notificationEmptyImage,
          colorFilter: const ColorFilter.mode(
            AppColors.parentBgColor, 
            BlendMode.srcIn,
          ),
        ),
        Text(
          "You Have No New Notifications 🔔 ",
          textAlign: TextAlign.center,
          style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.white),
        ),
        20.height,
        Text(
          "You're all caught up! We'll notify you when there's something new.",
          textAlign: TextAlign.center,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
          ),
        ),
      ],
    );
  }
}