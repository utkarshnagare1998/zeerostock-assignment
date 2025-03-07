import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/dashboard/controller/dashboard_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../model/history_log_model.dart';
import 'custom_in_out_row_history_widget.dart';
import 'custom_time_tracker_widget.dart';

class CustomAttendanceLogWidget extends StatelessWidget {
  final String date;
  final String inTime;
  final String outTime;
  final String totalTime;
  final List<HistoryLogModel> historyLogs;

  const CustomAttendanceLogWidget(
      {super.key,
      required this.date,
      required this.inTime,
      required this.outTime,
      required this.totalTime,
      required this.historyLogs});

  @override
  Widget build(BuildContext context) {
    final DashboardController dashboardController=Get.find<DashboardController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        100.height,
        Row(
          children: [
            InkWell(
              onTap: dashboardController.toggleAttendanceView,
              child: SvgPicture.asset(AppImages.coreArrowLeft)),
            10.width,
            Text(
              "ATTENDANCE LOG",
              style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
        10.height,
        const Row(
          children: [
            Expanded(
                child: Divider(
              color: AppColors.textGreyColor,
            ))
          ],
        ),
        10.height,
        Text(
          date,
          style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold),
        ),
        10.height,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              CustomTimeTrackerWidget(
                title: "In time",
                time: inTime,
              ),
              20.width,
              CustomTimeTrackerWidget(
                title: "Out time",
                time: outTime,
              ),
              20.width,
              CustomTimeTrackerWidget(
                title: "Total Time",
                time: totalTime,
              ),
            ],
          ),
        ),
        40.height,
        Text(
          "HISTORY",
          style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold),
        ),
        const Row(
          children: [
            Expanded(
                child: Divider(
              color: AppColors.textGreyColor,
            ))
          ],
        ),
        10.height,
        Column(
          children: historyLogs
              .map((log) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: CustomInOutRowHistoryWidget(
                      buttonColor: log.buttonColor,
                      buttonText: log.buttonText,
                      location: log.location,
                      onTap: log.onTap,
                      title: log.time,
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }
}
