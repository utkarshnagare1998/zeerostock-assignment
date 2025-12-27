import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/mic/calenadar_helper.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../controller/new_asset_manager_action_controller.dart';
import '../controller/new_assets_controller.dart';

class NewAssetManagerActionWidget extends StatelessWidget {
  final String requestId;
  final String? clientId;

  const NewAssetManagerActionWidget({
    super.key,
    required this.requestId,
    this.clientId,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NewAssetManagerActionController>();
    final newAssetsController = Get.find<NewAssetsController>();

    if (controller.requestId != requestId) {
      controller.initializeData(requestId);
    }

    return GetBuilder<NewAssetManagerActionController>(
      id: controller.managerActionKey,
      builder: (ctrl) {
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

        if (!ctrl.areAllLevelsCompleted()) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 60,
                  color: AppColors.textGreyColor,
                ),
                20.height,
                Text(
                  'All workflow levels must be completed',
                  textAlign: TextAlign.center,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 14,
                    color: AppColors.textGreyColor,
                  ),
                ),
              ],
            ),
          );
        }

        final item = requestDetails.items.first;
        final quantity = item.quantity;
        final user = requestDetails.user;
        final userName = '${user.firstName} ${user.lastName}'.trim();
        final assetCategory = item.assetCategory;
        final assetTypeName = assetCategory.subType.isNotEmpty
            ? '${assetCategory.name} - ${assetCategory.subType}'
            : assetCategory.name;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: ctrl.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Allocation',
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
                    _buildAssetImageSection(),
                    20.height,

                    _buildUserField(userName),
                    20.height,

                    _buildAssetTypeField(assetTypeName),
                    20.height,

                    _buildAssignedDateField(ctrl, context),
                    20.height,

                    _buildAssetsField(ctrl, quantity),
                    20.height,

                    _buildNotesField(ctrl),
                  ],
                ),

                30.height,

                _buildSaveButton(ctrl),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAssetImageSection() {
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
        Container(
          width: double.infinity,
          height: 150,
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.textGreyColor.withOpacity(0.3),
            ),
          ),
          child: Column(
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
      ],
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
          suffixIcon: Icon(
            Icons.search,
            color: AppColors.textGreyColor,
          ),
        ),
      ],
    );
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

  Widget _buildNotesField(NewAssetManagerActionController controller) {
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
            border: Border(
              bottom: BorderSide(
                color: AppColors.textGreyColor.withOpacity(0.3),
                width: 1,
              ),
            ),
          ),
          child: TextFormField(
            controller: controller.notesController,
            maxLines: null,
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
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAssignedDateField(
    NewAssetManagerActionController controller,
    BuildContext context,
  ) {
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
          onTap: () async {
            final DateTime? pickedDate = await CalendarHelper.showCustomCalendar(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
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

  Widget _buildAssetsField(
    NewAssetManagerActionController controller,
    int quantity,
  ) {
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
        ...controller.selectedAssets.asMap().entries.map((entry) {
          final index = entry.key;
          final selectedAsset = entry.value;

          return Padding(
            padding: EdgeInsets.only(
                bottom: index < controller.selectedAssets.length - 1 ? 12 : 0),
            child: Row(
              children: [
                Expanded(
                  child: _buildAssetDropdown(controller, index, selectedAsset),
                ),
                if (quantity > 1 &&
                    controller.selectedAssets.length < quantity &&
                    index == controller.selectedAssets.length - 1)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: IconButton(
                      onPressed: () {
                        controller.addAssetDropdown(quantity);
                      },
                      icon: Icon(
                        Icons.add_circle_outline,
                        color: AppColors.parentBgColor,
                        size: 28,
                      ),
                      tooltip: 'Add another asset',
                    ),
                  ),
                if (controller.selectedAssets.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: IconButton(
                      onPressed: () {
                        controller.removeAssetDropdown(index);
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

        if (controller.assetDropdownItems.isEmpty &&
            !controller.isLoadingAssets)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'No assets available for this asset type',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: AppColors.textGreyColor,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAssetDropdown(
    NewAssetManagerActionController controller,
    int index,
    String? selectedValue,
  ) {
    final dropdownItems = controller.assetDropdownItems.isNotEmpty
        ? controller.assetDropdownItems
        : [
            {
              "id": "NA",
              "name": "No unique identifier found",
              "enable": false
            }
          ];

    return TitleDropdown(
      title: index == 0 ? null : 'Asset ${index + 1}',
      isDence: true,
      textStyle: AppTextStyle.largeNormalText.copyWith(
        color: AppColors.textGreyColor,
        fontSize: 14,
      ),
      items: dropdownItems,
      selectedValue: selectedValue,
      onChanged: (value) {
        controller.selectAsset(index, value);
      },
      hintTextColor: AppColors.white,
      hintText: "Select Unique Identifier",
      validator: (value) {
        if (value == null) {
          return "Asset Selection is required";
        }
        return null;
      },
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }

  Widget _buildSaveButton(NewAssetManagerActionController controller) {
    return SizedBox(
      width: double.infinity,
      child: PrimaryElevatedButton(
        label: controller.isSaving ? 'Saving...' : 'Save',
        onPressed: controller.isSaving
            ? null
            : () async {
                if (controller.formKey.currentState?.validate() ?? false) {
                  await controller.saveAllocations();
                }
              },
        buttonColor: AppColors.parentBgColor,
        borderRadius: 10,
        height: 50,
      ),
    );
  }
}
