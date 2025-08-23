// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/syllabus/widget/chapter_card_widget.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/logger_service.dart';
import 'package:office_book_app/utils/pagination/pagination_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/syllabus_controller.dart';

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
                   const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Chapters',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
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
                                if (controller.isLoading) {
                                  const Center(
                                      child: CircularProgressIndicator(
                                    color: AppColors.parentBgColor,
                                  ));
                                }
                                if (chapters.isEmpty) {
                                  return const Center(
                                    child: SingleChildScrollView(
                                      child: DataNotFoundButtonWidget(
                                        title: "No chapters found",
                                        buttonActive: false,
                                      ),
                                    ),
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
                                    final className =
                                        chapter.subjects?.classes?.className;
                                    final division =
                                        chapter.subjects?.divisions?.division;
                                    return ChapterCardWidget(
                                        chapterName: chapter.name,
                                        completed: chapter.completedAt != null
                                            ? DateTime.parse(
                                                chapter.completedAt)
                                            : null,
                                        course: chapter
                                            .subjects?.courses?.courseName,
                                        className: className,
                                        division: division,
                                        subject: chapter.subjects?.name,
                                        startDate: chapter.startedAt != null
                                            ? DateTime.parse(
                                                chapter.startedAt.toString())
                                            : null,
                                        status: chapter.status,
                                        buttonLabel: chapter.status == 'P'
                                            ? 'Start'
                                            : chapter.status == 'I'
                                                ? 'Complete'
                                                : '',
                                        onStatusChange: () {
                                          controller.confirmAndUpdateStatus(
                                              context,
                                              chapter.chapterId!,
                                              chapter.status ?? '');
                                        });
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
        ],
      ),
    );
  }
}
