import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_checkout_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import 'package:office_book_app/utils/widgets/user_header_widget.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../../utils/constants/app_images.dart';
import '../widget/asset_check_in_out_card.dart';

class AssetCheckoutInOutScreen extends StatelessWidget {
  const AssetCheckoutInOutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AssetCheckoutController>();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getApprovedCheckoutsDetails();
    });

    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (context) {
          final tabController = DefaultTabController.of(context);
          
          tabController.addListener(() {
            if (!tabController.indexIsChanging) {
              controller.changeCheckInOutTab(tabController.index);
            }
          });

          return Scaffold(
            key: controller.checkInOutScaffoldKey,
            backgroundColor: AppColors.backgroundColor,
            body: Stack(
              children: [
                Column(
                  children: [
                    const BackgroundImageWidget(
                      mobileHeightFactor: 0.25,
                      webHeight: 0.2,
                      imagePath: AppImages.dashboardScreenBgImage,
                    ),
                    10.height,
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                      child: GetBuilder<AssetCheckoutController>(
                        id: controller.assetCheckoutKey,
                        builder: (_) {
                          return TabBar(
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
                                  "Check In/Out",
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: controller.checkInOutTabIndex == 0 ? AppColors.white : AppColors.parentBgColor,
                                  ),
                                ),
                              ),
                              Tab(
                                child: Text(
                                  "Asset Logs",
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: controller.checkInOutTabIndex == 1 ? AppColors.white : AppColors.parentBgColor,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildCheckInOutTab(controller),
                          _buildAssetLogsTab(),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UserHeaderWidget(scaffoldKey: controller.checkInOutScaffoldKey),
                      20.height,
                    ],
                  ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  Widget _buildCheckInOutTab(AssetCheckoutController controller) {
    return GetBuilder<AssetCheckoutController>(
      id: controller.assetCheckoutKey,
      builder: (_) {
        if (controller.isLoadingApprovedCheckouts) {
          return const Center(child: CircularProgressIndicator(color: AppColors.parentBgColor));
        }

        if (controller.approvedCheckoutList.isEmpty) {
          return const Center(
            child: DataNotFoundButtonWidget(
              title: "No approved checkout request found",
              buttonActive: false,
            )
          );
        }

        return RefreshIndicator.adaptive(
          onRefresh: () async {
            await controller.getApprovedCheckoutsDetails();
          },
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: controller.approvedCheckoutList.length,
            itemBuilder: (context, index) {
              final item = controller.approvedCheckoutList[index];
              return AssetCheckInOutCard(item: item);
            },
          ),
        );
      },
    );
  }

  Widget _buildAssetLogsTab() {
    return Center(
      child: Text(
        "Asset Logs logic to be implemented",
        style: AppTextStyle.mediumNormalText.copyWith(fontSize: 16, color: AppColors.parentBgColor),
      ),
    );
  }
}
