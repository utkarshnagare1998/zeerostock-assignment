import 'package:flutter/material.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_navigation_handler.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/footer_widget.dart';
import 'package:office_book_app/utils/widgets/user_header_widget.dart';

import '../../../utils/widgets/custom_drawer_widget.dart';

class TripDetailsScreen extends StatelessWidget  with BackNavigationHandler {
   TripDetailsScreen({super.key});
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
        key: scaffoldKey,
         backgroundColor: AppColors.backgroundColor,
        drawer: const CustomDrawer(),
      body: Stack(
        children:[ Column(
          children: [
             const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),

                Expanded(child: Text("Hii")),

                  const Padding(
                  padding: EdgeInsets.only(left: 20, bottom: 20),
                  child: FooterWidget(getStart: false),
                ),
          ],
        ),

          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  UserHeaderWidget(
                    scaffoldKey: scaffoldKey,
                  ),
                ],
              ),
            ),
        ],
        
      ),
    );
  }
}