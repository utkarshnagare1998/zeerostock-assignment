import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../controller/new_assets_controller.dart';
import '../controller/replacement_manager_action_controller.dart';

class ReplacementManagerActionWidget extends StatefulWidget {
  final String requestId;
  final String? clientId;

  const ReplacementManagerActionWidget({
    super.key,
    required this.requestId,
    this.clientId,
  });

  @override
  State<ReplacementManagerActionWidget> createState() =>
      _ReplacementManagerActionWidgetState();
}

class _ReplacementManagerActionWidgetState extends State<ReplacementManagerActionWidget> {
  final NewAssetsController newAssetsController =
      Get.find<NewAssetsController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        try {
          final controller = Get.find<ReplacementManagerActionController>();
          final currentRequestId = newAssetsController.selectedAssetDetails?.assetRequestId;
          if (currentRequestId != widget.requestId || newAssetsController.selectedAssetDetails == null) {
            newAssetsController.getAssetRequestDetails(widget.requestId).then((_) {
              if (mounted) {
                controller.initializeData(widget.requestId, forceReload: true);
              }
            });
          } else {
            controller.initializeData(widget.requestId, forceReload: true);
          }
        } catch (e) {
          LoggerService.error('Error initializing replacement manager action widget: $e');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    try {
      final controller = Get.find<ReplacementManagerActionController>();
      return GetBuilder<NewAssetsController>(
        id: newAssetsController.assetDetailsKey,
        builder: (newAssetsCtrl) {
          return GetBuilder<ReplacementManagerActionController>(
            id: controller.replacementManagerActionKey,
            builder: (ctrl) {
              if (newAssetsCtrl.isLoadingDetails || ctrl.isLoadingReplacementData) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.parentBgColor,
                  ),
                );
              }

              final requestDetails = newAssetsCtrl.selectedAssetDetails;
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

              final requestStatus = requestDetails.status.toLowerCase().trim();
              final replacementStatus = ctrl.replacementRequestStatus?.toLowerCase().trim() ?? '';
                            final isReplaced = replacementStatus == 'replaced' || requestStatus == 'replaced';
                            final isInProgress = replacementStatus == 'in_progress' || 
                                   replacementStatus == 'inprogress' ||
                                   (replacementStatus.isEmpty && (requestStatus == 'in_progress' || requestStatus == 'inprogress'));

              final hasReplacementData = ctrl.hasExistingData;
              final isReadOnly = isInProgress || isReplaced || hasReplacementData;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: ctrl.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Manager Action',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                        ),
                      ),
                      30.height,

                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWideScreen = constraints.maxWidth > 800;
                          
                          if (isWideScreen) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _buildReplacementSection(
                                    ctrl, 
                                    assetTypeName, 
                                    item.quantity, 
                                    isReadOnly, 
                                    hasReplacementData, 
                                    isInProgress, 
                                    isReplaced
                                  ),
                                ),
                                16.width,
                                Expanded(
                                  child: _buildAllocationSection(
                                    requestDetails,
                                    item,
                                    assetTypeName,
                                    isReadOnly,
                                  ),
                                ),
                              ],
                            );
                          } else {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildReplacementSection(
                                  ctrl, 
                                  assetTypeName, 
                                  item.quantity, 
                                  isReadOnly, 
                                  hasReplacementData, 
                                  isInProgress, 
                                  isReplaced
                                ),
                                30.height,
                                _buildAllocationSection(
                                  requestDetails,
                                  item,
                                  assetTypeName,
                                  isReadOnly,
                                ),
                              ],
                            );
                          }
                        },
                      ),
                      30.height,
                      if (!hasReplacementData && !isInProgress && !isReplaced)
                        _buildSaveButton(ctrl),
                    ],
                  ),
                ),
              );
            },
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
          border: true,
          suffixIcon: const Icon(
            Icons.search,
            color: AppColors.textGreyColor,
          ),
        ),
      ],
    );
  }

  Widget _buildAssetsField(ReplacementManagerActionController controller, int quantity, bool isReadOnly) {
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
                  color: AppColors.textGreyColor.withOpacity(0.3),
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
                color: AppColors.textGreyColor.withOpacity(0.3),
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
                  'No unique identifiers available',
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
            final selectedAssetId = entry.value;
            final isLastField = index == controller.selectedAssetIds.length - 1;
            final canAddMore = controller.selectedAssetIds.length < quantity;

            return Padding(
              padding: EdgeInsets.only(
                bottom: index < controller.selectedAssetIds.length - 1 ? 12 : 0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildUniqueIdentifierDropdown(
                      controller, 
                      index, 
                      selectedAssetId,
                      isReadOnly
                    ),
                  ),
                  if (isLastField && canAddMore && !isReadOnly)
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
          }).toList(),
      ],
    );
  }

  Widget _buildUniqueIdentifierDropdown(
    ReplacementManagerActionController controller,
    int index,
    String? selectedAssetId,
    bool isReadOnly,
  ) {
    String? validSelectedValue = selectedAssetId;
    if (validSelectedValue != null && controller.uniqueIdentifierDropdownItems.isNotEmpty) {
      final itemExists = controller.uniqueIdentifierDropdownItems.any(
        (item) => item['id']?.toString() == validSelectedValue.toString(),
      );
      if (!itemExists) {
        validSelectedValue = null;
      }
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.greyTextColor,
          width: 1.2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: TitleDropdown(
        title: null,
        isDence: true,
        textStyle: AppTextStyle.largeNormalText.copyWith(
          color: AppColors.textGreyColor,
          fontSize: 14,
        ),
        items: controller.uniqueIdentifierDropdownItems,
        selectedValue: validSelectedValue,
        onChanged: isReadOnly ? null : (value) {
          if (value != null) {
            controller.selectedAssetIds[index] = value;
            controller.update([controller.replacementManagerActionKey]);
          }
        },
        hintTextColor: AppColors.white,
        hintText: "Select unique identifier",
        validator: (value) {
          if (value == null || value.toString().isEmpty) {
            return "Asset Selection is required";
          }
          return null;
        },
        autovalidateMode: AutovalidateMode.onUserInteraction,
      ),
    );
  }

  Widget _buildReasonField(ReplacementManagerActionController controller, bool isReadOnly) {
    return Column(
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
            border: Border.all(
              color: AppColors.greyTextColor,
              width: 1.2,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextFormField(
            key: ValueKey('reason_${controller.dataLoadKey}'),
            controller: controller.reasonController,
            maxLines: null,
            readOnly: isReadOnly,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: 'Reason',
              hintStyle: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.textGreyColor,
                fontSize: 14,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: const EdgeInsets.all(12),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return "Reason is required";
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAssetConditionField(ReplacementManagerActionController controller, bool isReadOnly) {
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
            border: Border.all(
              color: AppColors.greyTextColor,
              width: 1.2,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextFormField(
            key: ValueKey('condition_${controller.dataLoadKey}'),
            controller: controller.assetConditionController,
            maxLines: null,
            readOnly: isReadOnly,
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
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(ReplacementManagerActionController controller) {
    return SizedBox(
      width: double.infinity,
      child: PrimaryElevatedButton(
        label: controller.isSaving ? 'Saving...' : 'Save',
        onPressed: controller.isSaving
            ? null
            : () async {
                final success = await controller.saveReplacementAssetRequestDetail();
                if (success && context.mounted) {
                  context.push(AppRoutes.addAssetRequiestScreen);
                }
              },
        buttonColor: AppColors.parentBgColor,
        borderRadius: 10,
        height: 50,
      ),
    );
  }

  Widget _buildReplacementSection(
    ReplacementManagerActionController controller,
    String assetTypeName,
    int quantity,
    bool isReadOnly,
    bool hasReplacementData,
    bool isInProgress,
    bool isReplaced,
  ) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textGreyColor.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Replacement',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          20.height,

          _buildAssetTypeField(assetTypeName),
          20.height,

          _buildAssetsField(controller, quantity, isReadOnly),
          20.height,

          _buildReasonField(controller, isReadOnly),
          20.height,

          _buildAssetConditionField(controller, isReadOnly),
        ],
      ),
    );
  }

  Widget _buildAllocationSection(
    dynamic requestDetails,
    dynamic item,
    String assetTypeName,
    bool isReadOnly,
  ) {
    final allocations = requestDetails.allocations ?? [];
    final user = requestDetails.user;
    final userName = '${user.firstName} ${user.lastName}'.trim();
    
    final hasAllocations = allocations.isNotEmpty;
    final displayAssetType = hasAllocations 
        ? (allocations.first.asset.assetCategory.subType.isNotEmpty
            ? '${allocations.first.asset.assetCategory.name} - ${allocations.first.asset.assetCategory.subType}'
            : allocations.first.asset.assetCategory.name)
        : assetTypeName;
    
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textGreyColor.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Allocation',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          20.height,

          _buildUserField(userName),
          20.height,

          _buildAllocationAssetTypeField(displayAssetType),
          20.height,

          _buildAllocationAssetsField(allocations, item.quantity, isReadOnly),
          20.height,

          if (hasAllocations)
            _buildAssignedDateField(allocations.first.assignedDate)
          else
            _buildAssignedDatePlaceholder(),
          20.height,

          _buildNotesField(requestDetails.resolutionNotes, isReadOnly),
        ],
      ),
    );
  }

  Widget _buildUserField(String userName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'User ',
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
          hintText: userName,
          readOnly: true,
          border: true,
          suffixIcon: const Icon(
            Icons.search,
            color: AppColors.textGreyColor,
          ),
        ),
      ],
    );
  }

  Widget _buildAllocationAssetTypeField(String assetTypeName) {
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
          border: true,
          suffixIcon: const Icon(
            Icons.search,
            color: AppColors.textGreyColor,
          ),
        ),
      ],
    );
  }

  Widget _buildAllocationAssetsField(List allocations, int quantity, bool isReadOnly) {
    final hasAllocations = allocations.isNotEmpty;
    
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
                text: ' (Quantity: ${hasAllocations ? allocations.length : quantity})',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: AppColors.textGreyColor,
                ),
              ),
            ],
          ),
        ),
        8.height,
        if (hasAllocations)
          ...allocations.map((allocation) {
            final asset = allocation.asset;
            final uniqueIdentifier = asset.uniqueIdentifier.isNotEmpty
                ? asset.uniqueIdentifier
                : asset.serialNumber.isNotEmpty
                    ? asset.serialNumber
                    : asset.id;
            
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CustomTextField(
                hintText: uniqueIdentifier,
                readOnly: true,
                border: true,
                suffixIcon: const Icon(
                  Icons.search,
                  color: AppColors.textGreyColor,
                ),
              ),
            );
          }).toList()
        else
          CustomTextField(
            hintText: 'Select Unique Identifier',
            readOnly: true,
            border: true,
            suffixIcon: const Icon(
              Icons.search,
              color: AppColors.textGreyColor,
            ),
          ),
      ],
    );
  }

  Widget _buildAssignedDateField(DateTime assignedDate) {
    final DateFormat dateFormatter = DateFormat('MM/dd/yyyy');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'Assigned Date ',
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
          hintText: dateFormatter.format(assignedDate),
          readOnly: true,
          border: true,
          suffixIcon: const Icon(
            Icons.calendar_today,
            color: AppColors.textGreyColor,
          ),
        ),
      ],
    );
  }

  Widget _buildAssignedDatePlaceholder() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'Assigned Date ',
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
          hintText: 'Select date',
          readOnly: true,
          border: true,
          suffixIcon: const Icon(
            Icons.calendar_today,
            color: AppColors.textGreyColor,
          ),
        ),
      ],
    );
  }

  Widget _buildNotesField(dynamic resolutionNotes, bool isReadOnly) {
    final notesText = resolutionNotes?.toString() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Notes',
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
            border: Border.all(
              color: AppColors.greyTextColor,
              width: 1.2,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextFormField(
            initialValue: notesText,
            maxLines: null,
            readOnly: true,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: 'Notes',
              hintStyle: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.textGreyColor,
                fontSize: 14,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }
}



