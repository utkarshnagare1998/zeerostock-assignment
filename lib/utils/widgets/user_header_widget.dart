import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../constants/app_colors.dart';
import '../themes/app_text_style.dart';

class UserHeaderWidget extends StatelessWidget {
  const UserHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text("Raosaheb Ghuge",
                style: AppTextStyle.largeHeader.copyWith(
                    color: AppColors.black,
                    fontSize: 34,
                    fontWeight: FontWeight.bold)),
          ],
        ),
        Text(
          "Team Leader",
          style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.whiteColor,
              fontSize: 14,
              fontWeight: FontWeight.bold),
        ),
        3.height,
        Text(
          "Bhanudas Dere English Medium School",
          style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.buttonBackgroundColor,
              fontSize: 14,
              fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
