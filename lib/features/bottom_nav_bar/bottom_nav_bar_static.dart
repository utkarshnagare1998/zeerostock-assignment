import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../utils/constants/app_colors.dart';
import '../../utils/constants/app_images.dart';
import '../../utils/constants/app_strings.dart';
import '../../utils/themes/app_text_style.dart';

class BottomNavBarStatic extends StatelessWidget {
  final String? titleText;
  const BottomNavBarStatic({super.key, this.titleText});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(titleText ?? AppStrings.getStartedWithText,
        //     style: AppTextStyle.mediumNormalText
        //         .copyWith(color: AppColors.textGreyColor, fontSize: 15)),
        10.height,
        Align(
          alignment: Alignment.centerLeft,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: List.generate(
                AppImages.bottomNavIconPaths.length,
                (i) => Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: Container(
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: AppColors.bottomBarBackColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SvgPicture.asset(
                      AppImages.bottomNavIconPaths[i],
                      width: 24,
                      // ignore: deprecated_member_use
                      color: AppColors.white,
                      height: 24,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        10.height,
        Text(AppStrings.breservedBaapCompanyText,
            style: AppTextStyle.mediumNormalText
                .copyWith(color: AppColors.textGreyColor, fontSize: 15)),
      ],
    );
  }
}
