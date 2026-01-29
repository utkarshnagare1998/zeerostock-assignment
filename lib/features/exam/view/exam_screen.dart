import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/exam/controller/exam_controller.dart';
import 'package:office_book_app/features/exam/model/get_my_exam_model.dart';
import 'package:office_book_app/features/exam/widget/exam_card_widget.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import 'package:office_book_app/utils/widgets/footer_widget.dart';
import 'package:office_book_app/utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';

class ExamScreen extends StatelessWidget with BackNavigationHandler {
  const ExamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return PopScope(
      canPop: false, // Prevent default pop behavior
      onPopInvoked: (bool didPop) async {
        LoggerService.log(
            "=== EXAM SCREEN: PopScope onPopInvoked triggered, didPop: $didPop ===");
        if (didPop) {
          return; // Already popped, don't do anything
        }
        // Handle the back navigation
        bool shouldExit = await handleBackPress(context);
        LoggerService.log(
            "=== EXAM SCREEN: handleBackPress returned: $shouldExit ===");
        if (shouldExit && context.mounted) {
          // If we should exit, pop the current route
          Navigator.of(context).pop();
        }
      },
      child: SafeArea(
        bottom: true,
        top: false,
        child: Scaffold(
          key: scaffoldKey,
          drawer: const CustomDrawer(),
          backgroundColor: AppColors.backgroundColor,
          body: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BackgroundImageWidget(
                    mobileHeightFactor: 0.25,
                    webHeight: 0.2,
                    imagePath: AppImages.dashboardScreenBgImage,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Text(
                      'Exam',
                      style: AppTextStyle.largeHeader
                          .copyWith(color: AppColors.white, fontSize: 20),
                    ),
                  ),
                  20.height,
                  Expanded(
                    child: GetBuilder<ExamController>(
                      id: ExamController.getExamsKey,
                      init: ExamController(),
                      builder: (controller) {
                        if (controller.isLoading) {
                          return const Center(
                              child: CircularProgressIndicator(
                            color: AppColors.parentBgColor,
                          ));
                        }

                        if (controller.examModel == null ||
                            controller.examModel!.data.isEmpty) {
                          return _buildContent([], isEmpty: true);
                        }

                        Map<String, List<Datum>> groupedExams = {};
                        for (var exam in controller.examModel!.data) {
                          String className = exam.examDetails.classes.className;
                          if (!groupedExams.containsKey(className)) {
                            groupedExams[className] = [];
                          }
                          groupedExams[className]!.add(exam);
                        }

                        return _buildContent(groupedExams.entries.toList());
                      },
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
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Builder(builder: (context) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UserHeaderWidget(
                        scaffoldKey: scaffoldKey,
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(List<MapEntry<String, List<Datum>>> groupedExams,
      {bool isEmpty = false}) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 10, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          10.height,
          if (isEmpty)
           const Center(
              child: Padding(
                padding:const EdgeInsets.only(top: 50),
                child: DataNotFoundButtonWidget(title: 'No Exam Found',buttonActive: false,des: '',)
              ),
            )
          else
            ...groupedExams.map((entry) {
              String className = entry.key;
              List<Datum> exams = entry.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.layers,
                            color: AppColors.white, size: 20),
                        8.width,
                        Text(
                          "Class : $className",
                          style: AppTextStyle.hintStyle.copyWith(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...exams.map((exam) => ExamCardWidget(examData: exam)),
                  16.height,
                ],
              );
            }),
        ],
      ),
    );
  }
}
