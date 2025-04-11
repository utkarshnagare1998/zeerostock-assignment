import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/leave_controller.dart';

class CustomLeaveHistoryCardWidget extends StatelessWidget {
  final String title, days, dateRange, status;
  final String reason;
  final int index; // Add index to identify which card this is

  const CustomLeaveHistoryCardWidget({
    Key? key,
    required this.title,
    required this.days,
    required this.dateRange,
    required this.status,
    this.reason = '',
    required this.index, // Make index a required parameter
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get reference to the controller
    final LeaveController controller = Get.find<LeaveController>();
    
    return GetBuilder<LeaveController>(
      id: LeaveController.leaveHistoryCardKey,
      builder: (controller) {
        final bool isExpanded = controller.isCardExpanded(index);
        
        return GestureDetector(
          onTap: () {
            controller.toggleCardExpansion(index);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bottomBarBackColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Icon(
                      isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: AppColors.white,
                    ),
                  ],
                ),
                Text(
                  days,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.textGreyColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      dateRange,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: _getStatusColor(status),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        status,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                // Animated expandable section
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: Container(
                    height: isExpanded ? null : 0,
                    child: isExpanded
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Divider(
                                color: AppColors.textGreyColor,
                                height: 24,
                              ),
                              Text(
                                'Reason:',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.textGreyColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                reason.isNotEmpty ? reason : 'No reason provided',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.white,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}