import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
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
import '../controller/assignment_controller.dart';
import '../widget/assignment_card_widget.dart';
import 'assignment_details_screen.dart';

class AssignmentScreen extends StatelessWidget with BackNavigationHandler {
  const AssignmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.find<AssignmentController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getAllAssignments(page: 1);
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
                    id: controller.assignmentUiChangeKey,
                    builder: (controller) => controller.isLoading
                        ? const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: VisitorShimmerLoader(),
                          )
                        : _buildAssignmentsList(controller),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 20, bottom: 20),
                  child: FooterWidget(getStart: false,isLast: true,),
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

  Widget _buildAssignmentsList(AssignmentController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _buildHeader(controller),
          10.height,
          // Date filter indicator
          if (controller.hasDateFilter) _buildDateFilterIndicator(controller),

          const Divider(color: AppColors.textGreyColor),
          controller.assignments.isEmpty
              ? const Expanded(
                  child: SingleChildScrollView(
                    child: DataNotFoundButtonWidget(
                      title: "No assignments found",
                      buttonActive: false,
                    ),
                  ),
                )
              : Expanded(
                  child: RefreshIndicator.adaptive(
                    color: AppColors.parentBgColor,
                    backgroundColor: AppColors.cardBackgroundColor,
                    onRefresh: () => controller.getAllAssignments(page: 1),
                    child: PaginationWidget(
                      totalRecords: controller.totalAssignments,
                      itemCount: controller.assignments.length,
                      fetchData: (page, pageSize) =>
                          controller.getAllAssignments(
                        page: page,
                        pageSize: pageSize,
                      ),
                      pageSize: controller.pageSize,
                      noResultFound: const DataNotFoundButtonWidget(
                        title: "No assignments found",
                        buttonActive: false,
                      ),
                      shimmer: const VisitorShimmerLoader(),
                      itemBuilder: (context, index) {
                        final assignment = controller.assignments[index];
                        final submissions = assignment.assignmentSubmissions;
                       String date = assignment.createdAt.toString();
                        
                        final isSubmitted = submissions != null &&
                            submissions.isNotEmpty &&
                            submissions.first.status == 'S';

                        final displayStatus =
                            isSubmitted ? 'Submitted' : 'Not Submitted';

                        return _buildAssignmentCard(assignment, displayStatus);
                      },
                      separatorBuilder: (_, __) => 5.toHeight(),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildHeader(AssignmentController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Assignment List",
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        InkWell(
          onTap: () {
            ShowCalenderRageSheet.showCalenderRangeBottomSheet(
              startDate: controller.selectedStartDate,
              endDate: controller.selectedEndDate,
              onDateRangeSelected: (startDate, endDate) {
                LoggerService.log(
                    'Selected date range: ${startDate.toString()} to ${endDate.toString()}');
                // Apply date filter
                controller.setDateFilter(startDate, endDate);
              },
            );
          },
          child: const Icon(
            Icons.calendar_month,
            color: AppColors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildAssignmentCard(assignment, displayStatus) {
    return AssignmentCard(
      title: assignment.title,
      assignmentType: assignment.assignmentType,
      status: displayStatus,
      createdDate: assignment.createdAt,
      dueDate: assignment.dueDate,
      attachmentLinks: assignment.assignmentLinks,
      assignmentId: assignment.assignmentId?.toString(),
      onTap: () => _navigateToDetail(assignment),
    );
  }

  Widget _buildDateFilterIndicator(AssignmentController controller) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.parentBgColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.parentBgColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.date_range,
            color: AppColors.parentBgColor,
            size: 16,
          ),
          8.width,
          Expanded(
            child: Text(
              'Filtered: ${controller.dateRangeText}',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 12,
              ),
            ),
          ),
          InkWell(
            onTap: () => controller.clearDateFilter(),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(
                Icons.close,
                color: Colors.red,
                size: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToDetail(assignment) {
    LocalStorageKeyStrings.appNavKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => AssignmentDetailScreen(assignment: assignment),
      ),
    );
  }
}
