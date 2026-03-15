import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';

import '../../../utils/themes/app_text_style.dart';
import '../controller/asset_draaggable_fab_controller.dart';

class AssetDraggableFilterFab extends StatelessWidget {
  final VoidCallback onTap;
  final int filterCount;

  const AssetDraggableFilterFab({
    super.key,
    required this.onTap,
    this.filterCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AssetDraggableFabController>();
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;
    final headerHeight = screenHeight * 0.17;
    final tabBarHeight = 60.0;
    final minY = headerHeight + tabBarHeight + 20;
    final maxY = screenHeight - 100;
    final fabSize = 56.0;
    final minX = 10.0;
    final maxX = screenWidth - fabSize - 10;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentPos = controller.fabPosition;
      if (currentPos.dy < minY || currentPos.dy > maxY ||
          currentPos.dx < minX || currentPos.dx > maxX) {
        controller.initializePosition(maxY);
      }
    });

    return GetBuilder<AssetDraggableFabController>(
      id: AssetDraggableFabController.fabPositionKey,
      builder: (ctrl) {
        double constrainedX = ctrl.fabPosition.dx.clamp(minX, maxX);
        double constrainedY = ctrl.fabPosition.dy.clamp(minY, maxY);

        return Positioned(
          left: constrainedX,
          top: constrainedY,
          child: GestureDetector(
            onPanStart: (details) {
              ctrl.setDragging(true);
            },
            onPanUpdate: (details) {
              double newX = ctrl.fabPosition.dx + details.delta.dx;
              double newY = ctrl.fabPosition.dy + details.delta.dy;

              newX = newX.clamp(minX, maxX);
              newY = newY.clamp(minY, maxY);

              ctrl.updatePosition(Offset(newX, newY));
            },
            onPanEnd: (details) {
              ctrl.setDragging(false);
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.parentBgColor,
                        AppColors.parentBgColor.withValues(alpha:0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.parentBgColor.withValues(alpha: ctrl.isDragging ? 0.6 : 0.4),
                        blurRadius: ctrl.isDragging ? 16 : 12,
                        offset: Offset(0, ctrl.isDragging ? 6 : 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        child: const Icon(
                          Icons.filter_alt_outlined,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
                if (filterCount > 0)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.redColor,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        filterCount.toString(),
                        style:  AppTextStyle.hintStyle.copyWith(
                          color: AppColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

