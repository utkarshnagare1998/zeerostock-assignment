import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/outdoor_duty_details_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../utils/widgets/workflow/workflow_custom_widget.dart';

class OutdoorDutyDetailsScreen extends StatelessWidget {
  final String requestId;
  final String userName;

  const OutdoorDutyDetailsScreen({
    super.key,
    required this.requestId,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    Get.put(OutdoorDutyDetailsController(requestId), tag: requestId);

    return Scaffold(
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
                child: GetBuilder<OutdoorDutyDetailsController>(
                  tag: requestId,
                  dispose: (_) {
                    Get.delete<OutdoorDutyDetailsController>(tag: requestId);
                  },
                  builder: (ctrl) {
                    if (ctrl.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.parentBgColor,
                        ),
                      );
                    }
    
                    if (ctrl.errorMessage != null) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 60,
                                color: AppColors.textGreyColor,
                              ),
                              20.height,
                              Text(
                                ctrl.errorMessage!,
                                textAlign: TextAlign.center,
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.textGreyColor,
                                  fontSize: 14,
                                ),
                              ),
                              20.height,
                              ElevatedButton.icon(
                                onPressed: () => ctrl.fetchOutdoorDutyDetails(),
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.parentBgColor,
                                  foregroundColor: AppColors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
    
                    if (ctrl.outdoorDutyRequest == null) {
                      return Center(
                        child: Text(
                          "No details available",
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.textGreyColor,
                          ),
                        ),
                      );
                    }
    
                    final request = ctrl.outdoorDutyRequest!;
    
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          20.height,
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackgroundColor,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: AppColors.parentBgColor.withValues(alpha: 0.2),
                                  child: Text(
                                    userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: AppColors.parentBgColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                                16.width,
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        userName.isNotEmpty ? userName : 'User',
                                        style: AppTextStyle.largeHeader.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                      4.height,
                                      Text(
                                        'Outdoor Duty Request Details',
                                        style: AppTextStyle.mediumNormalText.copyWith(
                                          color: Colors.grey.shade400,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          20.height,
                          if (ctrl.workflowLevels.isNotEmpty)
                            WorkflowCustomWidget(
                              title: "Approval Workflow",
                              levels: ctrl.workflowLevels,
                              onApprove: null,
                              onReject: null,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                            )
                          else
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.work_history_outlined,
                                      size: 60,
                                      color: AppColors.textGreyColor,
                                    ),
                                    16.height,
                                    Text(
                                      "No workflow information available",
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                        color: AppColors.textGreyColor,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          30.height,
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          Positioned(
            top: 0,
            left: 15,
            right: 20,
            child: HcNormalAppbarWidget(
              title: 'Outdoor Duty',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailField({
    required String label,
    required String value,
    bool isMultiLine = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.smallNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontSize: 12,
          ),
        ),
        8.height,
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.backgroundColor.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.textGreyColor.withValues(alpha: 0.2)),
          ),
          child: Text(
            value,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 14,
            ),
            maxLines: isMultiLine ? null : 1,
            overflow: isMultiLine ? TextOverflow.visible : TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
