import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../controller/new_assets_controller.dart';
import '../controller/return_manager_action_controller.dart';

class ReturnManagerActionWidget extends StatefulWidget {
  final String requestId;
  final String? clientId;

  const ReturnManagerActionWidget({
    super.key,
    required this.requestId,
    this.clientId,
  });

  @override
  State<ReturnManagerActionWidget> createState() =>
      _ReturnManagerActionWidgetState();
}

class _ReturnManagerActionWidgetState extends State<ReturnManagerActionWidget> {
  final NewAssetsController newAssetsController =
      Get.find<NewAssetsController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        try {
          final controller = Get.find<ReturnManagerActionController>();
          final currentRequestId = newAssetsController.selectedAssetDetails?.assetRequestId;
          if (currentRequestId != widget.requestId || newAssetsController.selectedAssetDetails == null) {
            newAssetsController.getAssetRequestDetails(widget.requestId).then((_) {
              if (mounted) {
                controller.initializeData(widget.requestId);
              }
            });
          } else {
            controller.initializeData(widget.requestId);
          }
        } catch (e) {
          LoggerService.error('Error initializing return manager action widget: $e');
        }
      }
    });
  }

  @override
  void dispose() {
    try {
      final controller = Get.find<ReturnManagerActionController>();
      controller.clearData();
    } catch (e) {
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    try {
      final controller = Get.find<ReturnManagerActionController>();
      return GetBuilder<NewAssetsController>(
        id: newAssetsController.assetDetailsKey,
        builder: (newAssetsCtrl) {
          return GetBuilder<ReturnManagerActionController>(
            id: controller.returnManagerActionKey,
            builder: (ctrl) {
              if (newAssetsCtrl.isLoadingDetails || ctrl.isLoadingReturnData) {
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
            final assetTypeName = (assetCategory.subType != null && assetCategory.subType.toString().isNotEmpty)
                  ? '${assetCategory.name} - ${assetCategory.subType}'
                  : assetCategory.name;

            final requestStatus = requestDetails.status.toString().toLowerCase().trim();
            final returnStatus = ctrl.returnRequestStatus?.toLowerCase().trim() ?? '';

              final isInProgress = requestStatus == 'in_progress' ||
                  requestStatus == 'inprogress' ||
                  returnStatus == 'in_progress' ||
                  returnStatus == 'inprogress';

            final isReturned = requestStatus == 'returned' || returnStatus == 'returned';

              final isReadOnly = isInProgress || isReturned;


              return SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: ctrl.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Return',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                        ),
                      ),
                      30.height,

                      _buildAssetTypeField(assetTypeName.toString()),
                      20.height,
                      _buildAssetsField(
                        ctrl,
                        item.quantity,
                        requestDetails.allocations.isNotEmpty
                            ? requestDetails.allocations
                                .map((a) => (a.asset.uniqueIdentifier != null &&
                                        a.asset.uniqueIdentifier.isNotEmpty)
                                    ? a.asset.uniqueIdentifier
                                    : (a.asset.serialNumber != null &&
                                            a.asset.serialNumber!.isNotEmpty)
                                        ? a.asset.serialNumber!
                                        : 'Asset ID: ${a.asset.id}')
                                .join(', ')
                            : 'N/A',
                        isReadOnly,
                      ),
                      20.height,
                      _buildReasonField(ctrl, isReadOnly),
                      20.height,
                      _buildAssetConditionField(ctrl, isReadOnly),
                      30.height,
                      if (!isReadOnly) _buildSaveButton(ctrl),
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
  Widget _buildUniqueIdentifierDropdown(
    ReturnManagerActionController controller,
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

  final availableItems = controller.uniqueIdentifierDropdownItems.where((item) {
      final itemId = item['id']?.toString();
    if (itemId == validSelectedValue) return true; // Always show current selection
    return !controller.selectedAssetIds.any(
      (id) => id != null && id.toString() == itemId
    );
    }).toList();

    return IgnorePointer(
      ignoring: isReadOnly,
      child: TitleDropdown(
        title: null,
        isDence: true,
        textStyle: AppTextStyle.largeNormalText.copyWith(
          color: isReadOnly ? AppColors.textGreyColor : AppColors.white,
          fontSize: 14,
        ),
        items: availableItems.isEmpty
            ? controller.uniqueIdentifierDropdownItems
            : availableItems,
        selectedValue: validSelectedValue,
      onChanged: isReadOnly ? null : (value) { 
                if (value != null) {
          final requestDetails = newAssetsController.selectedAssetDetails;
                  final quantity = requestDetails?.items.first.quantity ?? 1;

                  controller.onAssetSelected(index, value, quantity);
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

  Widget _buildAssetsField(ReturnManagerActionController controller,
      int quantity, String uniqueIdentifier, bool isReadOnly) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'Unique Identifier ',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.textGreyColor,
            ),
            children: [
              const TextSpan(text: '*', style: TextStyle(color: Colors.red)),
              if (uniqueIdentifier != 'N/A')
                TextSpan(
                  text: ' ($uniqueIdentifier)',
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
            final selectedAssetId = entry.value;
            final isLastField = index == controller.selectedAssetIds.length - 1;
            final canAddMore = controller.selectedAssetIds.length < quantity;
            final isFieldEmpty =
                selectedAssetId == null || selectedAssetId.isEmpty;

            return Padding(
              padding: EdgeInsets.only(
                bottom: index < controller.selectedAssetIds.length - 1 ? 12 : 0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildUniqueIdentifierDropdown(
                        controller, index, selectedAssetId, isReadOnly),
                  ),
                  if (!isReadOnly &&
                      canAddMore &&
                      (isLastField && isFieldEmpty))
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

  Widget _buildReasonField(ReturnManagerActionController controller, bool isReadOnly) {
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
            controller: controller.reasonController,
            maxLines: null,
            readOnly: isReadOnly,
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

  Widget _buildAssetConditionField(ReturnManagerActionController controller, bool isReadOnly) {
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
            controller: controller.assetConditionController,
            maxLines: null,
            readOnly: isReadOnly,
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

  Widget _buildSaveButton(ReturnManagerActionController controller) {
    return SizedBox(
      width: double.infinity,
      child: PrimaryElevatedButton(
        label: controller.isSaving ? 'Saving...' : 'Save',
        onPressed: controller.isSaving
            ? null
            : () async {
                final success = await controller.saveReturnAssetRequestDetail();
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
}

