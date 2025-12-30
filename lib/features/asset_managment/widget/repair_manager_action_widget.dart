import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/mic/calenadar_helper.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../controller/new_assets_controller.dart';
import '../controller/repair_manager_action_controller.dart';
import 'unique_identifier_widget.dart';

class RepairManagerActionWidget extends StatefulWidget {
  final String requestId;
  final String? clientId;

  const RepairManagerActionWidget({
    super.key,
    required this.requestId,
    this.clientId,
  });

  @override
  State<RepairManagerActionWidget> createState() =>
      _RepairManagerActionWidgetState();
}

class _RepairManagerActionWidgetState extends State<RepairManagerActionWidget> {
  final NewAssetsController newAssetsController =
      Get.find<NewAssetsController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        try {
          final controller = Get.find<RepairManagerActionController>();
          controller.initializeData(widget.requestId);
        } catch (e) {
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    try {
      final controller = Get.find<RepairManagerActionController>();
      return GetBuilder<RepairManagerActionController>(
        id: controller.repairManagerActionKey,
        builder: (ctrl) {
          if (ctrl.isLoadingRepairData) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.parentBgColor,
              ),
            );
          }

          final requestDetails = newAssetsController.selectedAssetDetails;
          if (requestDetails == null || requestDetails.items.isEmpty) {
            return Center(
              child: Text(
                'No request details available',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                ),
              ),
            );
          }

          final item = requestDetails.items.first;
          final assetCategory = item.assetCategory;
          final assetTypeName = assetCategory.subType.isNotEmpty
              ? '${assetCategory.name} - ${assetCategory.subType}'
              : assetCategory.name;

          final hasRepairData = ctrl.repairData != null;

          return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: ctrl.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Repair',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                    30.height,

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAssetTypeField(assetTypeName),
                        20.height,
                        _buildAssetsField(
                            ctrl, requestDetails.items.first.quantity),
                        20.height,
                        _buildTechnicianField(ctrl),
                        20.height,
                        _buildIssueDescriptionField(ctrl),
                        20.height,
                        _buildEstimateTimeField(ctrl),
                        20.height,
                        _buildEstimateCostField(ctrl),
                        20.height,
                        _buildPartsRequiredField(ctrl),
                        20.height,
                        _buildAssetConditionField(ctrl),
                        20.height,
                        _buildWarrantyStatusField(ctrl),
                      ],
                    ),

                    30.height,

                    if (hasRepairData)
                      _buildMarkAsRepairedButton(ctrl)
                    else
                      _buildSaveButton(ctrl),
                  ],
                ),
              ));
        },
      );
    } catch (e) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.parentBgColor,
        ),
      );
    }
  }

  Widget _buildAssetTypeField(String assetTypeName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'Asset Type ',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.textGreyColor,
            ),
            children: const [
              TextSpan(text: '*', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
        8.height,
        CustomTextField(
          hintText: assetTypeName,
          readOnly: true,
          suffixIcon: Icon(
            Icons.search,
            color: AppColors.textGreyColor,
          ),
        ),
      ],
    );
  }
