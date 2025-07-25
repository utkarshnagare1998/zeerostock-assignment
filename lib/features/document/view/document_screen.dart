// document_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/custom_drawer_widget.dart';
import '../../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../../utils/widgets/footer_widget.dart';
import '../../../../utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/document_controller.dart';
import '../widget/document_card_widget.dart';

class DocumentScreen extends StatelessWidget with BackNavigationHandler {
  const DocumentScreen({super.key});

  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final DocumentController controller = Get.find<DocumentController>();
    controller.getAllDocuments();

    return PopScope(
      canPop: false,
      // ignore: deprecated_member_use
      onPopInvoked: (bool didPop) async {
        LoggerService.log(
            "=== DOCUMENT SCREEN: PopScope onPopInvoked triggered, didPop: $didPop ===");

        if (didPop) {
          return;
        }

        bool shouldExit = await handleBackPress(context);
        LoggerService.log(
            "=== DOCUMENT SCREEN: handleBackPress returned: $shouldExit ===");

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
                  child: Padding(
                    padding:
                        const EdgeInsets.only(left: 20.0, right: 20.0, top: 5),
                    child: Column(
                      children: [
                        // Document Statistics
                        GetBuilder<DocumentController>(
                          id: controller.documentsListKey,
                          builder: (_) {
                            final stats = controller.getUploadStatistics();
                            return DocumentStatsWidget(stats: stats);
                          },
                        ),
                        20.height,

                        // Document List
                        Expanded(
                          child: RefreshIndicator.adaptive(
                            color: AppColors.parentBgColor,
                            backgroundColor: AppColors.cardBackgroundColor,
                            onRefresh: () async {
                              await controller.refreshData();
                            },
                            child: GetBuilder<DocumentController>(
                              id: controller.documentsListKey,
                              builder: (_) {
                                if (controller.isLoading &&
                                    controller.currentPage == 1) {
                                  return const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.parentBgColor,
                                    ),
                                  );
                                }

                                final requirements = controller.documentResponse
                                    ?.data?.data?.documentRequirements;

                                if (requirements == null ||
                                    requirements.isEmpty) {
                                  return ListView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    children: const [
                                      Center(
                                        child: DataNotFoundButtonWidget(
                                          title: "No documents found",
                                          buttonActive: false,
                                        ),
                                      ),
                                    ],
                                  );
                                }

                                return NotificationListener<ScrollNotification>(
                                  onNotification:
                                      (ScrollNotification scrollInfo) {
                                    if (!controller.isLoading &&
                                        controller.hasMoreData &&
                                        scrollInfo.metrics.pixels ==
                                            scrollInfo
                                                .metrics.maxScrollExtent) {
                                      controller.loadMoreDocuments();
                                    }
                                    return false;
                                  },
                                  child: ListView.builder(
                                    physics: const BouncingScrollPhysics(),
                                    padding: EdgeInsets.zero,
                                    itemCount: requirements.length +
                                        (controller.hasMoreData ? 1 : 0),
                                    itemBuilder: (context, index) {
                                      if (index == requirements.length) {
                                        // Loading indicator for pagination
                                        return const Padding(
                                          padding: EdgeInsets.all(16.0),
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              color: AppColors.parentBgColor,
                                            ),
                                          ),
                                        );
                                      }

                                      final requirement = requirements[index];
                                      return GetBuilder<DocumentController>(
                                        id: controller.buttonStatesKey,
                                        builder: (_) {
                                          return DocumentCardWidget(
                                            requirement: requirement,
                                            onUpload: () => controller
                                                .pickAndUploadFile(requirement),
                                            onView: requirement
                                                        .uploadedDocument !=
                                                    null
                                                ? () => controller.viewDocument(
                                                    requirement
                                                        .uploadedDocument!)
                                                : null,
                                            onDelete: requirement
                                                        .uploadedDocument !=
                                                    null
                                                ? () => controller
                                                    .deleteDocument(requirement
                                                        .uploadedDocument!)
                                                : null,
                                            isUploading: controller
                                                .isDocumentUploading(requirement
                                                    .roleDocumentRequirementId),
                                          );
                                        },
                                      );
                                    },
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
                    isLast: true,
                    getStart: false,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
