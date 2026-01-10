import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/asset_managment/controller/new_assets_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/custom_drawer_widget.dart';
import '../../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';
import 'package:go_router/go_router.dart';

class AddNewAssetWidget extends StatefulWidget {
  final String? assetRequestId;
  final bool isEditing;
  const AddNewAssetWidget({super.key, this.assetRequestId, this.isEditing = false});

  @override
  State<AddNewAssetWidget> createState() => _AssignAssetWidgetState();
}

class _AssignAssetWidgetState extends State<AddNewAssetWidget> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final NewAssetsController controller = Get.find<NewAssetsController>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
} else {
      controller.clearData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      key: scaffoldKey,
      drawer: const CustomDrawer(),
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BackgroundImageWidget(
                mobileHeightFactor: 0.25,
                webHeight: 0.2,
                imagePath: AppImages.dashboardScreenBgImage,
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Text(
                  widget.isEditing ? "Update Asset Request" : "Add Asset Request",
                  style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
              ),
              5.height,
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Text(
                  widget.isEditing ? "Update the asset request information" : "Add the asset request information",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.textGreyColor,
                    fontSize: 15,
                  ),
                ),
              ),
              20.height,
              Expanded(
                child: Form(
                  key: formKey,
                  autovalidateMode: controller.formSubmitted
                      ? AutovalidateMode.always
                      : AutovalidateMode.disabled,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        25.height,

                        // select asset
                        GetBuilder<NewAssetsController>(
                          id: controller.listKey,
                          builder: (controller) {
                            final dropdownItems = controller.getAssetList;

                            final selectedValue = dropdownItems.any((e) =>
                                    e["id"] == controller.selectedAssetId)
                                ? controller.selectedAssetId
                                : null;

                            return TitleDropdown(
                              isDence: true,
                              title: "Select Asset ",
                              textStyle: AppTextStyle.largeNormalText
                                  .copyWith(color: AppColors.white),
                              items: controller.getAssetList,
                              selectedValue: selectedValue,
                              onChanged: (value) {
                                if (value == "NA") return;
                                controller.selectAsset(value.toString());
                                controller.quantityApiError = null;
                                controller.fetchedQuantity = null;
                                controller.update([controller.listKey]);
                                if (controller.selectedRequestType ==
                                    'retired') {
                                  if (controller.selectedAssetId != null) {
                                    controller.getAssetCategoryDetails(
                                        controller.selectedAssetId!);
                                  }
                                } else if (controller.selectedRequestType !=
                                        'new' &&
                                    controller.selectedAssetId != null) {
                                  controller.getAllocationQuantityDetails(
                                      controller.selectedAssetId!);
                                }
                              },
                              isTitleRequired: true,
                              hintTextColor: AppColors.white,
                              isSearchable: true,
                              hintText: "Select asset",
                              validator: (value) {
                                if (value == null) {
                                  return "Asset Selection is required";
                                }
                                return null;
                              },
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                            );
                          },
                        ),
                        20.height,

                        // request type removed; defaulting to 'new' in controller

                        // select priority
                        GetBuilder<NewAssetsController>(
                          id: controller.listKey,
                          builder: (controller) {
                            return TitleDropdown(
                              title: "Priority ",
                              isDence: true,
                              textStyle: AppTextStyle.largeNormalText
                                  .copyWith(color: AppColors.white),
                              items: controller.priorityDropdownItems,
                              selectedValue: controller.selectedPriority,
                              onChanged: (value) {
                                controller.selectedPriority = value.toString();
                                controller.update([controller.listKey]);
                              },
                              isTitleRequired: true,
                              hintTextColor: AppColors.white,
                              isSearchable: true,
                              hintText: "Select priority",
                              validator: (value) {
                                if (value == null) {
                                  return "priority selection is required";
                                }
                                return null;
                              },
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                            );
                          },
                        ),
                        17.height,
                        GetBuilder<NewAssetsController>(
                          id: controller.listKey,
                          builder: (controller) {
                            return TitleDropdown(
                              title: "Request Type ",
                              isDence: true,
                              textStyle: AppTextStyle.largeNormalText
                                  .copyWith(color: AppColors.white),
                              items: controller.requestTypeDropdownItems,
                              selectedValue: controller.selectedRequestType,
                              onChanged: (value) {
                                controller.selectedRequestType =
                                    value.toString();
                                controller.update([controller.listKey]);
                                if (controller.selectedRequestType == 'new') {
                                  controller.quantityApiError = null;
                                  controller.fetchedQuantity = null;
                                  controller.update([controller.listKey]);
                                } else if (controller.selectedRequestType ==
                                    'retired') {
                                  controller.quantityApiError = null;
                                  controller.quantityController.text = "1";
                                  controller.fetchedQuantity = null;
                                  if (controller.selectedAssetId != null) {
                                    controller.getAssetCategoryDetails(
                                        controller.selectedAssetId!);
                                  }
                                } else if (controller.selectedAssetId != null) {
                                  controller.getAllocationQuantityDetails(
                                      controller.selectedAssetId!);
                                }
                              },
                              isTitleRequired: true,
                              hintTextColor: AppColors.white,
                              isSearchable: false,
                              hintText: "Select request type",
                              validator: (value) {
                                if (value == null) {
                                  return "Request type is required";
                                }
                                return null;
                              },
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                            );
                          },
                        ),
                        20.height,

                        GetBuilder<NewAssetsController>(
                          id: controller.listKey,
                          builder: (controller) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (controller.selectedRequestType ==
                                    'retired') ...[
                                  TitleDropdown(
                                    title: "Select Asset to Retire",
                                    isDence: true,
                                    textStyle: AppTextStyle.largeNormalText
                                        .copyWith(color: AppColors.white),
                                    items: controller.retiredAssetDropdownItems,
                                    selectedValue:
                                        controller.selectedRetiredAssetId,
                                    onChanged: (value) {
                                      controller.selectedRetiredAssetId =
                                          value.toString();
                                      controller.update([controller.listKey]);
                                    },
                                    isTitleRequired: true,
                                    hintTextColor: AppColors.white,
                                    isSearchable: true,
                                    hintText: "Search and select asset",
                                    validator: (value) {
                                      if (value == null) {
                                        return "Asset selection is required for retire request";
                                      }
                                      return null;
                                    },
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                  ),
                                  17.height,
                                ],
                                Text(
                                  'Quantity',
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.white,
                                  ),
                                ),
                                8.height,
                                TextFormField(
                                  controller: controller.quantityController,
                                  keyboardType: TextInputType.number,
                                  enabled: controller.selectedRequestType !=
                                          'retired' &&
                                      controller.fetchedQuantity == null,
                                  readOnly: controller.fetchedQuantity != null,
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: AppColors.white,
                                    fontSize: 16,
                                  ),
                                  decoration: InputDecoration(
                                    errorText: controller.quantityApiError,
                                    errorMaxLines: 2,
                                    hintText: 'Enter Quantity',
                                    hintStyle:
                                        AppTextStyle.smallNormalText.copyWith(
                                      color: AppColors.textGreyColor,
                                      fontSize: 14,
                                    ),
                                    filled: true,
                                    fillColor:
                                        AppColors.white.withOpacity(0.06),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                        color: Colors.grey.withOpacity(0.4),
                                      ),
                                    ),
                                    disabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                        color: Colors.grey.withOpacity(0.2),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: AppColors.parentBgColor,
                                      ),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: Colors.red,
                                      ),
                                    ),
                                    focusedErrorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: Colors.red,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 12,
                                    ),
                                  ),
                                  onChanged: (value) {
                                    if (value.isEmpty) {
                                      controller.selectedQuantity = null;
                                    } else {
                                      controller.selectedQuantity =
                                          int.tryParse(value);
                                    }
                                  },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Quantity is required';
                                    }
                                    final quantity = int.tryParse(value);
                                    if (quantity == null) {
                                      return 'Please enter a valid number';
                                    }
                                    if (quantity <= 0) {
                                      return 'Quantity must be greater than 0';
                                    }
                                    if (controller.fetchedQuantity != null &&
                                        quantity !=
                                            controller.fetchedQuantity) {
                                      return 'Quantity cannot exceed allocated quantity of ${controller.fetchedQuantity}';
                                    }
                                    return null;
                                  },
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                ),
                              ],
                            );
                          },
                        ),

                        17.height,
                        Text(
                          'Description',
                          style: AppTextStyle.smallNormalText.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.white,
                          ),
                        ),
                        8.height,
                        TextFormField(
                          controller: controller.descriptionController,
                          maxLines: 4,
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: AppColors.white,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Enter Description',
                            hintStyle: AppTextStyle.smallNormalText.copyWith(
                              color: AppColors.textGreyColor,
                              fontSize: 14,
                            ),
                            filled: true,
                            fillColor: AppColors.white.withOpacity(0.06),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: Colors.grey.withOpacity(0.4),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: AppColors.parentBgColor,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                        ),
                        25.height,

                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: GetBuilder<NewAssetsController>(
                                  id: controller.applyButtonKey,
                                  builder: (controller) =>
                                      PrimaryElevatedButton(
                                    label: controller.isCreating
                                        ? (widget.isEditing ? 'Updating...' : 'Applying...')
                                        : (widget.isEditing ? 'Update' : 'Apply'),
                                    onPressed: controller.isCreating
                                        ? null
                                        : () {
                                            FocusScope.of(context).unfocus();

                                            controller.formSubmitted = true;
                                            controller.update(
                                                [controller.assetRequestKey]);
                                            if (formKey.currentState
                                                    ?.validate() ??
                                                false) {
                                              if (controller
                                                      .selectedAssetName ==
                                                  null) {
                                                ToastServices.error('Error',
                                                    'Please select an asset');
                                                return;
                                              }

                                              if (widget.isEditing && widget.assetRequestId != null) {
                                                controller.editingRequestId = widget.assetRequestId;
                                                _updateAssetRequest(controller, widget.assetRequestId!);
                                              } else {
                                                controller.createAssetRequest();
                                              }
                                            }
                                          },
                                    buttonColor: AppColors.parentBgColor,
                                    borderRadius: 10,
                                    height: 50,
                                  ),
                                ),
                              ),
                              16.height,
                              SizedBox(
                                width: double.infinity,
                                child: PrimaryOutlinedButton(
                                  onPressed: () {
                                    LocalStorageKeyStrings
                                        .appNavKey.currentContext
                                        ?.pop();
                                  },
                                  borderColor: AppColors.parentBgColor,
                                  textColor: AppColors.parentBgColor,
                                  label: 'Cancel',
                                ),
                              ),
                              20.height,
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          /// AppBar
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: HcNormalAppbarWidget(
              title: widget.isEditing ? 'Update Asset Request' : 'Create Asset Request',
            ),
          ),
        ],
      ),
    );
  }
  
  void _updateAssetRequest(NewAssetsController controller, String requestId) async {
    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final requesterId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
      
      final updateData = {
        'asset_category_id': controller.selectedAssetId,
        'client_id': clientId,
        'requester_id': requesterId,
        'description': controller.descriptionController.text.trim(),
        'priority': controller.selectedPriority,
        'request_type': controller.selectedRequestType,
        'quantity': controller.selectedQuantity ?? 1,
        'resolution_notes': controller.resolutionNotesController.text.trim().isEmpty
            ? "N/A"
            : controller.resolutionNotesController.text.trim(),
      };

      bool success = await controller.updateAssetRequest(requestId, updateData);
      
      if (success) {
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to update asset request: ${e.toString()}");
    }
  }
}
