import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../controller/fees_details_controller.dart';
import '../model/fees_details_reponse_components_model.dart';
import 'package:go_router/go_router.dart';

import '../widgets/templete_card_widget.dart';

class FeeComponentsWidget extends StatefulWidget {
  final String templateId;
  final String? templateName;

  const FeeComponentsWidget({
    super.key,
    required this.templateId,
    this.templateName,
  });

  @override
  State<FeeComponentsWidget> createState() => _FeeComponentsWidgetState();
}

class _FeeComponentsWidgetState extends State<FeeComponentsWidget> {
  late FeesDetailsController controller;
  Data? templates;

  @override
  void initState() {
    super.initState();
    controller = Get.find<FeesDetailsController>();
    controller.getFeesDetailsComponents(widget.templateId);
  }

  Future<void> _refreshData() async {
    await controller.getFeesDetailsComponents(widget.templateId);
  }

  @override
  Widget build(BuildContext context) {
    final double headerHeight = MediaQuery.of(context).size.height * 0.25;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Column(
        children: [
          SizedBox(
            height: headerHeight,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 20, left: 10, right: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HcNormalAppbarWidget(title: 'Fees Templates'),
                      15.height,
                      GetBuilder<FeesDetailsController>(
                        id: FeesDetailsController.feesDetailsComponentsId,
                        builder: (controller) {
                          final components = controller
                              .feesDetailsModelResponseComponents
                              ?.data
                              ?.components;
                          return Padding(
                            padding: const EdgeInsets.only(left: 10, bottom: 10),
                            child: Text(
                              "Available Components (${components?.length ?? 0})",
                              style: AppTextStyle.mediumHeader.copyWith(
                                fontSize: 16,
                                color: AppColors.white,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GetBuilder<FeesDetailsController>(
                id: FeesDetailsController.feesDetailsComponentsId,
                builder: (controller) {
                  if (controller.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.parentBgColor,
                      ),
                    );
                  }

                  final templates = controller.feesDetailsModelResponseComponents?.data;
                  if (templates == null) {
                    return RefreshIndicator.adaptive(
                      color: AppColors.parentBgColor,
                      backgroundColor: AppColors.cardBackgroundColor,
                      onRefresh: _refreshData,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height * 0.5,
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                DataNotFoundButtonWidget(
                                  title: "No fees templates found",
                       des:""
                    
                                ),
                       SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }

              // Templates found - display them
                  return _buildTemplatesList(templates);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplatesList(Data templates) {
    return RefreshIndicator.adaptive(
      color: AppColors.parentBgColor,
      backgroundColor: AppColors.cardBackgroundColor,
      onRefresh: _refreshData,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 16, bottom: 16),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: 1,
        itemBuilder: (context, index) {
          final template = templates;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: TemplateCard(
              template: template,
              onTap: () => _navigateToComponentsScreen(context, template),
            ),
          );
        },
      ),
    );
  }

  void _navigateToComponentsScreen(BuildContext context, Data template) {
    LocalStorageKeyStrings.appNavKey.currentContext?.push(
      AppRoutes.feesComponentsScreen,
      extra: {
        'templateId': template.id ?? "",
        'templateName': template.name ?? "Unknown Template",
      },
    );
  }
}