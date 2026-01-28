import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/exam/controller/exam_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../model/get_my_exam_model.dart';

class ExamCardWidget extends StatelessWidget {
  final Datum examData;

  const ExamCardWidget({super.key, required this.examData});
 

  @override
  Widget build(BuildContext context) {
     final ExamController examController = Get.find<ExamController>();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  examData.examDetails.subject.name,
                  style: AppTextStyle.hintStyle.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: examController.getStatusColor(examData.status))),
                child: Text(
                   examController.formatStatus(examData.status),
                  style: AppTextStyle.hintStyle.copyWith(
                    color: examController.getStatusColor(examData.status),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          13.height,
          const Divider(color: AppColors.divideColor, height: 1),
          13.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               Text(
                "Score",
                style: AppTextStyle.hintStyle.copyWith(
                  color: AppColors.textGreyColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                "Total Marks : ${examData.examDetails.totalMarks}",
                style: AppTextStyle.hintStyle.copyWith(
                  color: AppColors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
                    8.height,

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               Text(
                "Exam Date & Time",
                style: AppTextStyle.hintStyle.copyWith(
                  color: AppColors.textGreyColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                "${DateFormat('dd/MM/yyyy h:mm:ss a').format(examData.bookedAt)}",
                style: AppTextStyle.hintStyle.copyWith(
                  color: AppColors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
