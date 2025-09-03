import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../features/bottom_nav_bar/bottom_nav_bar.dart';
import '../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../constants/app_colors.dart';
import '../themes/app_text_style.dart';

class FooterWidget extends StatelessWidget {
  final bool getStart;
  final bool? isLast;
  final bool? showBottomNavBar; 

  const FooterWidget({
    super.key, 
    required this.getStart, 
    this.isLast,
    this.showBottomNavBar, 
  });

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
        _buildBottomNavBar(),
      ],
    );
  }

  Widget _buildBottomNavBar() {
    if (showBottomNavBar == false) {
      return const SizedBox.shrink();
    }

    if (showBottomNavBar == null) {
      return GetBuilder<BottomNavBarController>(
        id: 'bottomBarWidgetKey',
        builder: (controller) {
          if (!controller.shouldShowBottomNavigation) {
            return const SizedBox.shrink();
          }
          
          return isLast != null
              ? BottomNavBar(isLast: isLast!)
              : const BottomNavBar();
        },
      );
    }

    return isLast != null
        ? BottomNavBar(isLast: isLast!)
        : const BottomNavBar();
  }
}
