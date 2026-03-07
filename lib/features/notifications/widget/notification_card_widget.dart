import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/enum_constant.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';

class NotificationCard extends StatelessWidget {
  final NotificationType? notificationType;
  final Color? bgColor;
  final Color? placeholderBgColor;
  final Color? borderColor;
  final VoidCallback? clockIn;
  final VoidCallback? ignore;

  const NotificationCard({
    super.key,
    this.bgColor,
    this.clockIn,
    this.ignore,
    this.notificationType,
    this.borderColor,
    this.placeholderBgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor ?? Colors.transparent),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIcon(),
          20.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTitle(),
                10.height,
                _buildDescription(),
                10.height,
                (clockIn != null && ignore != null)
                    ? _buildActions()
                    : _buildDate(),
              ],
            ),
          ),
          _buildTime(),
        ],
      ),
    );
  }

  Widget _buildIcon() {
    final icon = (notificationType == NotificationType.missed)
        ? AppImages.notificationIcon
        : AppImages.notificationShift;

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: placeholderBgColor?.withValues(alpha:0.1),
        shape: BoxShape.circle,
      ),
      child: SvgPicture.asset(
        icon,
        colorFilter: ColorFilter.mode(
          placeholderBgColor ?? AppColors.redColorDark,
          BlendMode.srcIn,
        ),
        height: 30,
        width: 30,
      ),
    );
  }

  Widget _buildTitle() {
    return Text('Missed Clock-In',
        style: AppTextStyle.mediumHeader.copyWith(color: AppColors.white));
  }

  Widget _buildDescription() {
    return Text(
      'Ray Charles has reviewed your shift application. Await further updates.', // Consider making this dynamic if needed
      style: AppTextStyle.mediumNormalText.copyWith(
        color: AppColors.textGreyColor,
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: PrimaryOutlinedButton(
            padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
            fontSize: 14,
            label: 'Ignore',
            onPressed: ignore,
            borderColor: AppColors.redColorDark,
            textColor: AppColors.redColorDark,
          ),
        ),
        20.width,
        Expanded(
          child: PrimaryElevatedButton(
            label: 'Clock In',
            fontSize: 14,
            padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
            onPressed: clockIn,
            buttonColor: AppColors.parentBgColor,
            textColor: AppColors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildDate() {
    return Row(
      children: [
        SvgPicture.asset(
          AppImages.calendarIcon,
          colorFilter: const ColorFilter.mode(
            AppColors.parentBgColor,
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '12/12/2024',
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.parentBgColor,
          ),
        ),
      ],
    );
  }

  Widget _buildTime() {
    return Text(
      '1m ago',
      style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.white),
    );
  }
}
