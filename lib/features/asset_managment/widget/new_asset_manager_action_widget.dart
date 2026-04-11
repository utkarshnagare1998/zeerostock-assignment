import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import './retired_manager_action_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/mic/calenadar_helper.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../controller/assets_requiest_controller.dart';
import '../controller/new_asset_manager_action_controller.dart';
import '../controller/new_assets_controller.dart';
import 'repair_manager_action_widget.dart';
import 'return_manager_action_widget.dart';
import 'replacement_manager_action_widget.dart';
import '../repo/asset_checkout_repo.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';

class NewAssetManagerActionWidget extends StatefulWidget {
  final String requestId;
  final String? clientId;

  const NewAssetManagerActionWidget({
    super.key,
    required this.requestId,
    this.clientId,
  });

  @override
  State<NewAssetManagerActionWidget> createState() =>
      _AllocationScreenWidgetState();
}

class _AllocationScreenWidgetState extends State<NewAssetManagerActionWidget> {
  late final NewAssetManagerActionController managerController;
  final AssetsController assetsController = Get.find<AssetsController>();
  final NewAssetsController newAssetsController =
      Get.find<NewAssetsController>();

  @override
  void initState() {
    super.initState();
    managerController = Get.find<NewAssetManagerActionController>();
    _fetchAssetDetails();
  }

