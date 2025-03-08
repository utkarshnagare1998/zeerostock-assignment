import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart'; // For SVG icons
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../../constants/app_colors.dart';

class PrimaryElevatedButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color? buttonColor;
  final Color? textColor;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final double? width;
  final double? fontSize;
  final bool showIcon;
  final String? iconPath;

  const PrimaryElevatedButton({
    super.key,
    required this.label,
    this.onPressed,
    this.buttonColor,
    this.textColor,
    this.borderRadius,
    this.padding,
    this.height,
    this.width,
    this.fontSize,
    this.showIcon = false,
    this.iconPath, // Pass SVG icon path
  });

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onPressed == null;

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isDisabled
            ? AppColors.disabledBackgroundColor
            : (buttonColor ?? AppColors.buttonBackgroundColor),
        foregroundColor: isDisabled
            ? AppColors.disabledForegroundColor
            : (textColor ?? Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 4.0),
        ),
        padding:
            padding ?? const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyle.mediumHeader.copyWith(
              color: isDisabled
                  ? AppColors.disabledForegroundColor
                  : (textColor ?? Colors.white),
              fontSize: fontSize ?? 18,
            ),
          ),
          if (showIcon && iconPath != null) ...[
            20.width,
            SvgPicture.asset(
              iconPath!,
              colorFilter: ColorFilter.mode(
                textColor ?? Colors.white,
                BlendMode.srcIn,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
