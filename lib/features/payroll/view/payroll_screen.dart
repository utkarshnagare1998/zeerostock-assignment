import 'package:flutter/material.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_navigation_handler.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/custom_drawer_widget.dart';
import 'package:office_book_app/utils/widgets/footer_widget.dart';
import 'package:office_book_app/utils/widgets/user_header_widget.dart';

class PayRollScreen extends StatelessWidget with BackNavigationHandler {
  const PayRollScreen({super.key});

  @override
  Widget build(BuildContext context) {
      final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    return  Scaffold(
       key: scaffoldKey,
          backgroundColor: AppColors.backgroundColor,
          drawer: const CustomDrawer(),
          body: Stack(
            children: [
              const Column(
                children: [
                   BackgroundImageWidget(
                    mobileHeightFactor: 0.25,
                    webHeight: 0.2,
                    imagePath: AppImages.dashboardScreenBgImage,
                  ),
                  Expanded(child:Column(
                    children: [
                       
                    ],
                  )),
                  Padding(
                          padding: EdgeInsets.only(left: 20, bottom: 20),
                          child: FooterWidget(getStart: false),
                        ),
                ],
              ),
                Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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