import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import '../controller/gatepass_draggable_fab_controller.dart';

class GatepassDraggableFilterFab extends StatelessWidget {
  final VoidCallback onTap;

  const GatepassDraggableFilterFab({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GatepassDraggableFabController>();
    final screenSize = MediaQuery.of(context).size;
    final screenHeight = screenSize.height;
    final screenWidth = screenSize.width;
    final headerHeight = screenHeight * 0.17;
    const tabBarHeight = 60.0;
    final minY = headerHeight + tabBarHeight + 20;
    final maxY = screenHeight - 100;
    const fabSize = 56.0;
    const minX = 10.0;
    final maxX = screenWidth - fabSize - 10;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentPos = controller.fabPosition;
      if (currentPos.dy < minY || currentPos.dy > maxY ||
          currentPos.dx < minX || currentPos.dx > maxX) {
        controller.initializePosition(maxY);
      }
    });

    return GetBuilder<GatepassDraggableFabController>(
      id: GatepassDraggableFabController.fabPositionKey,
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
                    AppColors.parentBgColor.withValues(alpha:0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.parentBgColor.withValues(alpha:ctrl.isDragging ? 0.6 : 0.4),
                    blurRadius: ctrl.isDragging ? 16 : 12,
                    offset: Offset(0, ctrl.isDragging ? 6 : 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(13),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                         Icon(
                          Icons.filter_alt_outlined,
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
