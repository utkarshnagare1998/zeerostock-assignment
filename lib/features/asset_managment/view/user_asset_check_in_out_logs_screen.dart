import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_checkout_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/hc_normal_appbar_widget.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import 'package:office_book_app/utils/pagination/pagination_widget.dart';
import '../widget/asset_in_out_detail_card.dart';

class UserAssetCheckInOutLogsScreen extends StatelessWidget {
  final String userId;
  final String userName;

  const UserAssetCheckInOutLogsScreen({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AssetCheckoutController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.clearExpansionStates();
      controller.getUserAssetInOutLogs(userId: userId);
    });

    final double screenHeight = MediaQuery.of(context).size.height;
    final double headerHeight = screenHeight * 0.17;

    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) {
        if (!didPop) return;
        controller.clearExpansionStates();
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Stack(
          children: [
            const Column(
              children: [
                BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
              ],
            ),
            Padding(
                padding: const EdgeInsets.only(top: 45, right: 10, left: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HcNormalAppbarWidget(
                    title: "User Check In/Out View",
                    textColor: AppColors.white,
                  ),
                  SizedBox(height: headerHeight - 20),
                  Expanded(
                    child: GetBuilder<AssetCheckoutController>(
                      id: controller.assetCheckoutKey,
                      builder: (ctrl) {
                        if (ctrl.isLoadingUserAssetLogs && ctrl.userAssetLogsList.isEmpty) {
                          return const Center(
                            child: CircularProgressIndicator(color: AppColors.parentBgColor),
                          );
                        }
  
                        return PaginationWidget(
                          totalRecords: ctrl.totalUserAssetLogs,
                          itemCount: ctrl.userAssetLogsList.length,
                          pageSize: 10,
                          fetchData: (page, pageSize) => ctrl.getUserAssetInOutLogs(
                            userId: userId,
                            page: page,
                            limit: pageSize,
                          ),
                          noResultFound: const SingleChildScrollView(
                            child: DataNotFoundButtonWidget(
                              title: "No logs found for this user",
                              buttonActive: false,
                            ),
                          ),
                          shimmer: const Center(
                            child: SizedBox(
                              height: 60,
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(color: AppColors.parentBgColor),
                              ),
                            ),
                          ),
                          itemBuilder: (context, index) {
                            return AssetInOutDetailCard(
                              item: ctrl.userAssetLogsList[index],
                              index: index,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
