import 'package:flutter/material.dart';
import 'package:office_book_app/features/first/view/first_screen.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../features/bottom_nav_bar/bottom_nav_bar.dart';

class FooterWidget extends StatelessWidget {
  final bool getStart;
  const FooterWidget({super.key, required this.getStart});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        getStart
            ? Text("Get started with …",
                style: AppTextStyle.mediumNormalText
                    .copyWith(color: AppColors.textGreyColor, fontSize: 15))
            : SizedBox.shrink(),
        10.height,
        BottomNavBar(),
        20.height,
        Text("All right reserved @ baap company",
            style: AppTextStyle.mediumNormalText
                .copyWith(color: AppColors.textGreyColor, fontSize: 15)),
      ],
    );
  }
}
