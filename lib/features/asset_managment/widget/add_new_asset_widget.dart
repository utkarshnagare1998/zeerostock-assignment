import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:dio/dio.dart';
import '../controller/new_assets_controller.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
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
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';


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
  bool canShowUserField = true;


  final TextEditingController assetSearchController = TextEditingController();
  final TextEditingController prioritySearchController = TextEditingController();
  final TextEditingController requestTypeSearchController = TextEditingController();
  final TextEditingController userSearchController = TextEditingController();

  final FocusNode assetFocusNode = FocusNode();
  final FocusNode priorityFocusNode = FocusNode();
  final FocusNode requestTypeFocusNode = FocusNode();
  final FocusNode userFocusNode = FocusNode();



  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<BottomNavBarController>()) {
      canShowUserField = Get.find<BottomNavBarController>()
          .hasPermissionAction('ASRT', 'on_behalf_of');
    }

    if (widget.isEditing) {
      if (controller.selectedAssetId != null) {
      String initialName = controller.assetsIdByName[controller.selectedAssetId] ??
          controller.selectedAssetName ?? '';
        assetSearchController.text = initialName;
      }
      if (controller.selectedPriority != null) {
      prioritySearchController.text = controller.capFirst(controller.selectedPriority ?? '');
      }
      if (controller.selectedRequestType != null) {
      requestTypeSearchController.text = controller.capFirst(controller.selectedRequestType ?? '');
      }
      if (controller.selectedUserName != null) {
        userSearchController.text = controller.selectedUserName!;
      }
      Future.delayed(Duration.zero, () {
        controller.getAssetUsersData();
        if (controller.selectedRequestType == 'retired' &&
            controller.selectedAssetId != null &&
            controller.retiredAssetsList.isEmpty) {
          controller.getAssetCategoryDetails(controller.selectedAssetId!,
              initialId: controller.selectedRetiredAssetId);
        }
      });
    } else {
      controller.clearData();
    requestTypeSearchController.text = controller.capFirst(controller.selectedRequestType ?? 'new');
      Future.delayed(Duration.zero, () {
        if (controller.userList.isEmpty) {
          controller.getAssetUsersData();
        }
      });
    }

    assetFocusNode.addListener(() {
      if (assetFocusNode.hasFocus) {
        controller.setVisibility('asset', true);
      } else {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) controller.setVisibility('asset', false);
        });
      }
    });

    priorityFocusNode.addListener(() {
      if (priorityFocusNode.hasFocus) {
        controller.setVisibility('priority', true);
      } else {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) controller.setVisibility('priority', false);
        });
      }
    });

    requestTypeFocusNode.addListener(() {
      if (requestTypeFocusNode.hasFocus) {
        controller.setVisibility('requestType', true);
      } else {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) controller.setVisibility('requestType', false);
        });
      }
    });

    userFocusNode.addListener(() {
      if (userFocusNode.hasFocus) {
        controller.setVisibility('user', true);
      } else {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) controller.setVisibility('user', false);
        });
      }
    });

    userSearchController.addListener(() {
    if (userSearchController.text != controller.selectedUserName) {
    }
    });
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
          Padding(
            padding:  EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
            child: Column(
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

                          if (canShowUserField)
                            GetBuilder<NewAssetsController>(
                              id: controller.listKey,
                              builder: (controller) {
                              final dropdownItems = controller.getUserListForDropdown;
                              final query = userSearchController.text.toLowerCase();
                              final filteredItems = dropdownItems.where((item) {
                                final name = item['name'].toString().toLowerCase();
                                  return name.contains(query);
                                }).toList();

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomTextField(
                                      labelText: "Select User",
                                      controller: userSearchController,
                                      hintText: "Select user",
                                      border: true,
                                      focusNode: userFocusNode,
                                      onFieldTap: () {
                                        controller.toggleVisibility('user');
                                        controller.getAssetUsersData();
                                      },
                                      onChanged: (val) {
                                        controller.onUserSearchChanged(val);
                                        controller.setVisibility('user', true);
                                      },
                                      validator: (value) {
                                       if (controller.selectedUserId == null || controller.selectedUserId!.isEmpty) {
                                          return "User selection is required";
                                        }
                                        return null;
                                      },
                                    suffixIcon: controller.selectedUserId != null
                                          ? GestureDetector(
                                              onTap: () {
                                                userSearchController.clear();
                                              controller.onUserSearchChanged('');
                                              controller.selectedUserId = null;
                                              controller.selectedUserName = null;
                                              controller.update([controller.listKey]);
                                              },
                                              child: const Icon(
                                                Icons.close,
                                                color: AppColors.white,
                                                size: 20,
                                              ),
                                            )
                                          : GestureDetector(
                                              onTap: () {
                                              controller.toggleVisibility('user');
                                              if (controller.isUserListVisible) {
                                                controller.getAssetUsersData();
                                                }
                                              },
                                              child: Icon(
                                                controller.isUserListVisible
                                                    ? Icons.keyboard_arrow_up
                                                    : Icons.keyboard_arrow_down,
                                                color: AppColors.white,
                                              ),
                                            ),
                                    ),
                                    if (controller.isUserListVisible)
                                      Container(
                                      constraints: const BoxConstraints(maxHeight: 200),
                                        margin: const EdgeInsets.only(top: 4),
                                        decoration: BoxDecoration(
                                          color: AppColors.cardBackgroundColor,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: AppColors.parentBgColor.withValues(alpha:0.3)),
                                        ),
                                        child: controller.isUserLoading
                                            ? const Center(
                                                child: Padding(
                                                  padding: EdgeInsets.all(16.0),
                                                child: CircularProgressIndicator(
                                                    color: AppColors.white,
                                                    strokeWidth: 2,
                                                  ),
                                                ),
                                              )
                                            : filteredItems.isEmpty
                                              ?  Padding(
                                                  padding:const EdgeInsets.symmetric(
                                                        vertical: 16),
                                                    child: Center(
                                                      child: Text(
                                                        'No users found',
                                                      style: AppTextStyle.hintStyle.copyWith(
                                                          color: AppColors.white),
                                                      ),
                                                    ),
                                                  )
                                                : ListView.builder(
                                                    shrinkWrap: true,
                                                    padding: EdgeInsets.zero,
                                                  itemCount: filteredItems.length,
                                                  itemBuilder: (context, index) {
                                                    final item = filteredItems[index];
                                                      return InkWell(
                                                        onTap: () {
                                                        userSearchController.text = item['name'];
                                                        controller.selectedUserId = item['id'].toString();
                                                        controller.selectedUserName = item['name'];
                                                        controller.setVisibility('user', false);
                                                        userFocusNode.unfocus();
                                                        controller.update([controller.listKey]);

                                                        if (controller.selectedRequestType != 'new' && controller.selectedAssetId != null) {
                                                          controller.getAllocationQuantityDetails(controller.selectedAssetId!);
                                                          }
                                                        },
                                                        child: Padding(
                                                        padding: const EdgeInsets.symmetric( horizontal: 16, vertical: 12),
                                                          child: Text(
                                                            item['name'] ?? '',
                                                          style:  AppTextStyle.hintStyle.copyWith( color: AppColors.white),
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          if (canShowUserField)
                          17.height,


                          // select asset
                          GetBuilder<NewAssetsController>(
                            id: controller.listKey,
                            builder: (controller) {
                              final dropdownItems = controller.getAssetList;
                              final query = assetSearchController.text.toLowerCase();
                              final filteredItems = dropdownItems.where((item) {
                                final name = item['name'].toString().toLowerCase();
                                return name.contains(query);
                              }).toList();

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomTextField(
                                    labelText: "Select Asset",
                                    controller: assetSearchController,
                                    hintText: "Select asset",
                                    border: true,
                                    focusNode: assetFocusNode,
                                    onFieldTap: () {
                                      controller.toggleVisibility('asset');
                                    },
                                    onChanged: (val) {
                                      controller.onAssetSearchChanged(val);
                                      controller.setVisibility('asset', true);
                                    },
                                    suffixIcon: controller.selectedAssetId != null
                                        ? GestureDetector(
                                            onTap: () {
                                              assetSearchController.clear();
                                              controller.onAssetSearchChanged('');
                                              controller.selectAsset(null);
                                              controller.update([controller.listKey]);
                                            },
                                            child: const Icon(
                                              Icons.close,
                                              color: AppColors.white,
                                              size: 20,
                                            ),
                                          )
                                        : GestureDetector(
                                            onTap: () {
                                              controller.toggleVisibility('asset');
                                            },
                                            child: Icon(
                                              controller.isAssetListVisible
                                                  ? Icons.keyboard_arrow_up
                                                  : Icons.keyboard_arrow_down,
                                              color: AppColors.white,
                                            ),
                                          ),
                                    validator: (value) {
                                      if (!controller.formSubmitted) {
                                        return null;
                                      }
                                      if (assetSearchController.text.trim().isEmpty) {
                                        return "Asset Selection is required";
                                      }
                                      return null;
                                    },
                                  ),
                                  if (controller.isAssetListVisible)
                                    Container(
                                      constraints: const BoxConstraints(maxHeight: 200),
                                      margin: const EdgeInsets.only(top: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.cardBackgroundColor,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: AppColors.parentBgColor.withValues(alpha:0.3)),
                                      ),
                                      child: controller.isLoading
                                          ? const Center(
                                              child: Padding(
                                                padding: EdgeInsets.all(16.0),
                                                child: CircularProgressIndicator(
                                                  color: AppColors.white,
                                                  strokeWidth: 2,
                                                ),
                                              ),
                                            )
                                          : filteredItems.isEmpty
                                              ?  Padding(
                                                  padding:const EdgeInsets.symmetric(
                                                      vertical: 16),
                                                  child: Center(
                                                    child: Text(
                                                      'No assets found',
                                                      style: AppTextStyle.hintStyle.copyWith(
                                                          color: AppColors.white),
                                                    ),
                                                  ),
                                                )
                                              : ListView.builder(
                                                  shrinkWrap: true,
                                                  padding: EdgeInsets.zero,
                                                  itemCount: filteredItems.length,
                                                  itemBuilder: (context, index) {
                                                    final item =
                                                        filteredItems[index];
                                                    return InkWell(
                                                      onTap: () {
                                                        assetSearchController
                                                            .text = item['name'];
                                                        controller.selectAsset(
                                                            item['id']
                                                                .toString());
                                                        controller
                                                                .quantityApiError =
                                                            null;
                                                        controller
                                                                .fetchedQuantity =
                                                            null;
                                                        controller.update(
                                                            [controller.listKey]);
                                                        if (controller
                                                                .selectedRequestType ==
                                                            'retired') {
                                                          if (controller
                                                                  .selectedAssetId !=
                                                              null) {
                                                            controller
                                                                .getAssetCategoryDetails(
                                                                controller
                                                                    .selectedAssetId!,
                                                                    initialId: controller
                                                                        .selectedRetiredAssetId);
                                                          }
                                                        } else if (controller
                                                                    .selectedRequestType !=
                                                                'new' &&
                                                            controller
                                                                    .selectedAssetId !=
                                                                null) {
                                                          controller
                                                              .getAllocationQuantityDetails(
                                                                  controller
                                                                      .selectedAssetId!);
                                                        }
                                                        controller.setVisibility(
                                                                'asset', false);
                                                        assetFocusNode.unfocus();
                                                      },
                                                      child: Padding(
                                                        padding: const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 16,
                                                                vertical: 12),
                                                        child: Text(
                                                          item['name'] ?? '',
                                                          style:  AppTextStyle.hintStyle.copyWith(
                                                              color:
                                                                  AppColors.white),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                    ),
                                ],
                              );
                            },
                          ),
                          20.height,

                          // select priority
                          GetBuilder<NewAssetsController>(
                            id: controller.listKey,
                            builder: (controller) {
                              final dropdownItems =
                                  controller.priorityDropdownItems;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomTextField(
                                    labelText: "Priority",
                                    controller: prioritySearchController,
                                    hintText: "Select priority",
                                    border: true,
                                    focusNode: priorityFocusNode,
                                    readOnly: true,
                                    textColor: AppColors.white,
                                    onFieldTap: () {
                                      controller.toggleVisibility('priority');
                                    },
                                    onChanged: null,
                                    suffixIcon: GestureDetector(
                                      onTap: () {
                                        controller.toggleVisibility('priority');
                                      },
                                      child: Icon(
                                        controller.isPriorityListVisible ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                        color: AppColors.white,
                                      ),
                                    ),
                                    validator: (value) {
                                      if (controller.selectedPriority == null) {
                                        return "Priority selection is required";
                                      }
                                      return null;
                                    },
                                  ),
                                  if (controller.isPriorityListVisible)
                                    Container(
                                      constraints: const BoxConstraints(maxHeight: 200),
                                      margin: const EdgeInsets.only(top: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.cardBackgroundColor,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                            color: AppColors.parentBgColor
                                                .withValues(alpha: 0.3)),
                                      ),
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        padding: EdgeInsets.zero,
                                        itemCount: dropdownItems.length,
                                        itemBuilder: (context, index) {
                                          final item = dropdownItems[index];
                                          final isSelected = item['id'] ==
                                              controller.selectedPriority;

                                          return InkWell(
                                            onTap: () {
                                              prioritySearchController.text =
                                                  item['name']!;
                                              controller.selectedPriority =
                                                  item['id']!;
                                              controller
                                                  .update([controller.listKey]);
                                              controller.setVisibility('priority', false);
                                              priorityFocusNode.unfocus();
                                            },
                                            child: Container(
                                              color: Colors.transparent,
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 16, vertical: 12),
                                              child: Text(
                                                item['name'] ?? '',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: isSelected
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                          17.height,

                          // Request Type
                          GetBuilder<NewAssetsController>(
                            id: controller.listKey,
                            builder: (controller) {
                              final dropdownItems =
                                  controller.requestTypeDropdownItems;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomTextField(
                                    labelText: "Request Type",
                                    controller: requestTypeSearchController,
                                    hintText: "Select request type",
                                    border: true,
                                    focusNode: requestTypeFocusNode,
                                    readOnly: true,
                                    textColor: AppColors.white,
                                    onFieldTap: () {
                                      controller.toggleVisibility('requestType');
                                    },
                                    onChanged: null,
                                    suffixIcon: GestureDetector(
                                      onTap: () {
                                        controller.toggleVisibility('requestType');
                                      },
                                      child: Icon(
                                        controller.isRequestTypeListVisible
                                            ? Icons.keyboard_arrow_up
                                            : Icons.keyboard_arrow_down,
                                        color: AppColors.white,
                                      ),
                                    ),
                                    validator: (value) {
                                      if (controller.selectedRequestType ==
                                          null) {
                                        return "Request type is required";
                                      }
                                      return null;
                                    },
                                  ),
                                  if (controller.isRequestTypeListVisible)
                                    Container(
                                      constraints:
                                          const BoxConstraints(maxHeight: 200),
                                      margin: const EdgeInsets.only(top: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.cardBackgroundColor,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                            color: AppColors.parentBgColor
                                                .withValues(alpha: 0.3)),
                                      ),
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        padding: EdgeInsets.zero,
                                        itemCount: dropdownItems.length,
                                        itemBuilder: (context, index) {
                                          final item = dropdownItems[index];
                                          final isSelected = item['id'] ==
                                              controller.selectedRequestType;

                                          return InkWell(
                                            onTap: () {
                                              requestTypeSearchController.text =
                                                  item['name']!;
                                              controller.selectedRequestType =
                                                  item['id']!;
                                              controller
                                                  .update([controller.listKey]);

                                              // Existing logic for quantity
                                              if (controller
                                                      .selectedRequestType ==
                                                  'new') {
                                                controller.quantityApiError =
                                                    null;
                                                controller.fetchedQuantity = null;
                                                controller
                                                    .update([controller.listKey]);
                                              } else if (controller
                                                      .selectedRequestType ==
                                                  'retired') {
                                                controller.quantityApiError =
                                                    null;
                                                controller.quantityController
                                                    .text = "1";
                                                controller.selectedQuantity = 1;
                                                controller.fetchedQuantity = null;
                                                if (controller.selectedAssetId !=
                                                    null) {
                                                  controller
                                                      .getAssetCategoryDetails(
                                                          controller
                                                              .selectedAssetId!,
                                                          initialId: controller
                                                              .selectedRetiredAssetId);
                                                }
                                              } else if (controller
                                                      .selectedAssetId !=
                                                  null) {
                                                controller
                                                    .getAllocationQuantityDetails(
                                                        controller
                                                            .selectedAssetId!);
                                              }

                                              controller.setVisibility('requestType', false);
                                              requestTypeFocusNode.unfocus();
                                            },
                                            child: Container(
                                              color: Colors.transparent,
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 16, vertical: 12),
                                              child: Text(
                                                item['name'] ?? '',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: isSelected
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),

                          20.height,
                          //Quantity

                          GetBuilder<NewAssetsController>(
                            id: controller.listKey,
                            builder: (controller) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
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
                                    enabled: controller.selectedRequestType != 'retired',
                                    style: AppTextStyle.smallNormalText.copyWith(
                                      color: AppColors.white,
                                      fontSize: 16,
                                    ),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(3),
                                    ],
                                    decoration: InputDecoration(
                                      errorText: controller.quantityApiError,
                                      errorMaxLines: 2,
                                      hintText: 'Enter Quantity ',
                                      hintStyle:
                                          AppTextStyle.smallNormalText.copyWith(
                                        color: AppColors.textGreyColor,
                                        fontSize: 14,
                                      ),
                                      fillColor:
                                          AppColors.white.withValues(alpha: 0.06),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: BorderSide(
                                          color: Colors.grey.withValues(alpha: 0.4),
                                        ),
                                      ),
                                      disabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: BorderSide(
                                          color: Colors.grey.withValues(alpha: 0.4),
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
                                        borderSide:
                                            const BorderSide(color: Colors.red),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide:
                                            const BorderSide(color: Colors.red),
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 12),
                                    ),
                                    onChanged: (value) {
                                      if (value.isEmpty) {
                                        controller.selectedQuantity = null;
                                        return;
                                      }

                                      final qty = int.tryParse(value);
                                      controller.selectedQuantity = qty;
                                    },
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Quantity is required';
                                      }

                                      final quantity = int.tryParse(value);
                                      if (quantity == null) {
                                        return 'Please enter a valid number';
                                      }

                                      if (quantity < 1) {
                                        return 'Quantity must be at least 1';
                                      }

                                      if (quantity > 100) {
                                        return 'Please enter quantity under 100';
                                      }

                                      if (controller.fetchedQuantity != null &&
                                          quantity >
                                              controller.fetchedQuantity!) {
                                        return 'Quantity cannot exceed allocated quantity of ${controller.fetchedQuantity}';
                                      }

                                      return null;
                                    },
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                  ),
                                  if (controller.selectedRequestType ==
                                      'retired') ...[
                                    17.height,
                                    TitleDropdown(
                                      title: "Select Asset to Retire",
                                      isDence: true,
                                      textStyle: AppTextStyle.largeNormalText
                                          .copyWith(color: AppColors.white),
                                      items: controller
                                              .retiredAssetDropdownItems.isEmpty
                                          ? [
                                              {
                                                "id": "",
                                                "name": "No data available",
                                                "enable": false,
                                              }
                                            ]
                                          : controller.retiredAssetDropdownItems,
                                      selectedValue: controller
                                                  .retiredAssetDropdownItems
                                                  .isEmpty ||
                                              controller.selectedRetiredAssetId ==
                                                  null ||
                                              !controller
                                                  .retiredAssetDropdownItems
                                                  .any((item) =>
                                                      item['id']?.toString() ==
                                                      controller
                                                          .selectedRetiredAssetId
                                                          .toString())
                                          ? null
                                          : controller.selectedRetiredAssetId,
                                      onChanged: (value) {
                                        if (value == null || value.isEmpty) {
                                          return;
                                        }
                                        controller.selectedRetiredAssetId =
                                            value.toString();
                                        controller.update([controller.listKey]);
                                      },
                                      isTitleRequired: true,
                                      hintTextColor: AppColors.white,
                                      isSearchable: false,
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
                                  ],
                                ],
                              );
                            },
                          ),

                          17.height,
                          //Description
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
                              fillColor: AppColors.white.withValues(alpha: 0.06),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: Colors.grey.withValues(alpha: 0.4),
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
          ),

          /// AppBar
          Positioned(
            top: 0,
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

  void _updateAssetRequest(
      NewAssetsController controller, String requestId) async {
    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final requesterId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      final updateData = {
        'asset_category_id': controller.selectedAssetId,
        'client_id': clientId,
        'requester_id': controller.originalRequesterId ??
            controller.selectedUserId ??
            requesterId,
        'user_id': controller.selectedUserId ?? requesterId,
        'description': controller.descriptionController.text.trim(),
        'priority': controller.selectedPriority,
        'request_type': controller.selectedRequestType,
        'quantity': controller.selectedQuantity ?? 1,
        'resolution_notes':
            controller.resolutionNotesController.text.trim().isEmpty
                ? "N/A"
                : controller.resolutionNotesController.text.trim(),
      };

      if (controller.selectedRequestType == 'retired' && controller.selectedRetiredAssetId != null) {
        updateData['asset_id'] = controller.selectedRetiredAssetId;
      }

      bool success = await controller.updateAssetRequest(requestId, updateData);

      if (success) {
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      }
    } catch (e) {
      String errorMsg = "Failed to update asset request";
      if (e is DioException) {
        if (e.response != null &&
            e.response?.data != null &&
            e.response?.data is Map) {
          errorMsg = e.response?.data['message'] ?? e.message ?? errorMsg;
        } else {
          errorMsg = e.message ?? errorMsg;
        }
      } else {
        errorMsg = e.toString().replaceAll("Exception:", "").trim();
      }
      ToastServices.error("Error", errorMsg);
    }
  }
}
