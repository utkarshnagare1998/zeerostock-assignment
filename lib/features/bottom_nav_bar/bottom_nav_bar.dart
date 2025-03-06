import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../utils/constants/app_colors.dart';
import 'bottom_nav_bar_controller.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<BottomNavBarController>()) {
      Get.put<BottomNavBarController>(BottomNavBarController(),
          permanent: true);
    }
    return GetBuilder<BottomNavBarController>(
        builder: (BottomNavBarController logic) {
      return Container(
        // padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: List.generate(
            logic.getBottomNavIconPaths.length,
            (i) => Padding(
              padding: const EdgeInsets.only(right:  10.0),
              child: InkWell(
                onTap: () => logic.updateBottomNavIndex(i),
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(12.0),
                  decoration: i == logic.getBottomNavIndex
                      ? BoxDecoration(
                          color: AppColors.parentBgColor ,
                          borderRadius: BorderRadius.circular(10),
                        )
                      : BoxDecoration(
                          color: AppColors.bottomBarBackColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                  child: SvgPicture.asset(
                    logic.getBottomNavIconPaths[i],
                    width: 24,
                    height: 24,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
