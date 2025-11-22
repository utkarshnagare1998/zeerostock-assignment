import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../controller/fees_details_controller.dart';
import '../model/fees_details_reponse_components_model.dart';
import '../widgets/templete_card_widget.dart';
import 'package:go_router/go_router.dart';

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

  @override
  void initState() {
    super.initState();
    controller = Get.find<FeesDetailsController>();
    controller.getFeesDetailsComponents(widget.templateId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: Text(
          "Fees Templates",
          style: AppTextStyle.mediumHeader.copyWith(
            fontSize: 18,
            color: AppColors.white,
          ),
        ),
        backgroundColor: AppColors.parentBgColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        children: [
          const Column(
            children: [
              BackgroundImageWidget(
                mobileHeightFactor: 0.25,
                webHeight: 0.2,
                imagePath: AppImages.dashboardScreenBgImage,
              ),
            ],
          ),
          GetBuilder<FeesDetailsController>(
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
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.orange,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "No fees templates found",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () {
                          controller.getFeesDetailsComponents(widget.templateId);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.parentBgColor,
                        ),
                        child: Text(
                          "Refresh",
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Debug info
                      // Container(
                      //   padding: const EdgeInsets.all(12),
                      //   width: double.infinity,
                      //   margin: const EdgeInsets.symmetric(horizontal: 24),
                      //   decoration: BoxDecoration(
                      //     color: AppColors.cardBackgroundColor,
                      //     borderRadius: BorderRadius.circular(8),
                      //   ),
                      //   child: Text(
                      //     "Response Status: ${controller.feesDetailsModelResponseComponents?.success}\n"
                      //     "Message: ${controller.feesDetailsModelResponseComponents?.message}\n"
                      //     "Total Records: ${controller.feesDetailsModelResponseComponents}",
                      //     style: AppTextStyle.smallNormalText.copyWith(
                      //       color: AppColors.white.withOpacity(0.7),
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                );
              }

              // Templates found - display them
              return _buildTemplatesList(templates);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTemplatesList(Data templates) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Available Templates (${templates.name})",
                style: AppTextStyle.mediumHeader.copyWith(
                  fontSize: 16,
                  color: AppColors.white,
                ),
              ),
              // Text(
              //   "Session: ${templates.academicSession?.session ?? 'N/A'}",
              //   style: AppTextStyle.smallNormalText.copyWith(
              //     color: AppColors.white.withOpacity(0.8),
              //   ),
              // ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            physics: const BouncingScrollPhysics(),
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
        ),
      ],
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