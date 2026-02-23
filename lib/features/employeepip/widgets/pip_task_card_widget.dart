import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../model/employee_pip_model.dart';

class PipTaskCardWidget extends StatelessWidget {
  final Task task;
  final TextEditingController? responseController;
  final String statusText;
  final String daysText;

  const PipTaskCardWidget({
    super.key,
    required this.task,
     this.responseController,
    required this.statusText,
    required this.daysText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textGreyColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  task.title.isNotEmpty ? task.title : "Task",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.largeHeader.copyWith(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  statusText,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          10.height,
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 16,
                color: AppColors.textGreyColor,
              ),
              6.width,
              Text(
                daysText,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                ),
              ),
            ],
          ),
          18.height,
          Text(
            "YOUR RESPONSE",
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor.withOpacity(0.9),
              fontWeight: FontWeight.w600,
            ),
          ),
          10.height,
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.bottomBarBackColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.textGreyColor.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: TextFormField(
                    controller: responseController,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: Colors.white,
                    ),
                    decoration: InputDecoration(
                      hintText: "Add your response here...",
                      hintStyle: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.textGreyColor,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),
              10.width,
              Container(
                decoration: BoxDecoration(
                  color: AppColors.bottomBarBackColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: InkWell(
                  onTap: null,
                  borderRadius: BorderRadius.circular(12),
                  child: const SizedBox(
                    width: 52,
                    height: 52,
                    child: Icon(
                      Icons.send_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
