import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../controller/retired_manager_action_controller.dart';

class RetiredManagerActionWidget extends StatefulWidget {
  final String requestId;
  final String clientId;

  const RetiredManagerActionWidget({
    super.key,
    required this.requestId,
    required this.clientId,
  });

  @override
  State<RetiredManagerActionWidget> createState() =>
      _RetiredManagerActionWidgetState();
}

class _RetiredManagerActionWidgetState
    extends State<RetiredManagerActionWidget> {
  late RetiredManagerActionController controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    controller = Get.find<RetiredManagerActionController>();

    if (!_isInitialized) {
      _isInitialized = true;
      controller.initializeData(widget.requestId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RetiredManagerActionController>(
      builder: (controller) {
        if (controller.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.parentBgColor,
            ),
          );
        }

        String uniqueIdentifier = controller.uniqueIdentifier;
        String assetCategoryName = '';
        if (controller.requestDetails != null && controller.requestDetails!.allocations.isNotEmpty) {
          var asset = controller.requestDetails!.allocations.first.asset;
          assetCategoryName = asset.assetCategory.name;
          if (asset.assetCategory.subType != null && asset.assetCategory.subType.toString().isNotEmpty) {
            assetCategoryName += ' - ${asset.assetCategory.subType}';
          }
        }

        return Container(
          padding: const EdgeInsets.all(20.0),
          color: AppColors.backgroundColor,
          child: SingleChildScrollView(
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Retired Asset Details',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.parentBgColor,
                    ),
                  ),
                  20.height,

                  _buildAssetImageSection(controller),
                  20.height,

                  _buildReadOnlyField('Asset Category', assetCategoryName),
                  20.height,
                  _buildReadOnlyField(
                      'Unique Identifier', uniqueIdentifier),
                  20.height,

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Asset Condition',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 14,
                          color: AppColors.textGreyColor,
                        ),
                      ),
                      8.height,
                      CustomTextField(
                        controller: controller.assetConditionController,
                        hintText: 'Enter asset condition',
                        border: true,
                      ),
                    ],
                  ),
                  20.height,

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          text: 'Reason ',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 14,
                            color: AppColors.textGreyColor,
                          ),
                          children: [
                            TextSpan(
                                text: '*', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                      8.height,
                      CustomTextField(
                        controller: controller.reasonController,
                        hintText: 'Enter reason',
                        maxLines: 4,
                        border: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Reason is required';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                  30.height,
                    PrimaryElevatedButton(
                      label: controller.isSaving ? 'Saving...' : 'Save',
                      onPressed: controller.isSaving
                          ? null
                          : () {
                              controller.submitRetiredAction();
                            },
                      buttonColor: AppColors.parentBgColor,
                      borderRadius: 8,
                      height: 45,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 14,
            color: AppColors.textGreyColor,
          ),
        ),
        8.height,
        CustomTextField(
          hintText: value.isEmpty ? 'N/A' : value,
          readOnly: true,
          border: true,
        ),
      ],
    );
  }

  Widget _buildAssetImageSection(RetiredManagerActionController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Asset Image (Optional)',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 14,
            color: AppColors.textGreyColor,
          ),
        ),
        8.height,
        GestureDetector(
          onTap: () async {
            await controller.pickImage(context);
          },
          child: Container(
            width: double.infinity,
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.textGreyColor.withOpacity(0.3),
              ),
            ),
            child: controller.selectedImageFile != null
                ? Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          controller.selectedImageFile!,
                          width: double.infinity,
                          height: 150,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () {
                            controller.clearImage();
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.upload_file,
                        size: 40,
                        color: AppColors.textGreyColor,
                      ),
                      8.height,
                      Text(
                        'Upload Image',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 14,
                          color: AppColors.textGreyColor,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

