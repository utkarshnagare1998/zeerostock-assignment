import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../constants/app_colors.dart';
import '../constants/app_images.dart';
import '../constants/app_strings.dart';
import '../themes/app_text_style.dart';

class HeaderWidget extends StatelessWidget {
  const HeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SvgPicture.asset(AppImages.akarTextAlignLeft),
            10.width,
            Text(AppStrings.officeText,
                style: AppTextStyle.largeHeader.copyWith(
                    color: AppColors.whiteColor,
                    fontSize: 34,
                    fontWeight: FontWeight.bold)),
            Text(
              "Book",
              style: AppTextStyle.largeHeader.copyWith(
                  color: AppColors.black,
                  fontSize: 34,
                  fontWeight: FontWeight.bold),
            )
          ],
        ),
        Text(
          "By baap company",
          style: AppTextStyle.mediumNormalText
              .copyWith(color: AppColors.whiteColor, fontSize: 15),
        ),
      ],
    );
  }
}
