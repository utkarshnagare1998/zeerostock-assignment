import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../model/history_log_model.dart';
import '../widget/custom_attendance_log_widget.dart';


class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Stack(children: [
          const BackgroundImageWidget(
            mobileHeightFactor: 0.25,
            webHeight: 0.2,
            imagePath: AppImages.dashboardScreenBgImage,
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const UserHeaderWidget(),
                100.height,
                CustomAttendanceLogWidget(
                  date: "10 March, 2025",
                  inTime: "08:00 AM",
                  outTime: "08:00 PM",
                  totalTime: "08:00 Hours",
                  historyLogs: [
                    HistoryLogModel(
                      buttonText: "In",
                      location: "Paregaon Office",
                      time: "10:30 AM",
                      buttonColor: AppColors.parentBgColor,
                      onTap: () {},
                    ),
                    HistoryLogModel(
                      buttonText: "Out",
                      location: "Paregaon Office",
                      time: "06:00 PM",
                      buttonColor: AppColors.outButtonColor,
                      onTap: () {},
                    ),
                  ],
                ),
                10.height,
                const Spacer(),
                const FooterWidget(getStart: false),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
