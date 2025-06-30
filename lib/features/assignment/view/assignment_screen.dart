// assignment_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/pagination/pagination_widget.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../../shimmer/visitor_shimmer_loadder.dart'; // You might want to rename this to assignment_shimmer_loader
import '../controller/assignment_controller.dart';
import '../widget/assignment_card_widget.dart';

class AssignmentScreen extends StatelessWidget with BackNavigationHandler {
  const AssignmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final AssignmentController assignmentController = Get.find<AssignmentController>();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      assignmentController.getAllAssignments(page: 1);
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
                  child: GetBuilder<AssignmentController>(
                    id: AssignmentController().assignmentUiChangeKey,
                    builder: (controller) {
                      if (controller.isLoading) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: VisitorShimmerLoader(), // Consider renaming to AssignmentShimmerLoader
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
                                  "Assignment List", // You can add this to AppStrings
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    // Add filter functionality if needed
                                    // You can implement date range filtering or other filters here
                                    LoggerService.log('Filter button tapped');
                                  },
                                  child: const Icon(
                                    Icons.filter_list,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                            10.height,
                            const Divider(color: AppColors.textGreyColor),
                            
                            // Show empty state if no assignments
                            if (controller.assignments.isEmpty)
                              const Expanded(
                                child: DataNotFoundButtonWidget(
                                  title: "No assignments found",
                                  buttonActive: false,
                                )
                              )
                            else
                              Expanded(
                                child: PaginationWidget(
                                  totalRecords: controller.totalAssignments,
                                  itemCount: controller.assignments.length,
                                  fetchData: (page, pageSize) async {
                                    await controller.getAllAssignments(
                                      page: page,
                                      pageSize: pageSize,
                                    );
                                  },
                                  pageSize: controller.pageSize,
                                  noResultFound: const DataNotFoundButtonWidget(
                                    title: "No assignments found",
                                    buttonActive: false,
                                  ),
                                  shimmer: const VisitorShimmerLoader(), // Consider renaming
                                  itemBuilder: (context, index) {
                                    final assignment = controller.assignments[index];
                                    return AssignmentCard(
                                      assignment: assignment,
                                      onTap: () {
                                        final assignmentId = assignment.assignmentId.toString();
                                        LoggerService.log('Assignment tapped: $assignmentId');
                                        
                                        // Navigate to assignment details screen
                                        // You'll need to add this route to your AppRoutes
                                        // LocalStorageKeyStrings
                                        //     .appNavKey.currentContext
                                        //     ?.push(
                                        //         "${AppRoutes.assignmentDetailScreen}/$assignmentId");
                                      },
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
      ),
    );
  }
}