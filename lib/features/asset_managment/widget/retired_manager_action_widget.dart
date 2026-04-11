import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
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

      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.initializeData(widget.requestId);
      });
  }

  @override
  void dispose() {
    try {
      final controller = Get.find<RetiredManagerActionController>();
      controller.clearData();
    } catch (e) {
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RetiredManagerActionController>(
      id: controller.retiredManagerActionKey,
      builder: (ctrl) {
        if (ctrl.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.parentBgColor,
            ),
          );
        }

        return Container(
          padding: const EdgeInsets.all(20.0),
          color: AppColors.backgroundColor,
          child: SingleChildScrollView(
            child: Form(
              key: ctrl.formKey,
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
                  _buildAssetImageSection(ctrl),
                  20.height,
                  _buildReadOnlyField(
                      'Asset Category',
                      ctrl.assetCategoryName.isEmpty
                          ? 'N/A'
                          : ctrl.assetCategoryName),
                  20.height,
_buildReadOnlyField(
  'Unique Identifier',
  ctrl.uniqueIdentifiers.isEmpty
      ? '--'
      : ctrl.uniqueIdentifiers.join(', '),
),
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
                        controller: ctrl.assetConditionController,
                        hintText: 'Enter asset condition',
                        border: true,
                        maxLines: 3,
                        readOnly: !ctrl.isEditable,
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
                          children: const [
                            TextSpan(
                                text: '*', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                      8.height,
                      CustomTextField(
                        controller: ctrl.reasonController,
                        hintText: 'Enter reason',
                        maxLines: 4,
                        border: true,
                        readOnly: !ctrl.isEditable,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Reason is required';
                          }
                          return null;
                        },
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                      ),
                    ],
                  ),
                  30.height,
                  if (!ctrl.isSaved && !ctrl.isSaving)
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryElevatedButton(
                      label: ctrl.isSaving ? 'Saving...' : 'Save',
                      onPressed: ctrl.isSaving
                          ? null
                          : () {
                              ctrl.submitRetiredAction();
                            },
                      buttonColor: AppColors.parentBgColor,
                      borderRadius: 8,
                      height: 45,
                    ),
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
          hintText: value,
          readOnly: true,
          border: true,
        ),
      ],
    );
  }

  Widget _buildAssetImageSection(RetiredManagerActionController ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Asset Image',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 14,
            color: AppColors.textGreyColor,
          ),
        ),
        8.height,
        GestureDetector(
          onTap: !ctrl.isEditable
              ? null
              : () async {
                  await ctrl.pickImage(context);
                },
          child: Container(
            width: double.infinity,
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.textGreyColor.withValues(alpha:0.3),
              ),
            ),
            child: ctrl.selectedImageFile != null
                ? Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: kIsWeb
                            ? Image.network(
                                ctrl.selectedImageFile!.path,
                                width: double.infinity,
                                height: 150,
                                fit: BoxFit.cover,
                              )
                            : Image.file(
                                ctrl.selectedImageFile!,
                                width: double.infinity,
                                height: 150,
                                fit: BoxFit.cover,
                              ),
                      ),
                      if (ctrl.isEditable)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () {
                              ctrl.clearImage();
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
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
                const      Icon(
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

