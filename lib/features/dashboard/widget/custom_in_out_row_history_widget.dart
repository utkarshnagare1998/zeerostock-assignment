import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';

class CustomInOutRowHistoryWidget extends StatelessWidget {
  final String title;
  final String location;
  final String buttonText;
  final Color buttonColor;
  final Function() onTap;
  const CustomInOutRowHistoryWidget({
    super.key,
    required this.title,
    required this.location,
    required this.buttonText,
    required this.buttonColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                title,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            // 7.height,
            Text(
              location,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.textGreyColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SizedBox(
          width: 90,
          child: PrimaryElevatedButton(
            label: buttonText,
            onPressed: onTap,
            fontSize: 13,
            buttonColor: buttonColor,
            borderRadius: 22,
          ),
        ),
      ],
    );
  }
}