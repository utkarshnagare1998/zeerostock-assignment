import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/pagination/pagination_widget.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../../leave/widget/table_calender_range_widget.dart';
import '../../shimmer/visitor_shimmer_loadder.dart';
import '../controller/visitor_controller.dart';
import '../widget/visitor_list_card_widget.dart';

class VisitorScreen extends StatelessWidget with BackNavigationHandler{
  const VisitorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final VisitorController visitorController = Get.find<VisitorController>();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      visitorController.getAllVisitors(page: 1);
    });
    
    return PopScope(
      canPop: false,
      // ignore: deprecated_member_use
      onPopInvoked: (bool didPop) async {
        if (didPop) return;
        
        bool shouldExit = await handleBackPress(context);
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
                Expanded(
                  child: GetBuilder<VisitorController>(
                    id: VisitorController().visitorUiChangeKey,
                    builder: (controller) {
                      if (controller.isLoading) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: VisitorShimmerLoader(),
                        );
                      }
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  AppStrings.vistorList,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    ShowCalenderRageSheet
                                        .showCalenderRangeBottomSheet(
                                      startDate: null,
                                      endDate: null,
                                      onDateRangeSelected: (startDate, endDate) {
                                        LoggerService.log(
                                            'Selected date range: ${startDate.toString()} to ${endDate.toString()}');
                                        visitorController.resetPagination();
                                        visitorController.getAllVisitors(
                                            page: 1,
                                            startDate: startDate,
                                            endDate: endDate);
                                      },
                                    );
                                  },
                                  child: const Icon(
                                    Icons.calendar_month,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                            10.height,
                            const Divider(color: AppColors.textGreyColor),
                            
                            // Show empty state if no visitors
                            if (controller.visitors.isEmpty)
                              const Expanded(
                                  child: DataNotFoundButtonWidget(
                                title: "No visitors found",
                                buttonActive: false,
                              ))
                            else
                              Expanded(
                                child: PaginationWidget(
                                  totalRecords: controller.totalVisitors,
                                  itemCount: controller.visitors.length,
                                  fetchData: (page, pageSize) async {
                                    await controller.getAllVisitors(
                                      page: page,
                                      pageSize: pageSize,
                                      startDate: controller.startDate,
                                      endDate: controller.endDate,
                                    );
                                  },
                                  pageSize: controller.pageSize,
                                  noResultFound: const DataNotFoundButtonWidget(
                                    title: "No visitors found ",
                                    buttonActive: false,
                                  ),
                                  shimmer: const VisitorShimmerLoader(),
                                  itemBuilder: (context, index) {
                                    final visitor = controller.visitors[index];
                                    return InkWell(
                                      onTap: () {
                                        final visitorId = visitor.id.toString();
                                        LocalStorageKeyStrings
                                            .appNavKey.currentContext
                                            ?.push(
                                                "${AppRoutes.visiterApprovelScreen}/$visitorId");
                                      },
                                      child: VisitorCard(
                                        visitor: visitor,
                                      ),
                                    );
                                  },
                                  separatorBuilder: (_, __) => 5.toHeight(),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 20, bottom: 20),
                  child: FooterWidget(getStart: false),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),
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
      ),
    );
  }
}