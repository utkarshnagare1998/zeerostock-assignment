import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/leave_controller.dart';
import '../widget/custom_leave_balance_card_widget.dart';

class LeaveTypesScreen extends StatelessWidget {
  const LeaveTypesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LeaveController controller = Get.find<LeaveController>();

    return Scaffold(
      
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'All Leave Types',
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      backgroundColor: AppColors.backgroundColor,
      body: GetBuilder<LeaveController>(
        id: LeaveController.leaveCountWidgetKey,
        builder: (_) {
          final leaveStatistics = controller.leaveDataResponseCount?.leaveStatistics;

          if (leaveStatistics == null || leaveStatistics.isEmpty) {
            return Center(
              child: Text(
                'No Leave Type Available',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }

          final filteredLeaveStatistics = leaveStatistics.where((group) {
            if (group.leaveType == null || group.remaining == null) {
              return false;
            }
            
            if (group.leaveType?.toLowerCase() == 'unpaid_leave') {
              return true;
            }
            
            final takenValue = (group.taken ?? 0).toDouble();
            return takenValue > 0;
          }).toList();

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ...filteredLeaveStatistics.map((group) {
                  return CustomLeaveBalanceCardWidget(
                    title: _displayLeaveType(group.leaveType),
                    used: (group.taken ?? 0).toDouble(),
                    total: group.total?.toDouble() ?? 0,
                  );
                }).toList(),
              ],
            ),
          );
        },
      ),
    );
  }
}

String _displayLeaveType(String? raw) {
  final key = (raw ?? '').toLowerCase().trim();
  switch (key) {
    case 'unpaid_leave':
      return 'Unpaid Leave';
    case 'compensatory_off':
      return 'Compensatory Off';
    default:
      if (key.isEmpty) return 'Unknown Leave';
      return key
          .split('_')
          .map((w) => w.isEmpty ? w : (w[0].toUpperCase() + w.substring(1)))
          .join(' ');
  }
}


