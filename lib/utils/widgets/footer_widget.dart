import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../features/bottom_nav_bar/bottom_nav_bar.dart';
import '../constants/app_colors.dart';
import '../themes/app_text_style.dart';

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
            : const SizedBox.shrink(),
        10.height,
        const BottomNavBar(),
        20.height,
        Text("All right reserved @ baap company",
            style: AppTextStyle.mediumNormalText
                .copyWith(color: AppColors.textGreyColor, fontSize: 15)),
      ],
    );
  }
}
