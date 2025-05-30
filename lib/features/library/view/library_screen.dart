import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_navigation_handler.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../controller/library_controller.dart';
import '../widget/custom_search_widget.dart';
import 'tabbar_view_widgets/all_book_widget.dart';
import 'tabbar_view_widgets/issued_book_widget.dart';
import 'tabbar_view_widgets/reserve_book_tab_widget.dart';

class LibraryScreen extends StatelessWidget with BackNavigationHandler{
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.find<LibraryController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.refreshData();
    });

    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (didPop) return;
        
        bool shouldExit = await handleBackPress(context);
        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: AppColors.backgroundColor,
        drawer: const CustomDrawer(),
        body: Stack(
          children: [
            Column(
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundColor,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.3),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: TabBar(
                          controller: controller.tabController,
                          indicator: BoxDecoration(
                            borderRadius: BorderRadius.circular(25),
                            color: AppColors.parentBgColor,
                          ),
                          labelColor: AppColors.white,
                          unselectedLabelColor: AppColors.parentBgColor,
                          indicatorSize: TabBarIndicatorSize.tab,
                          dividerColor: Colors.transparent,
                          tabs: [
                            Tab(
                              child: Text(
                                'All Books',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white),
                              ),
                            ),
                            Tab(
                              child: Text(
                                'Reserved',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white),
                              ),
                            ),
                            Tab(
                              child: Text(
                                'Issued Books',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: TabBarView(
                          controller: controller.tabController,
                          children: [
                            AllBooksTabWidget(controller: controller),
                            ReservedBooksTabWidget(controller: controller),
                            IssuedBooksTabWidget(controller: controller)
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 20, bottom: 20),
                        child: FooterWidget(getStart: false),
                      ),
                    ],
                  ),
                )
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UserHeaderWidget(
                    scaffoldKey: scaffoldKey,
                  ),
                  30.height,
                  const SearchBoxWidget()
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

}