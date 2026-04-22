import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/mic/calenadar_helper.dart';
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
  void dispose() {
    try {
      final controller = Get.find<ReplacementManagerActionController>();
      controller.clearData();
    } catch (e) {
    }
    super.dispose();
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
            if (newAssetsCtrl.isLoadingDetails || ctrl.isLoadingReplacementData || (ctrl.requestId == widget.requestId && ctrl.dataLoadKey == 0 && ctrl.hasExistingData)) {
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
            final assetTypeName = (assetCategory.subType != null && assetCategory.subType.isNotEmpty)
                  ? '${assetCategory.name} - ${assetCategory.subType}'
                  : assetCategory.name;

              final requestStatus = requestDetails.status.toLowerCase().trim();
            final replacementStatus = ctrl.replacementRequestStatus?.toLowerCase().trim() ?? '';

              final isReplaced = replacementStatus == 'replaced' ||
                  requestStatus == 'replaced' ||
                  (requestDetails.allocations.isNotEmpty);
              final isInProgress = replacementStatus == 'in_progress' ||
                  replacementStatus == 'inprogress';

              final hasReplacementData = ctrl.hasExistingData;
              final isReadOnly = isReplaced || isInProgress;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: ctrl.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                   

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
                                      assetTypeName.toString(),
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
                                  ctrl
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
                                ctrl
                              ),
                              ],
                            );
                          }
                        },
                      ),
                      30.height,
                      if (!isReplaced && !isInProgress)
                        _buildSaveButton(ctrl, item.quantity),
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
      
      if (isReadOnly && controller.selectedAssetIds.where((id) => id != null && id.toString().isNotEmpty).isNotEmpty)
          ...controller.selectedAssetIds
              .where((id) => id != null && id.toString().isNotEmpty)
              .map((selectedId) {
          final assetData = controller.uniqueIdentifierDropdownItems.firstWhere(
              (item) => item['id']?.toString() == selectedId,
              orElse: () => {'name': selectedId},
            );

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CustomTextField(
                hintText: assetData['name']?.toString() ?? selectedId ?? '',
                readOnly: true,
                border: true,
            
              ),
            );
          })
      
        else if (controller.isLoadingUniqueIdentifiers)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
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
      
        else if (!isReadOnly)
          Column(
            children: [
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
                          isReadOnly,
                          quantity,
                        ),
                      ),
                    if (isLastField && canAddMore && !isReadOnly && controller.uniqueIdentifierDropdownItems.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: IconButton(
                            onPressed: () {
                              controller.addAssetField(maxQuantity: quantity);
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
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ],
          )
      
        else
      const  CustomTextField(
            hintText: 'No assets selected',
            readOnly: true,
            border: true,
          suffixIcon:  Icon(
              Icons.info_outline,
              color: AppColors.textGreyColor,
            ),
          ),
      ],
    );
  }

  Widget _buildUniqueIdentifierDropdown(
    ReplacementManagerActionController controller,
    int index,
    String? selectedAssetId,
    bool isReadOnly,
    int quantity,
  ) {
    final dropdownItems = controller.uniqueIdentifierDropdownItems.isEmpty
        ? [
            {
              "id": "no_assets",
              "name": "No assets available for this asset type",
              "enable": false,
            }
          ]
        : controller.uniqueIdentifierDropdownItems;

    String? validSelectedValue = selectedAssetId;

  if (validSelectedValue != null && controller.uniqueIdentifierDropdownItems.isNotEmpty) {
      final itemExists = controller.uniqueIdentifierDropdownItems.any(
        (item) => item['id']?.toString() == validSelectedValue.toString(),
      );
      if (!itemExists) {
        validSelectedValue = null;
      }
    }

    final availableItems = controller.uniqueIdentifierDropdownItems.isEmpty
        ? dropdownItems
        : controller.uniqueIdentifierDropdownItems.where((item) {
            final itemId = item['id']?.toString();
            if (itemId == validSelectedValue) return true;
          return !controller.selectedAssetIds.any((id) => id != null && id.toString() == itemId);
          }).toList();

    return Container(

      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: TitleDropdown(
        title: null,
        isDence: true,
        textStyle: AppTextStyle.largeNormalText.copyWith(
          color: AppColors.textGreyColor,
          fontSize: 14,
        ),
        items: availableItems.isEmpty ? dropdownItems : availableItems,
        selectedValue: validSelectedValue,
      onChanged: isReadOnly || controller.uniqueIdentifierDropdownItems.isEmpty ? null : (value) {
                    if (value != null && value != "no_assets") {
                      controller.onAssetSelected(index, value, quantity);
                    }
                  },
        hintTextColor: AppColors.white,
        hintText: "Select unique identifier",
        validator: (value) {
          if (controller.uniqueIdentifierDropdownItems.isEmpty) {
            return null;
          }
          if (value == null || value.toString().isEmpty) {
            return "Asset Unique Identifier is required";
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
        TextFormField(
          key: ValueKey('reason_${controller.dataLoadKey}'),
          controller: controller.reasonController,
          maxLines: 5,
          minLines: 4,
          readOnly: isReadOnly,
          textAlign: TextAlign.start,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: isReadOnly ? AppColors.textGreyColor : AppColors.white,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: 'Reason',
            hintStyle: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.greyTextColor, width: 1.2),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.greyTextColor, width: 1.5),
              borderRadius: BorderRadius.circular(8),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color:AppColors.redColor, width: 1.2),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.redColor, width: 1.5),
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return "Reason is required";
            }
            return null;
          },
          autovalidateMode: AutovalidateMode.onUserInteraction,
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
        TextFormField(
          key: ValueKey('condition_${controller.dataLoadKey}'),
          controller: controller.assetConditionController,
          maxLines: 5,
          minLines: 4,
          readOnly: isReadOnly,
          textAlign: TextAlign.start,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: isReadOnly ? AppColors.textGreyColor : AppColors.white,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: 'Asset Condition',
            hintStyle: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.greyTextColor, width: 1.2),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.greyTextColor, width: 1.5),
              borderRadius: BorderRadius.circular(8),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 1.2),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
          autovalidateMode: AutovalidateMode.onUserInteraction,
        ),
      ],
    );
  }

  Widget _buildSaveButton(ReplacementManagerActionController controller, int quantity) {
    return SizedBox(
      width: double.infinity,
      child: PrimaryElevatedButton(
        label: controller.isSaving ? 'Saving...' : 'Save',
        onPressed: controller.isSaving
            ? null
            : () async {
                final success = await controller.saveReplacementAssetRequestDetail(
                  requiredQuantity: quantity,
                  allocationQuantity: quantity,
                );
                if (success && context.mounted) {
                  context.push(AppRoutes.addAssetRequestScreen);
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
          color: AppColors.textGreyColor.withValues(alpha:0.2),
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
    ReplacementManagerActionController controller,
  ) {
    final allocations = requestDetails.allocations ?? [];
    final user = requestDetails.user;
    final userName = '${user.firstName} ${user.lastName}'.trim();

    final hasAllocations = allocations.isNotEmpty;
    String displayAssetType = assetTypeName;

    if (hasAllocations) {
      try {
        final firstAllocation = allocations.first;
        if (firstAllocation is Map<String, dynamic>) {
          final asset = firstAllocation['asset'];
          if (asset != null) {
            final assetCategory = asset['asset_category'];
            if (assetCategory != null) {
              final name = assetCategory['name']?.toString() ?? '';
              final subType = assetCategory['sub_type']?.toString() ?? '';
             displayAssetType = (subType.isNotEmpty) ? '$name - $subType' : name;
            }
          }
        } else {
         displayAssetType = (firstAllocation.asset?.assetCategory?.subType != null && firstAllocation.asset?.assetCategory?.subType.isNotEmpty)
              ? '${firstAllocation.asset?.assetCategory?.name} - ${firstAllocation.asset?.assetCategory?.subType}'
              : firstAllocation.asset?.assetCategory?.name ?? '';
        }
      } catch (e) {
        LoggerService.error('Error getting asset type from allocation: $e');
      }
    }

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
        color: AppColors.textGreyColor.withValues(alpha:0.2),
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

          _buildAssetImageSection(controller, isReadOnly),
          20.height,

          _buildUserField(userName),
          20.height,

          _buildAllocationAssetTypeField(displayAssetType),
          20.height,

        _buildAllocationAssetsField(controller, allocations, item.quantity, isReadOnly),
          20.height,

        _buildAssignedDateField(controller, _getAssignedDate(allocations), isReadOnly),
          20.height,

          _buildNotesField(controller, isReadOnly),
        ],
      ),
    );
  }

  DateTime? _getAssignedDate(List allocations) {
    if (allocations.isEmpty) return null;
    try {
      final first = allocations.first;
      if (first is Map<String, dynamic>) {
        final dateStr = first['assigned_date']?.toString();
        if (dateStr != null) return DateTime.parse(dateStr);
      } else {
        return first.assignedDate;
      }
    } catch (e) {
      return null;
    }
    return null;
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
  Widget _buildAllocationAssetsField(
      ReplacementManagerActionController controller,
      List allocations,
      int quantity,
  bool isReadOnly
) {
    final hasAllocations = (allocations.isNotEmpty);

    final hasAllocationData = controller.allocationSelectedAssetIds
            .any((id) => id != null && id.toString().trim().isNotEmpty) &&
        controller.selectedAssignedDate != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'Asset Unique Identifier ',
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
      
        if (isReadOnly && hasAllocations)
          ...allocations.map((allocation) {
            String uniqueIdentifier = 'Unknown';
            try {
              String? currentAssetId;
              if (allocation is Map<String, dynamic>) {
              currentAssetId = allocation['asset_id']?.toString() ?? allocation['asset']?['id']?.toString();
              } else {
              currentAssetId = allocation.assetId?.toString() ?? allocation.asset?.id?.toString();
              }

            if (controller.assetAllocationResponseModel != null && currentAssetId != null) {
              final datum = controller.assetAllocationResponseModel!.data.firstWhereOrNull(
                (d) => d.assetId == currentAssetId
              );
                if (datum != null && datum.asset.uniqueIdentifier!.isNotEmpty) {
                  uniqueIdentifier = datum.asset.uniqueIdentifier!.trim();
                }
              }

              if (uniqueIdentifier == 'Unknown') {
                if (allocation is Map<String, dynamic>) {
                  final asset = allocation['asset'];
                  if (asset != null) {
                   final uid = asset['unique_identifier']?.toString().trim() ?? '';
                   final serial = asset['serial_number']?.toString().trim() ?? '';
                    final id = asset['id']?.toString().trim() ?? '';

                    if (uid.isNotEmpty && uid != 'null') {
                      uniqueIdentifier = uid;
                    } else if (serial.isNotEmpty && serial != 'null') {
                      uniqueIdentifier = serial;
                    } else if (id.isNotEmpty && id != 'null') {
                      uniqueIdentifier = id;
                    }
                  }
                } else {
                  final asset = allocation.asset;
                  final uid = asset?.uniqueIdentifier?.toString().trim() ?? '';
                  final serial = asset?.serialNumber?.toString().trim() ?? '';
                  final id = asset?.id?.toString().trim() ?? '';

                  if (uid.isNotEmpty && uid != 'null') {
                    uniqueIdentifier = uid;
                  } else if (serial.isNotEmpty && serial != 'null') {
                    uniqueIdentifier = serial;
                  } else if (id.isNotEmpty && id != 'null') {
                    uniqueIdentifier = id;
                  }
                }
              }
            } catch (e) {
            LoggerService.error('Error extracting asset identifier from model: $e');
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CustomTextField(
                hintText: uniqueIdentifier,
                readOnly: true,
                border: true,
              ),
            );
          })
      
        else if (hasAllocationData && !isReadOnly)
          ...controller.allocationSelectedAssetIds
              .where((id) => id != null && id.toString().trim().isNotEmpty)
              .map((selectedId) {
          final assetData = controller.allocationAssetDropdownItems.firstWhere(
              (item) => item['id']?.toString() == selectedId,
              orElse: () => {'name': selectedId},
            );

            final assetName = assetData['name']?.toString().trim() ??
                selectedId?.toString().trim() ??
                'Unknown Asset';

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CustomTextField(
                hintText: assetName,
                readOnly: true,
                border: true,
              ),
            );
          })
      
        else if (!isReadOnly && !hasAllocationData)
          Column(
            children: [
              if (controller.isLoadingReplacementData &&
                  controller.allocationAssetDropdownItems.isEmpty)
                Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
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
                        'Loading available assets...',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 14,
                          color: AppColors.textGreyColor,
                        ),
                      ),
                    ],
                  ),
                )
            
              else
              ...controller.allocationSelectedAssetIds.asMap().entries.map((entry) {
                  final index = entry.key;
                  final selectedAssetId = entry.value;
                final isLastField = index == controller.allocationSelectedAssetIds.length - 1;
                final canAddMore = controller.allocationSelectedAssetIds.length < quantity;

                  return Padding(
                    padding: EdgeInsets.only(
                    bottom: index < controller.allocationSelectedAssetIds.length - 1 ? 12 : 0,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildAllocationAssetDropdown(
                            controller,
                            index,
                            selectedAssetId,
                            quantity,
                            isReadOnly,
                          ),
                        ),
                      
                        if (isLastField && canAddMore)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: IconButton(
                              onPressed: () {
                                controller.addAllocationAssetField(quantity);
                              },
                              icon: const Icon(
                                Icons.add_circle_outline,
                                color: AppColors.parentBgColor,
                                size: 28,
                              ),
                              tooltip: 'Add another asset',
                            ),
                          ),
                      
                        if (controller.allocationSelectedAssetIds.length > 1)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: IconButton(
                              onPressed: () {
                                controller.removeAllocationAssetField(index);
                              },
                              icon: const Icon(
                                Icons.remove_circle_outline,
                                color: Colors.red,
                                size: 28,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
            
           
            ],
          )
      
        else
   const     CustomTextField(
            hintText: 'No assets selected',
            readOnly: true,
            border: true,
         
          ),
      ],
    );
  }

  Widget _buildAllocationAssetDropdown(
    ReplacementManagerActionController controller,
    int index,
    String? selectedAssetId,
    int quantity,
    bool isReadOnly,
  ) {
  final availableItems = controller.allocationAssetDropdownItems.where((item) {
      final itemId = item['id']?.toString();
    if (itemId == selectedAssetId) return true; // Always show current selection
    return !controller.allocationSelectedAssetIds.any(
      (id) => id != null && id.toString() == itemId
    );
    }).toList();

    String? validSelectedValue = selectedAssetId;
  if (validSelectedValue != null && !availableItems.any((item) => item['id']?.toString() == validSelectedValue)) {
      validSelectedValue = null;
    }

    return Container(
 
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: TitleDropdown(
        title: null,
        isDence: true,
        textStyle: AppTextStyle.largeNormalText.copyWith(
          color: AppColors.textGreyColor,
          fontSize: 14,
        ),
        items: availableItems,
        selectedValue: validSelectedValue,
      onChanged: isReadOnly ? null : (value) {
                controller.selectAllocationAsset(index, value, quantity);
              },
        hintTextColor: controller.allocationAssetDropdownItems.isEmpty
            ? AppColors.redColor
            : AppColors.white,
        hintText: controller.allocationAssetDropdownItems.isEmpty
            ? "No assets available for this asset type"
            : "Select Unique Identifier",
        validator: (value) {
          if (value == null || value.toString().isEmpty) {
            return "Asset Unique Identifier is required";
          }
          return null;
        },
        autovalidateMode: AutovalidateMode.onUserInteraction,
      ),
    );
  }
  Widget _buildAssignedDateField(ReplacementManagerActionController controller, DateTime? assignedDate, bool isReadOnly) {
    if (assignedDate != null && controller.assignedDateController.text.isEmpty) {
      final DateFormat dateFormatter = DateFormat('dd/MM/yyyy');
      controller.assignedDateController.text = dateFormatter.format(assignedDate);
      controller.selectedAssignedDate = assignedDate;
    }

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
        GestureDetector(
          onTap: isReadOnly
              ? null
              : () async {
                  final DateTime now = DateTime.now();
        final DateTime today = DateTime(now.year, now.month, now.day); // Start of today

        final DateTime? pickedDate = await CalendarHelper.showCustomCalendar(
                    context: context,
                    initialDate: controller.selectedAssignedDate ?? now,
                    firstDate: DateTime(2000),
                    lastDate: today,
                    title: 'Select Assigned Date',
                  );
                  if (pickedDate != null) {
                    controller.setAssignedDate(pickedDate);
                  }
                },
          child: AbsorbPointer(
            child: CustomTextField(
              controller: controller.assignedDateController,
              hintText: 'Select date',
              readOnly: true,
              border: true,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Assigned Date is required";
                }
                return null;
              },
              autovalidateMode: AutovalidateMode.onUserInteraction,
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

 Widget _buildNotesField(ReplacementManagerActionController controller, bool isReadOnly) {
    String notesText = '';

    if (controller.allocationDetailData != null) {
    notesText = controller.allocationDetailData!.data.notes ;
    } else {
      final requestDetails = newAssetsController.selectedAssetDetails;
      if (requestDetails != null) {
        if (requestDetails.allocations.isNotEmpty) {
          notesText = requestDetails.resolutionNotes ?? '';
        } else if (requestDetails.resolutionNotes != null) {
          notesText = requestDetails.resolutionNotes.toString();
        }
      }
    }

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
        TextFormField(
          key: ValueKey('notes_${controller.dataLoadKey}'),
          controller: controller.notesController,
          maxLines: 5,
          minLines: 4,
          readOnly: isReadOnly,
          textAlign: TextAlign.start,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: isReadOnly ? AppColors.textGreyColor : AppColors.white,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: 'Notes',
            hintStyle: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 14,
            ),
            enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: AppColors.greyTextColor, width: 1.2),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: AppColors.greyTextColor, width: 1.5),
              borderRadius: BorderRadius.circular(8),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 1.2),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
          autovalidateMode: AutovalidateMode.onUserInteraction,
        ),
      ],
    );
  }

 Widget _buildAssetImageSection(ReplacementManagerActionController controller, bool isReadOnly) {
    final hasExistingImage = controller.allocationImageUrl != null &&
        controller.allocationImageUrl!.isNotEmpty;
    final hasNewImage = controller.selectedImageFile != null;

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
        onTap: isReadOnly ? null : () async {
                  await controller.pickImage(context);
                },
          child: Container(
            width: double.infinity,
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.textGreyColor.withValues(alpha: 0.3),
              ),
            ),
            child: hasNewImage
                ? Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: kIsWeb
                            ? Image.network(
                                controller.selectedImageFile!.path,
                                width: double.infinity,
                                height: 150,
                                fit: BoxFit.cover,
                              )
                            : Image.file(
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
                : hasExistingImage
                    ? Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              controller.allocationImageUrl!,
                              width: double.infinity,
                              height: 150,
                              fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Center(
                                  child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                        : null,
                                    color: AppColors.parentBgColor,
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                               const   Icon(
                                      Icons.broken_image,
                                      size: 40,
                                      color: AppColors.textGreyColor,
                                    ),
                                    8.height,
                                    Text(
                                      'Failed to load image',
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                        fontSize: 12,
                                        color: AppColors.textGreyColor,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                     const   Icon(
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