Widget _buildTechnicianField(RepairManagerActionController controller) {
  if (controller.isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Technician',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 14,
            color: AppColors.textGreyColor,
          ),
        ),
        8.height,
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.parentBgColor,
                ),
              ),
              12.width,
              Text(
                'Loading technicians...',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: AppColors.textGreyColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  final items = controller.technicianDropdownItems.isNotEmpty
      ? controller.technicianDropdownItems
      : [
          {"id": "empty", "name": "No technicians available", "enable": false}
        ];

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Technician',
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 14,
          color: AppColors.textGreyColor,
        ),
      ),
      8.height,
      TitleDropdown(
        title: null,
        isDence: true,
        textStyle: AppTextStyle.largeNormalText.copyWith(
          color: AppColors.textGreyColor,
          fontSize: 14,
        ),
        items: items,
        selectedValue: controller.selectedTechnicianId,
        onChanged: controller.technicianDropdownItems.isNotEmpty
            ? (value) {
                if (value != null && value != "empty") {
                  controller.setTechnician(value);
                }
              }
            : null,
        hintTextColor: AppColors.white,
        hintText: "Search name",
      ),
    ],
  );
}

  Widget _buildIssueDescriptionField(RepairManagerActionController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'Issue Description ',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.textGreyColor,
            ),
            children: const [
              TextSpan(text: '*', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
        8.height,
        Container(
          constraints: const BoxConstraints(
            minHeight: 100,
            maxHeight: 200,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: AppColors.textGreyColor.withOpacity(0.3),
                width: 1,
              ),
            ),
          ),
          child: TextFormField(
            controller: controller.issueDescriptionController,
            maxLines: null,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: 'Issue Description',
              hintStyle: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.textGreyColor,
                fontSize: 14,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return "Issue Description is required";
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEstimateCostField(RepairManagerActionController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Estimate Cost',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 14,
            color: AppColors.textGreyColor,
          ),
        ),
        8.height,
        CustomTextField(
          controller: controller.estimateCostController,
          hintText: 'Estimate Cost',
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  Widget _buildPartsRequiredField(RepairManagerActionController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Parts Required',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 14,
            color: AppColors.textGreyColor,
          ),
        ),
        8.height,
        ...controller.partsRequiredControllers.asMap().entries.map((entry) {
          final index = entry.key;
          final partController = entry.value;

          return Padding(
            padding: EdgeInsets.only(
                bottom: index < controller.partsRequiredControllers.length - 1
                    ? 12
                    : 0),
            child: Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    controller: partController,
                    hintText: 'Part Name ${index + 1}',
                  ),
                ),
                if (index == controller.partsRequiredControllers.length - 1)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: IconButton(
                      onPressed: () {
                        controller.addPartsRequiredField();
                      },
                      icon: Icon(
                        Icons.add_circle_outline,
                        color: AppColors.parentBgColor,
                        size: 28,
                      ),
                      tooltip: 'Add another part',
                    ),
                  ),
                if (controller.partsRequiredControllers.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: IconButton(
                      onPressed: () {
                        controller.removePartsRequiredField(index);
                      },
                      icon: Icon(
                        Icons.remove_circle_outline,
                        color: Colors.red,
                        size: 28,
                      ),
                      tooltip: 'Remove',
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildAssetsField(
      RepairManagerActionController controller, int quantity) {
    final requestDetails = newAssetsController.selectedAssetDetails;
    final assetCategoryId =
        requestDetails?.items.first.assetCategory.assetCategoryId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'Assets ',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.textGreyColor,
            ),
            children: [
              const TextSpan(text: '*', style: TextStyle(color: Colors.red)),
              TextSpan(
                text: ' (Quantity: $quantity)',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: AppColors.textGreyColor,
                ),
              ),
            ],
          ),
        ),
        8.height,
        if (assetCategoryId != null)
          UniqueIdentifierWidget(
            selectedValue: controller.selectedAssetId,
            onChanged: (value) {
              controller.selectedAssetId = value;
              controller.update([controller.repairManagerActionKey]);
            },
            requestId: widget.requestId,
            assetCategoryId: assetCategoryId,
          )
        else
          CustomTextField(
            hintText: 'Loading assets...',
            readOnly: true,
          ),
      ],
    );
  }

  Widget _buildEstimateTimeField(RepairManagerActionController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'Estimate Time ',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.textGreyColor,
            ),
            children: const [
              TextSpan(text: '*', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
        8.height,
        GestureDetector(
          onTap: () async {
            final DateTime? pickedDate =
                await CalendarHelper.showCustomCalendar(
              context: context,
              initialDate: controller.selectedEstimateTime ?? DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              title: 'Select Estimate Time',
            );
            if (pickedDate != null) {
              controller.setEstimateTime(pickedDate);
            }
          },
          child: AbsorbPointer(
            child: CustomTextField(
              controller: controller.estimateTimeController,
              hintText: 'Select date',
              readOnly: true,
              suffixIcon: const Icon(
                Icons.calendar_today,
                color: AppColors.textGreyColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAssetConditionField(RepairManagerActionController controller) {
    return Column(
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
        Container(
          constraints: const BoxConstraints(
            minHeight: 100,
            maxHeight: 200,
          ),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: AppColors.textGreyColor.withOpacity(0.3),
                width: 1,
              ),
            ),
          ),
          child: TextFormField(
            controller: controller.assetConditionController,
            maxLines: null,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: 'Asset Condition',
              hintStyle: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.textGreyColor,
                fontSize: 14,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWarrantyStatusField(RepairManagerActionController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Warranty Status',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 14,
            color: AppColors.textGreyColor,
          ),
        ),
        8.height,
        TitleDropdown(
          title: null,
          isDence: true,
          textStyle: AppTextStyle.largeNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontSize: 14,
          ),
          items: controller.warrantyStatusOptions,
          selectedValue: controller.selectedWarrantyStatus,
          onChanged: (value) {
            controller.setWarrantyStatus(value);
          },
          hintTextColor: AppColors.white,
          hintText: "Search warranty status",
        ),
      ],
    );
  }

  Widget _buildSaveButton(RepairManagerActionController controller) {
    return SizedBox(
      width: double.infinity,
      child: PrimaryElevatedButton(
        label: controller.isSaving ? 'Saving...' : 'Save',
        onPressed: controller.isSaving
            ? null
            : () async {
                await controller.saveRepairAssetRequestDetail();
              },
        buttonColor: AppColors.parentBgColor,
        borderRadius: 10,
        height: 50,
      ),
    );
  }

  Widget _buildMarkAsRepairedButton(RepairManagerActionController controller) {
    return SizedBox(
      width: double.infinity,
      child: PrimaryElevatedButton(
        label: 'Mark as Repaired',
        onPressed: () async {
          await controller.markAsRepaired();
        },
        buttonColor: AppColors.parentBgColor,
        borderRadius: 10,
        height: 50,
      ),
    );
  }
}
