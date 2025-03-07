import 'package:flutter/material.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';

class VisitorScreen extends StatelessWidget {
  const VisitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Stack(children: [
          Column(
            children: [
              BackgroundImageWidget(
                mobileHeightFactor: 0.23,
                webHeight: 0.2,
                imagePath: AppImages.dashboardScreenBgImage,
              ),
              Spacer(),
              Padding(
                padding: EdgeInsets.only(left: 20, bottom: 20),
                child: FooterWidget(getStart: true),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.all(20.0),
            child: Column(
              children: [
                UserHeaderWidget(),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
