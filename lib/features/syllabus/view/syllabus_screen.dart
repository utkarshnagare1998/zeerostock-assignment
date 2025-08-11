import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/syllabus/view/syllabus_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/logger_service.dart';
import 'package:office_book_app/utils/pagination/pagination_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';

class SyllabusScreen extends StatelessWidget with BackNavigationHandler {
  const SyllabusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final SyllabusController controller = Get.find<SyllabusController>();
    final BottomNavBarController bottomController =
        Get.find<BottomNavBarController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getAllChapters(page: 1);
    });
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        LoggerService.log(
            "=== SYLLABUS SCREEN : PopScopeonPopInvoked triggered, didPop: $didPop ===");
        if (didPop) {
          return; // Already popped, don't do anything
        }
        // Handle the back navigation
        bool shouldExit = await handleBackPress(context);
        LoggerService.log(
            "=== SYLLABUS SCREEN: handleBackPress returned: $shouldExit ===");
        if (shouldExit && context.mounted) {
          // If we should exit, pop the current route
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
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Expanded(
                          child: RefreshIndicator.adaptive(
                            color: AppColors.parentBgColor,
                            backgroundColor: AppColors.cardBackgroundColor,
                            onRefresh: () async {
                              await controller.refreshData();
                            },
                            child: GetBuilder<SyllabusController>(
                              id: controller.syllabusKey,
                              builder: (controller) {
                                final chapters = controller.allChapters;
                                if (chapters == null || chapters.isEmpty) {
                                  return ListView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    children: const [
                                      Center(
                                        child: SingleChildScrollView(
                                          child: DataNotFoundButtonWidget(
                                            title: "No chapters found",
                                            buttonActive: false,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }
                                return PaginationWidget(
                                  itemCount: controller.allChapters.length,
                                  totalRecords: controller.totalChapterss,
                                  fetchData: (page, pageSize) =>
                                      controller.getAllChapters(
                                          page: page, pageSize: pageSize),
                                  itemBuilder: (context, index) {
                                    final chapter = chapters[index];
                                    return Card(
                                      color: AppColors.bottomBarBackColor,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      margin: const EdgeInsets.only(bottom: 12),
                                      child: Padding(
                                        padding: const EdgeInsets.all(10.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  chapter.name.toString(),
                                                  style: AppTextStyle
                                                      .smallNormalText
                                                      .copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: AppColors.white,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            7.height,
                                            Row(
                                              children: [
                                                Text(
                                                  'Start Date: ',
                                                  style: AppTextStyle
                                                      .smallNormalText
                                                      .copyWith(
                                                    color: AppColors.white
                                                        .withOpacity(0.7),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    DateTimeConversion
                                                        .formatDateTime(
                                                            chapter.startedAt),
                                                    style: AppTextStyle
                                                        .smallNormalText
                                                        .copyWith(
                                                      color: AppColors.white,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            4.height,
                                            Row(
                                              children: [
                                                Text(
                                                  'Completed At: ',
                                                  style: AppTextStyle
                                                      .smallNormalText
                                                      .copyWith(
                                                    color: AppColors.white
                                                        .withOpacity(0.7),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    DateTimeConversion
                                                        .formatDateTime(chapter
                                                            .completedAt),
                                                    style: AppTextStyle
                                                        .smallNormalText
                                                        .copyWith(
                                                      color: AppColors.white,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            4.height,
                                            Row(
                                              children: [
                                                Text(
                                                  'Course: ',
                                                  style: AppTextStyle
                                                      .smallNormalText
                                                      .copyWith(
                                                    color: AppColors.white
                                                        .withOpacity(0.7),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    chapter.subjects?.courses
                                                            ?.courseName
                                                            .toString() ??
                                                        'N/A',
                                                    style: AppTextStyle
                                                        .smallNormalText
                                                        .copyWith(
                                                      color: AppColors.white,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            4.height,
                                            Row(
                                              children: [
                                                Text(
                                                  'Class: ',
                                                  style: AppTextStyle
                                                      .smallNormalText
                                                      .copyWith(
                                                    color: AppColors.white
                                                        .withOpacity(0.7),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    chapter.subjects?.classes
                                                            ?.className
                                                            .toString() ??
                                                        'N/A',
                                                    style: AppTextStyle
                                                        .smallNormalText
                                                        .copyWith(
                                                      color: AppColors.white,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            4.height,
                                            Row(
                                              children: [
                                                Text(
                                                  'Subject: ',
                                                  style: AppTextStyle
                                                      .smallNormalText
                                                      .copyWith(
                                                    color: AppColors.white
                                                        .withOpacity(0.7),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    chapter.subjects!.name
                                                        .toString(),
                                                    style: AppTextStyle
                                                        .smallNormalText
                                                        .copyWith(
                                                      color: AppColors.white,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            4.height,
                                            Row(
                                              children: [
                                                Text(
                                                  'Status: ',
                                                  style: AppTextStyle
                                                      .smallNormalText
                                                      .copyWith(
                                                    color: AppColors.white
                                                        .withOpacity(0.7),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    chapter.status.toString(),
                                                    style: AppTextStyle
                                                        .smallNormalText
                                                        .copyWith(
                                                      color: AppColors.white,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                  noResultFound:
                                      const DataNotFoundButtonWidget(),
                                  shimmer: const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.parentBgColor,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 20.0, bottom: 20),
                  child: FooterWidget(
                    getStart: false,
                  ),
                ),
              ],
            ),
            _buildHeader(scaffoldKey, controller, bottomController),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(GlobalKey<ScaffoldState> scaffoldKey,
      SyllabusController controller, BottomNavBarController bottomController) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserHeaderWidget(scaffoldKey: scaffoldKey),
          20.height,
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Chapters',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
