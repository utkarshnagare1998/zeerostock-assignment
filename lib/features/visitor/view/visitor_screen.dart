import 'package:flutter/material.dart';
import 'package:office_book_app/utils/widgets/custom_drawer_widget.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';

class VisitorScreen extends StatelessWidget {
  const VisitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      drawer: const CustomDrawer(),
      backgroundColor: AppColors.backgroundColor,
      body: Stack(children: [
        const Column(
          children: [
            BackgroundImageWidget(
              mobileHeightFactor: 0.25,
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
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              UserHeaderWidget(
                scaffoldKey: scaffoldKey,
              ),
            ],
          ),
        ),
      ]),
    );
  }
}
