import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/footer_widget.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';

class LeaveScreen extends StatelessWidget {
  const LeaveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Stack(children: [
          const BackgroundImageWidget(
            mobileHeightFactor: 0.25,
            webHeight: 0.8,
            imagePath: AppImages.dashboardScreenBgImage,
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const UserHeaderWidget(),
                40.height,
                const Spacer(),
                const FooterWidget(getStart: true),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