  Future<void> _fetchAssetDetails() async {
    final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    final repo = NewAssetCheckoutRepo();
    final response = await repo.getAssetDetailsData(
      clientId: clientId ?? '',
      requestId: widget.requestId,
    );

    if (response != null) {
      newAssetsController.selectedAssetDetails = response.request;
      newAssetsController.update([newAssetsController.assetDetailsKey]);
      managerController.initializeData(widget.requestId);
      managerController.update([managerController.managerActionKey]);
    } else {
      managerController.initializeData(widget.requestId);
      managerController.update([managerController.managerActionKey]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NewAssetManagerActionController>(
      id: managerController.managerActionKey,
      builder: (controller) {
        final requestDetails = newAssetsController.selectedAssetDetails;
        if (requestDetails == null || requestDetails.items.isEmpty) {
          return const DataNotFoundButtonWidget(
            title: 'No request details available',
            des: '',
            buttonActive: false,
          );
        }

        if (!controller.areAllLevelsCompleted()) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
             const   Icon(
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

      final requestType = (requestDetails.requestType).toLowerCase().trim();
        if (requestType == 'repair') {
          return RepairManagerActionWidget(
            requestId: widget.requestId,
            clientId: widget.clientId,
          );
        }

        if (requestType == 'return') {
          return ReturnManagerActionWidget(
            requestId: widget.requestId,
            clientId: widget.clientId,
          );
        }

        if (requestType == 'replacement') {
          return ReplacementManagerActionWidget(
            requestId: widget.requestId,
            clientId: widget.clientId,
          );
        }

        if (requestType == 'retired') {
          return RetiredManagerActionWidget(
            requestId: widget.requestId,
            clientId: widget.clientId.toString(),
          );
        }


        if (controller.isLoadingAllocation) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.parentBgColor,
            ),
          );
        }

        final bool isReadOnly = (controller.allocationData != null &&
                              controller.allocationData!.success) || (requestDetails.status.toLowerCase() == 'allocated');

        final item = requestDetails.items.first;
        final quantity = item.quantity;

        String userName;
        if (isReadOnly && controller.allocationData != null) {
          final allocationUser = controller.allocationData!.data.user;
        userName = '${allocationUser.firstName } ${allocationUser.lastName }'.trim() ;
          if (userName.isEmpty) userName = 'Unknown User';
        } else {
          final user = requestDetails.user;
          userName = '${user.firstName } ${user.lastName }'.trim();
          if (userName.isEmpty) userName = 'Unknown User';
        }

        final assetCategory = item.assetCategory;
      final assetTypeName = (assetCategory.subType?.toString() ?? '').trim().isNotEmpty
            ? '${assetCategory.name} - ${assetCategory.subType}'
            : (assetCategory.name);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: controller.formKey,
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
                    _buildAssetImageSection(controller, isReadOnly: isReadOnly),
                    20.height,

                    _buildUserField(userName),
                    20.height,

                    _buildAssetTypeField(assetTypeName),
                    20.height,

                    _buildAssignedDateField(controller, isReadOnly: isReadOnly),
                    20.height,

                  _buildAssetsField(controller, quantity, isReadOnly: isReadOnly),
                    20.height,

                    _buildNotesField(controller, isReadOnly: isReadOnly),
                  ],
                ),

                30.height,

                if (!isReadOnly) _buildSaveButton(controller),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAssetImageSection(
    NewAssetManagerActionController controller, {
    bool isReadOnly = false,
  }) {
    String? displayImageUrl;
    if (isReadOnly && controller.allocationData != null) {
      final String? presignedUrl = controller.allocationData!.data.presignedImageUrl?.toString();
      final String? imgUrl = controller.allocationData!.data.imageUrl?.toString();
      
      if (presignedUrl != null && presignedUrl.trim().isNotEmpty && presignedUrl.trim() != 'null') {
        displayImageUrl = presignedUrl;
      } else if (imgUrl != null && imgUrl.trim().isNotEmpty && imgUrl.trim() != 'null') {
        displayImageUrl = imgUrl;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Asset Image ',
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
                color: AppColors.textGreyColor.withValues(alpha:0.3),
              ),
            ),
            child: isReadOnly && displayImageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      displayImageUrl,
                      width: double.infinity,
                      height: 150,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.parentBgColor,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: AppColors.cardBackgroundColor,
                          child: const Icon(
                            Icons.broken_image,
                            color: AppColors.textGreyColor,
                            size: 40,
                          ),
                        );
                      },
                    ),
                  )
                : controller.selectedImageFile != null && !isReadOnly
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
                          if (!isReadOnly)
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
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                          isReadOnly ? Icons.image_not_supported : Icons.upload_file,
                            size: 40,
                            color: AppColors.textGreyColor,
                          ),
                          8.height,
                          Text(
                            isReadOnly ? 'No Image' : 'Upload Image',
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

  Widget _buildNotesField(
    NewAssetManagerActionController controller, {
    bool isReadOnly = false,
  }) {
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
      
        if (isReadOnly)
          Container(
            constraints: const BoxConstraints(
              minHeight: 100,
              maxHeight: 200,
            ),
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.greyTextColor,
              ),
            ),
            child: SingleChildScrollView(
              child: Text(
                controller.notesController.text.isNotEmpty
                    ? controller.notesController.text
                  : '---',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ),
          )
        else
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
              controller: controller.notesController,
              maxLines: null,
              readOnly: isReadOnly,
              enabled: !isReadOnly,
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
  Widget _buildAssignedDateField(
    NewAssetManagerActionController controller, {
    bool isReadOnly = false,
  }) {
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
      
        if (isReadOnly)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.greyTextColor,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    controller.assignedDateController.text.isNotEmpty
                        ? controller.assignedDateController.text
                        : 'No date selected',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 16,
                      color: AppColors.textGreyColor,
                    ),
                  ),
                ),
                Icon(
                  Icons.calendar_today,
                  color: AppColors.textGreyColor.withValues(alpha:0.5),
                ),
              ],
            ),
          )
        else
          GestureDetector(
            onTap: () async {
              final DateTime? pickedDate =
                  await CalendarHelper.showCustomCalendar(
                context: context,
                initialDate: controller.selectedAssignedDate ?? DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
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
                enabled: true,
                textColor: controller.assignedDateController.text.isNotEmpty
                    ? AppColors.white
                    : AppColors.textGreyColor,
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
    int quantity, {
    bool isReadOnly = false,
  }) {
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
              bottom: index < controller.selectedAssets.length - 1 ? 12 : 0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildAssetDropdown(
                    controller,
                    index,
                    selectedAsset,
                    quantity,
                    isReadOnly: isReadOnly,
                  ),
                ),
                if (!isReadOnly &&
                    quantity > 1 &&
                    controller.selectedAssets.length < quantity &&
                    index == controller.selectedAssets.length - 1)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: IconButton(
                      onPressed: () {
                        controller.addAssetDropdown(quantity);
                      },
                      icon: const Icon(
                        Icons.add_circle_outline,
                        color: AppColors.parentBgColor,
                        size: 28,
                      ),
                      tooltip: 'Add another asset',
                    ),
                  ),
                if (!isReadOnly && controller.selectedAssets.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: IconButton(
                      onPressed: () {
                        controller.removeAssetDropdown(index);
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

  Widget _buildAssetDropdown(
    NewAssetManagerActionController controller,
    int index,
    String? selectedValue,
    int quantity, {
    bool isReadOnly = false,
  }) {
 final dropdownItems = controller.assetDropdownItems
    .where((item) {
      final id = item["id"]?.toString();
      return !controller.selectedAssets.contains(id) || id == selectedValue;
    })
    .toList();
    if (dropdownItems.isEmpty) {
      dropdownItems.add({
        "id": "NA",
        "name": "No assets available for this asset type",
        "enable": false,
      });
    }

    return IgnorePointer(
      ignoring: isReadOnly,
      child: AbsorbPointer(
        absorbing: isReadOnly,
        child: Opacity(
          opacity: isReadOnly ? 0.6 : 1.0,
          child: TitleDropdown(
            isDence: true,
            textStyle: AppTextStyle.largeNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 14,
            ),
            items: dropdownItems,
            selectedValue: selectedValue,
      onChanged: isReadOnly ? null : (value) {
        
                    controller.selectAsset(index, value, quantity);
                  },
            hintTextColor: AppColors.white,
            hintText: "Select Unique Identifier",
      validator: isReadOnly ? null : (value) {
                    if (value == null) {
                      return "Asset Selection is required";
                    }
                    return null;
                  },
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
        ),
      ),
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
                await controller.saveAllocations();
                await newAssetsController.getAssetRequestDetails(widget.requestId);
              },
        buttonColor: AppColors.parentBgColor,
        borderRadius: 10,
        height: 50,
      ),
    );
  }

  Widget _buildAllocationInfoView(NewAssetManagerActionController controller) {
    final allocation = controller.allocationData!.data;
    final DateFormat dateFormatter = DateFormat('MM/dd/yyyy');
    
    String? displayImageUrl;
    final String? presignedUrl = allocation.presignedImageUrl?.toString();
    final String? imgUrl = allocation.imageUrl?.toString();
    
    if (presignedUrl != null && presignedUrl.trim().isNotEmpty && presignedUrl.trim() != 'null') {
      displayImageUrl = presignedUrl;
    } else if (imgUrl != null && imgUrl.trim().isNotEmpty && imgUrl.trim() != 'null') {
      displayImageUrl = imgUrl;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            'Allocation',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          30.height,

          Text(
            'Asset Image ',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.textGreyColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          12.height,
          if (displayImageUrl != null)
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: AppColors.cardBackgroundColor,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  displayImageUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.parentBgColor,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.cardBackgroundColor,
                      child: const Icon(
                        Icons.broken_image,
                        color: AppColors.textGreyColor,
                        size: 40,
                      ),
                    );
                  },
                ),
              ),
            )
          else
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: AppColors.cardBackgroundColor,
                border: Border.all(
                  color: AppColors.textGreyColor.withValues(alpha: 0.3),
                ),
              ),
              child: const Icon(
                Icons.image_not_supported,
                color: AppColors.textGreyColor,
                size: 40,
              ),
            ),
          24.height,

          _buildVerticalInfoField(
            label: 'User',
            value: '${allocation.user.firstName } ${allocation.user.lastName }'.trim().isEmpty 
                ? 'Unknown User'
                : '${allocation.user.firstName } ${allocation.user.lastName }'.trim(),
            isRequired: true,
          ),
          16.height,

          _buildVerticalInfoField(
            label: 'Assigned Date',
            value: controller.selectedAssignedDate != null
                ? dateFormatter.format(controller.selectedAssignedDate!)
                : 'N/A',
            isRequired: true,
          ),
          16.height,

          _buildVerticalInfoField(
            label: 'Asset Type',
            value: (allocation.asset.category.subType != null &&
                    (allocation.asset.category.subType?.trim() ?? '').isNotEmpty)
                ? '${allocation.asset.category.name } - ${allocation.asset.category.subType}'
                : (allocation.asset.category.name),
            isRequired: true,
          ),
          16.height,

          _buildVerticalInfoField(
            label: 'Assets (Quantity: 1)',
            value: (allocation.asset.uniqueIdentifier?.isNotEmpty ?? false)
                ? allocation.asset.uniqueIdentifier
                : allocation.asset.serialNumber ?? 'N/A',
            isRequired: true,
          ),
          16.height,

          Text(
            'Notes',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.textGreyColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          8.height,
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.textGreyColor.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              (allocation.notes?.isNotEmpty ?? false)
                  ? allocation.notes.toString()
                  : '---',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: (allocation.notes?.isNotEmpty ?? false)
                        ? AppColors.white
                        : AppColors.textGreyColor,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalInfoField({
    required String label,
    required String value,
    bool isRequired = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: AppColors.textGreyColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isRequired) ...[
              4.width,
              Text(
                '*',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        8.height,
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.textGreyColor.withValues(alpha:0.3),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 14,
                    color: AppColors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            '$label:',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 13,
              color: AppColors.textGreyColor,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 13,
              color: AppColors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAllocationImage(dynamic imageUrl) {
    if (imageUrl == null || imageUrl.toString().trim().isEmpty || imageUrl.toString().trim() == 'null') {
      return const SizedBox.shrink();
    }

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
        Container(
          width: double.infinity,
          height: 200,
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.textGreyColor.withValues(alpha:0.3),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              imageUrl.toString(),
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.parentBgColor,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                 const   Icon(
                      Icons.broken_image,
                      color: AppColors.textGreyColor,
                      size: 40,
                    ),
                    8.height,
                    Text(
                      'Failed to load image',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.textGreyColor,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.textGreyColor.withValues(alpha:0.1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.parentBgColor.withValues(alpha:0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppColors.parentBgColor,
              size: 20,
            ),
          ),
          12.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 12,
                    color: AppColors.textGreyColor,
                  ),
                ),
                4.height,
                Text(
                  value,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 14,
                    color: AppColors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
