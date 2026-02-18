import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_checkout_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import 'package:office_book_app/utils/widgets/hc_normal_appbar_widget.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../../utils/constants/app_images.dart';
import 'package:office_book_app/utils/mic/calenadar_helper.dart';
import '../widget/asset_check_in_out_card.dart';
import '../widget/asset_log_card.dart';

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
                                    color: controller.checkInOutTabIndex == 0 ? AppColors.white : AppColors.white,
                                  ),
                                ),
                              ),
                              Tab(
                                child: Text(
                                  "Activity Logs",
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: controller.checkInOutTabIndex == 1 ? AppColors.white : AppColors.white,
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
                          _buildAssetLogsTab(context, controller),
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
                      HcNormalAppbarWidget(title: "Daily Check In/Out", textColor: AppColors.white),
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: TextFormField(
            controller: controller.checkInOutSearchController,
            onChanged: controller.onCheckInOutSearchChanged,
            style: AppTextStyle.smallNormalText.copyWith(color: AppColors.white),
            decoration: InputDecoration(
              hintText: "Search by user and asset category",
              hintStyle: AppTextStyle.smallNormalText.copyWith(color: AppColors.white.withOpacity(0.5)),
              prefixIcon: const Icon(Icons.search, color: AppColors.textGreyColor),
              suffixIcon: controller.checkInOutSearchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: AppColors.textGreyColor),
                      onPressed: () {
                        controller.checkInOutSearchController.clear();
                        controller.getApprovedCheckoutsDetails();
                      },
                    )
                  : null,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.textGreyColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.textGreyColor, width: 2),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.textGreyColor),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        Expanded(
          child: GetBuilder<AssetCheckoutController>(
            id: controller.assetCheckoutKey,
            builder: (_) {
              if (controller.isLoadingApprovedCheckouts) {
                return const Center(
                    child: CircularProgressIndicator(color: AppColors.parentBgColor));
              }

              if (controller.approvedCheckoutList.isEmpty) {
                return const Center(
                    child: DataNotFoundButtonWidget(
                  title: "No approved checkout request found",
                  buttonActive: false,
                ));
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
          ),
        ),
      ],
    );
  }

  Widget _buildAssetLogsTab(BuildContext context, AssetCheckoutController controller) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: [
              TextFormField(
                controller: controller.logSearchController,
                onChanged: controller.onLogSearchChanged,
                style: AppTextStyle.smallNormalText.copyWith(color: AppColors.white),
                decoration: InputDecoration(
                  hintText: "Search asset check in/out logs...",
                  hintStyle: AppTextStyle.smallNormalText.copyWith(color: AppColors.white.withOpacity(0.5)),
                  prefixIcon: const Icon(Icons.search, color: AppColors.textGreyColor),
                  suffixIcon: controller.logSearchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: AppColors.textGreyColor),
                          onPressed: () {
                            controller.logSearchController.clear();
                            controller.getAssetInOutLogs();
                          },
                        )
                      : null,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: AppColors.textGreyColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: AppColors.textGreyColor, width: 2),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: AppColors.textGreyColor),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
              10.height,
              GestureDetector(
                onTap: () async {
                  DateTime? pickedDate = await CalendarHelper.showCustomCalendar(
                    context: context,
                    initialDate: controller.selectedLogDate ?? DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                  );
                  if (pickedDate != null) {
                    controller.onLogDateChanged(pickedDate);
                  }
                },
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: controller.logDateController,
                    style: AppTextStyle.smallNormalText.copyWith(color: AppColors.white),
                    decoration: InputDecoration(
                      hintText: "Select Date",
                      hintStyle: AppTextStyle.smallNormalText.copyWith(color: AppColors.white.withOpacity(0.5)),
                      prefixIcon: const Icon(Icons.calendar_month, color: AppColors.textGreyColor),
                      suffixIcon: controller.logDateController.text.isNotEmpty
                          ? IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.clear, size: 18, color: AppColors.textGreyColor),
                              onPressed: () {
                                controller.clearLogDate();
                              },
                            )
                          : null,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(color: AppColors.textGreyColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(color: AppColors.textGreyColor, width: 2),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(color: AppColors.textGreyColor),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: GetBuilder<AssetCheckoutController>(
            id: controller.assetCheckoutKey,
            builder: (_) {
              if (controller.isLoadingAssetLogs) {
                return const Center(
                    child: CircularProgressIndicator(color: AppColors.parentBgColor));
              }

              if (controller.assetLogsList.isEmpty) {
                return const Center(
                    child: SingleChildScrollView(
                      child: DataNotFoundButtonWidget(
                                        title: "No asset logs found",
                                        buttonActive: false,
                                      ),
                    ));
              }

              return RefreshIndicator.adaptive(
                onRefresh: () async {
                  await controller.getAssetInOutLogs();
                },
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: controller.assetLogsList.length,
                  itemBuilder: (context, index) {
                    final item = controller.assetLogsList[index];
                    return AssetLogCard(item: item);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
