
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/mic/calenadar_helper.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../controller/new_assets_controller.dart';
import '../controller/repair_manager_action_controller.dart';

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
          
          controller.technicianFocusNode.addListener(() {
            if (!controller.technicianFocusNode.hasFocus) {
              Future.delayed(const Duration(milliseconds: 200), () {
                if (mounted) controller.setTechnicianVisibility(false);
              });
            }
          });

          final currentRequestId =
              newAssetsController.selectedAssetDetails?.assetRequestId;
          if (currentRequestId != widget.requestId ||
              newAssetsController.selectedAssetDetails == null) {
            newAssetsController
                .getAssetRequestDetails(widget.requestId)
                .then((_) {
              if (mounted) {
                controller.initializeData(widget.requestId);
              }
            });
          } else {
            controller.initializeData(widget.requestId);
          }
        } catch (e) {
          LoggerService.error(
              'Error initializing repair manager action widget: $e');
        }
      }
    });
  }

  @override
  void dispose() {
    try {
      final controller = Get.find<RepairManagerActionController>();
      controller.clearData();
    } catch (e) {
    }
    super.dispose();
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
        final fallbackAssetTypeName = (assetCategory.subType != null && assetCategory.subType.toString().isNotEmpty)
            ? '${assetCategory.name} - ${assetCategory.subType}'
            : assetCategory.name;
        String assetTypeName = fallbackAssetTypeName;
        if (ctrl.uniqueIdentifierDropdownItems.isNotEmpty) {
          final firstItem = ctrl.uniqueIdentifierDropdownItems.first;
          final allocationAssetName = firstItem['assetName']?.toString() ?? '';
          if (allocationAssetName.isNotEmpty) {
            assetTypeName = allocationAssetName;
          }
        }

        final requestStatus = requestDetails.status.toLowerCase().trim();
        final repairStatus = ctrl.repairRequestStatus?.toLowerCase().trim() ?? '';

        final hasRepairData = ctrl.hasExistingData;
        
        final isRepaired = repairStatus == 'repaired' || requestStatus == 'repaired';
        
        final isInProgress = repairStatus == 'in_progress' || 
                           repairStatus == 'inprogress' || 
                           repairStatus == 'in progress' ||
                           requestStatus == 'in_progress' ||
                           requestStatus == 'inprogress' ||
                           requestStatus == 'in progress';

        final isReadOnly = isRepaired || isInProgress;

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
                    _buildAssetsField(ctrl,
                        requestDetails.items.first.quantity, isReadOnly),
                    20.height,
                    _buildTechnicianField(ctrl, isReadOnly),
                    20.height,
                    _buildIssueDescriptionField(ctrl, isReadOnly),
                    20.height,
                    _buildEstimateTimeField(ctrl, isReadOnly),
                    20.height,
                    _buildEstimateCostField(ctrl, isReadOnly),
                    20.height,
                    _buildPartsRequiredField(ctrl, isReadOnly),
                    20.height,
                    _buildAssetConditionField(ctrl, isReadOnly),
                    20.height,
                    _buildWarrantyStatusField(ctrl, isReadOnly),
                  ],
                ),
                30.height,
                if (isRepaired)
                  const SizedBox.shrink()
                else if (isInProgress)
                  _buildMarkAsRepairedButton(ctrl)
                else
                  _buildSaveButton(ctrl),
                20.height
              ],
            ),
          ),
        );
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
          suffixIcon:const Icon(
            Icons.search,
            color: AppColors.textGreyColor,
          ),
        ),
      ],
    );
  }

