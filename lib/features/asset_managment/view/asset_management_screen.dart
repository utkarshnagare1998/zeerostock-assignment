// asset_management_screen.dart
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/pagination/pagination_widget.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../../utils/widgets/custom_drawer_widget.dart';
import '../../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../../utils/widgets/footer_widget.dart';
import '../../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../../../utils/widgets/user_header_widget.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/asset_management_controller.dart';
import '../widget/asset_card_widget.dart';

class AssetManagementScreen extends StatelessWidget with BackNavigationHandler {
  const AssetManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final AssetController controller = Get.find<AssetController>();
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getAllAssetMappings();
    });

    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        LoggerService.log(
            "=== ASSET MANAGEMENT SCREEN: PopScope onPopInvoked triggered, didPop: $didPop ===");

        if (didPop) {
          return;
        }

        bool shouldExit = await handleBackPress(context);
        LoggerService.log(
            "=== ASSET MANAGEMENT SCREEN: handleBackPress returned: $shouldExit ===");

        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        key: scaffoldKey,
        drawer: const CustomDrawer(),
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
                 const Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Text(
                        'Assets',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.only(left: 20.0, right: 20.0, top: 5),
                    child: Column(
                      children: [
                        Expanded(
                          child: RefreshIndicator.adaptive(
                            color: AppColors.parentBgColor,
                            backgroundColor: AppColors.cardBackgroundColor,
                            onRefresh: () async {
                              await controller.refreshData();
                            },
                            child: GetBuilder<AssetController>(
                              id: controller.assetListKey,
                              builder: (_) {
                                if (controller.isLoading) {
                                  return const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.parentBgColor,
                                    ),
                                  );
                                }

                                return PaginationWidget(
                                  totalRecords: controller.totalRecords,
                                  itemCount: controller.assetMappingList.length,
                                  pageSize: controller.pageSize,
                                  fetchData: controller.fetchMoreAssetMappings,
                                  noResultFound: const SingleChildScrollView(
                                    child: DataNotFoundButtonWidget(
                                      title: "No asset mappings found",
                                      buttonActive: false,
                                    ),
                                  ),
                                  shimmer: Center(
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      child: const CircularProgressIndicator(
                                        color: AppColors.parentBgColor,
                                      ),
                                    ),
                                  ),
                                  itemBuilder: (context, index) {
                                    final assetMapping =
                                        controller.assetMappingList[index];

                                    return Container(
                                      key: ValueKey(
                                          'asset_${assetMapping.id}_$index'),
                                      child: AssetCardWidget(
                                        assetName: assetMapping.asset?.assetName ?? 'Unknown Asset',
                                        assetCode: assetMapping.asset?.assetCode ?? 'N/A',
                                        status: assetMapping.asset?.status ?? 'unknown',
                                        serialNumber: assetMapping.serialNumber,
                                        notes: assetMapping.notes,
                                        assignedDate: assetMapping.assignedDate ?? '',
                                        returnDate: assetMapping.returnDate,
                                        firstName: assetMapping.user?.firstName ?? '',
                                        middleName: assetMapping.user?.middleName,
                                        lastName: assetMapping.user?.lastName,
                                        email: assetMapping.user?.email ?? '',
                                        createdAt: assetMapping.createdAt?.toIso8601String() ?? '',
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 20.0, bottom: 20),
                  child: FooterWidget(
                    getStart: false,
                    isLast: true,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UserHeaderWidget(
                    scaffoldKey: scaffoldKey,
                  ),
                  20.height,
                  Row(mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      12.width,
                      GetBuilder<AssetController>(
                        id: controller.createButtonKey,
                        builder: (_) {
                          // Check if user has permission to manage assets
                          final bool canManageAssets = bottomNavController
                              .hasPermissionAction('MAR', 'create');
                          return PrimaryElevatedButton(
                            label: "Assign Asset",
                            onPressed: canManageAssets
                                ? () => {
                                      LocalStorageKeyStrings
                                          .appNavKey.currentContext
                                          ?.push(AppRoutes.assignAssetScreen),
                                          controller.loadAssetsForDropdown(),
                                          controller.getAllAssetUsers(),
                                    }
                                : null,
                            buttonColor: canManageAssets
                                ? AppColors.backgroundColor
                                : AppColors.textGreyColor.withOpacity(0.5),
                            fontSize: 14,
                            borderRadius: 20,
                          );
                        },
                      ),
                    ],
                  ),
                  12.height,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

}