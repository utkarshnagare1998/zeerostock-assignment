import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../utils/constants/app_colors.dart';
import 'bottom_nav_bar_controller.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller
    if (!Get.isRegistered<BottomNavBarController>()) {
      Get.put<BottomNavBarController>(BottomNavBarController(), permanent: true);
    }
    final controller = Get.find<BottomNavBarController>();
    
    return GetBuilder<BottomNavBarController>(
      id: controller.bottomBarWidgetKey,
      builder: (logic) {
        if (logic.isLoading) {
          return const Center(child: CircularProgressIndicator(color: AppColors.parentBgColor,));
        }
        
        if (logic.getBottomNavIconPaths.isEmpty) {
          return const SizedBox();
        }
        
        return _buildNavBar(logic);
      },
    );
  }
  
  Widget _buildNavBar(BottomNavBarController logic) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: List.generate(
            logic.getBottomNavIconPaths.length,
            (i) => _buildNavItem(logic, i),
          ),
        ),
      ),
    );
  }
  
  Widget _buildNavItem(BottomNavBarController logic, int index) {
    bool isSelected = index == logic.getBottomNavIndex;
    
    return Padding(
      padding: const EdgeInsets.only(right: 10.0),
      child: InkWell(
        onTap: () => logic.updateBottomNavIndex(index),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.parentBgColor : AppColors.bottomBarBackColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: SvgPicture.asset(
              logic.getBottomNavIconPaths[index],
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(
                isSelected ? Colors.white : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }
}