Widget _buildTechnicianField(
    RepairManagerActionController controller, bool isReadOnly) {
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
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: AppColors.textGreyColor.withValues(alpha:0.3),
              ),
            ),
          ),
          child: Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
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

  final dropdownItems = controller.allTechnicianItems;
  final query = controller.technicianSearchController.text.toLowerCase();
  
  final filteredItems = dropdownItems.where((item) {
    if (item['name'] == null) return false;
    final name = item['name'].toString().toLowerCase();
    return name.contains(query);
  }).toList();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CustomTextField(
        labelText: "Technician",
        controller: controller.technicianSearchController,
        hintText: "Search name",
        readOnly: isReadOnly,
        border: true,
        focusNode: controller.technicianFocusNode,
        onFieldTap: isReadOnly ? null : () {
          controller.toggleTechnicianVisibility();
        },
        onChanged: isReadOnly ? null : (val) {
          controller.setTechnicianVisibility(true);
          controller.onTechnicianSearchChanged(val);
        },
        suffixIcon: (!isReadOnly && controller.selectedTechnicianId != null)
    ? GestureDetector(
        onTap: () {
          controller.technicianSearchController.clear();
          controller.setTechnician(null);
          controller.loadAssetUsers();
          controller.update([controller.repairManagerActionKey]);
        },
        child: const Icon(
          Icons.close,
          color: AppColors.white,
          size: 20,
        ),
      )
    : GestureDetector(
        onTap: isReadOnly ? null : () {
          controller.toggleTechnicianVisibility();
        },
        child: Icon(
          controller.isTechnicianListVisible
              ? Icons.keyboard_arrow_up
              : Icons.keyboard_arrow_down,
          color: AppColors.white,
        ),
      ),
      ),
      if (controller.isTechnicianListVisible && !isReadOnly)
        Container(
          constraints: const BoxConstraints(maxHeight: 200),
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.parentBgColor.withValues(alpha: 0.3)),
          ),
          child: filteredItems.isEmpty
              ? SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Center(
                      child: Text(
                        "No technicians found",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.textGreyColor,
                        ),
                      ),
                    ),
                  ),
                )
              : ListView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            itemCount: filteredItems.length,
            itemBuilder: (context, index) {
              final item = filteredItems[index];
              final isSelected = item['id'].toString() == controller.selectedTechnicianId;
              
              return InkWell(
                onTap: () {
                  controller.setTechnician(
                    item['id'].toString(),
                    technicianName: item['name'].toString(),
                  );
                  controller.setTechnicianVisibility(false);
                  controller.technicianFocusNode.unfocus();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  color: isSelected ? AppColors.parentBgColor.withValues(alpha: 0.1) : Colors.transparent,
                  child: Text(
                    item['name'] ?? '',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
    ],
  );
}

  Widget _buildIssueDescriptionField(
      RepairManagerActionController controller, bool isReadOnly) {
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
        CustomTextField(
          controller: controller.issueDescriptionController,
          hintText: 'Issue Description',
          maxLines: 3,
          readOnly: isReadOnly,
          border: true,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return "Issue Description is required";
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildEstimateCostField(
      RepairManagerActionController controller, bool isReadOnly) {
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
          readOnly: isReadOnly,
          border: true,
          maxLines: 1,
        ),
      ],
    );
  }

  Widget _buildPartsRequiredField(
      RepairManagerActionController controller, bool isReadOnly) {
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
                    readOnly: isReadOnly,
                    border: true,
                    maxLines: 1,
                  ),
                ),
                if (index == controller.partsRequiredControllers.length - 1 &&
                    !isReadOnly)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: IconButton(
                      onPressed: () {
                        controller.addPartsRequiredField();
                      },
                      icon: const Icon(
                        Icons.add_circle_outline,
                        color: AppColors.parentBgColor,
                        size: 28,
                      ),
                      tooltip: 'Add another part',
                    ),
                  ),
                if (controller.partsRequiredControllers.length > 1 &&
                    !isReadOnly)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: IconButton(
                      onPressed: () {
                        controller.removePartsRequiredField(index);
                      },
                      icon: const Icon(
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
        }),
      ],
    );
  }

  Widget _buildAssetsField(
    RepairManagerActionController controller, int quantity, bool isReadOnly) {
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
      if (controller.isLoadingUniqueIdentifiers)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: AppColors.textGreyColor.withValues(alpha:0.3),
              ),
            ),
          ),
          child: Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.parentBgColor,
                ),
              ),
              12.width,
              Text(
                'Loading unique identifiers...',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: AppColors.textGreyColor,
                ),
              ),
            ],
          ),
        )
      else if (controller.uniqueIdentifierDropdownItems.isEmpty)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.textGreyColor.withValues(alpha:0.3),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 16,
                color: AppColors.textGreyColor,
              ),
              8.width,
              Text(
                'No assets available for this asset type',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: AppColors.textGreyColor,
                ),
              ),
            ],
          ),
        )
      else
        ...controller.selectedAssetIds.asMap().entries.map((entry) {
          final index = entry.key;
          final selectedId = entry.value;
          
          return Padding(
            padding: EdgeInsets.only(
              bottom: index < controller.selectedAssetIds.length - 1 ? 12 : 0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildUniqueIdentifierDropdown(
                    controller, 
                    isReadOnly,
                    index: index,
                    selectedValue: selectedId,
                  ),
                ),
                if (index == controller.selectedAssetIds.length - 1 &&
                    controller.canAddMoreAssets &&
                    !isReadOnly)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: IconButton(
                      onPressed: () {
                        controller.addAssetField();
                      },
                      icon: const Icon(
                        Icons.add_circle_outline,
                        color: AppColors.parentBgColor,
                        size: 28,
                      ),
                      tooltip: 'Add another asset',
                    ),
                  ),
                if (controller.selectedAssetIds.length > 1 && !isReadOnly)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: IconButton(
                      onPressed: () {
                        controller.removeAssetField(index);
                      },
                      icon: const Icon(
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
        })
    ],
  );
    }

  Widget _buildUniqueIdentifierDropdown(
  RepairManagerActionController controller, 
  bool isReadOnly, {
  int index = 0,
  String? selectedValue,
}) {
  final availableItems = controller.getAvailableIdentifiers(index);
  
  String? validSelectedValue = selectedValue;
  if (validSelectedValue != null) {
    final itemExists = availableItems.any(
      (item) => item['id']?.toString() == validSelectedValue.toString(),
    );
    if (!itemExists) {
      validSelectedValue = null;
    }
  }
  return isReadOnly
      ? AbsorbPointer(
          child: Opacity(
            opacity: 0.6,
            child: TitleDropdown(
              title: null,
              isDence: true,
              textStyle: AppTextStyle.largeNormalText.copyWith(
                color: AppColors.textGreyColor,
                fontSize: 14,
              ),
              items: availableItems,
              selectedValue: validSelectedValue,
              onChanged: null,
              hintTextColor: AppColors.white,
              hintText: "Select Unique Identifier ${index + 1}",
            ),
          ),
        )
      : TitleDropdown(
          title: null,
          isDence: true,
          textStyle: AppTextStyle.largeNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontSize: 14,
          ),
          items: availableItems,
          selectedValue: validSelectedValue,
          onChanged: (value) {
            if (value != null) {
              controller.setAsset(index, value);
            }
          },
          hintTextColor: AppColors.white,
          hintText: "Select Unique Identifier ${index + 1}",
          validator: index == 0 ? (value) {
            if (value == null || value.toString().isEmpty) {
              return "At least one asset selection is required";
            }
            return null;
          } : null,
          autovalidateMode: index == 0 ? AutovalidateMode.onUserInteraction : null,
        );
}

  Widget _buildEstimateTimeField(
      RepairManagerActionController controller, bool isReadOnly) {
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
          onTap: isReadOnly
              ? null
              : () async {
                  final DateTime? pickedDate =
                      await CalendarHelper.showCustomCalendar(
                    context: context,
                    initialDate:
                        controller.selectedEstimateTime ?? DateTime.now(),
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
              textColor: isReadOnly ? AppColors.textGreyColor : AppColors.white,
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

  Widget _buildAssetConditionField(
      RepairManagerActionController controller, bool isReadOnly) {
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
        CustomTextField(
          controller: controller.assetConditionController,
          maxLines: 3,
          readOnly: isReadOnly,
          border: true,
          hintText: 'Asset Condition',
        ),
      ],
    );
  }

  Widget _buildWarrantyStatusField(
      RepairManagerActionController controller, bool isReadOnly) {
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
        isReadOnly
            ? AbsorbPointer(
                child: Opacity(
                  opacity: 0.6,
                  child: TitleDropdown(
                    title: null,
                    isDence: true,
                    textStyle: AppTextStyle.largeNormalText.copyWith(
                      color: AppColors.textGreyColor,
                      fontSize: 14,
                    ),
                    items: controller.warrantyStatusOptions,
                    selectedValue: controller.selectedWarrantyStatus,
                    onChanged: null, 
                    hintTextColor: AppColors.white,
                    hintText: "Search warranty status",
                  ),
                ),
              )
            : TitleDropdown(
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
        label: controller.isMarkingAsRepaired
            ? 'Processing...'
            : 'Mark as Repaired',
        onPressed: controller.isMarkingAsRepaired
            ? null
            : () async {
                final success = await controller.markAsRepaired();
                if (success && mounted) {
                }
              },
        buttonColor: AppColors.parentBgColor,
        borderRadius: 10,
        height: 50,
      ),
    );
  }
}
