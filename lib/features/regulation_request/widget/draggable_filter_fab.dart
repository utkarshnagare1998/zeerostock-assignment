import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../controller/draggable_fab_controller.dart';

class DraggableFilterFab extends StatelessWidget {
  final VoidCallback onTap;

  const DraggableFilterFab({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DraggableFabController>();
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;
    final headerHeight = screenHeight * 0.17;
    final tabBarHeight = 60.0;
    final minY = headerHeight + tabBarHeight + 20;
    final maxY = screenHeight - 100; // Leave some space at bottom
    final fabSize = 56.0; // FAB size
    final minX = 10.0;
    final maxX = screenWidth - fabSize - 10;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentPos = controller.fabPosition;
      if (currentPos.dy < minY || currentPos.dy > maxY || 
          currentPos.dx < minX || currentPos.dx > maxX) {
        controller.initializePosition(maxY);
      }
    });

    return GetBuilder<DraggableFabController>(
      id: DraggableFabController.fabPositionKey,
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
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [
                    AppColors.parentBgColor,
                    AppColors.parentBgColor.withOpacity(0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.parentBgColor.withOpacity(ctrl.isDragging ? 0.6 : 0.4),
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
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.tune_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

