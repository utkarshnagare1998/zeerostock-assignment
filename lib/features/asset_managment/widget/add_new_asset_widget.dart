import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
  const AddNewAssetWidget({super.key});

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
    controller.clearData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  "Add Asset Request",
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
                  "Add the asset request information",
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
                  child: Column(
                    children: [
                      Expanded(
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
                                  return TitleDropdown(
                                    isDence: true,
                                    title: "Select Asset *",
                                    textStyle: AppTextStyle.largeNormalText
                                        .copyWith(color: AppColors.white),
                                    items: controller.getAssetList,
                                    selectedValue: controller.selectedAssetId,
                                    onChanged: (value) {
                                      controller.selectAsset(value.toString());
                                    },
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

                              // select priority
                              GetBuilder<NewAssetsController>(
                                id: controller.listKey,
                                builder: (controller) {
                                  return TitleDropdown(
                                    title: "Priority *",
                                    isDence: true,
                                    textStyle: AppTextStyle.largeNormalText
                                        .copyWith(color: AppColors.white),
                                    items: controller.priorityDropdownItems,
                                    selectedValue: controller.selectedPriority,
                                    onChanged: (value) {
                                      controller
                                          .getPriorityText(value.toString());
                                    },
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
                              Text(
                                'Description',
                                style: AppTextStyle.smallNormalText.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.white,
                                ),
                              ),
                              Container(
                                constraints: const BoxConstraints(
                                  minHeight: 10,
                                  maxHeight: 80,
                                ),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Colors.grey,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: TextFormField(
                                  controller: controller.descriptionController,
                                  maxLines: 5,
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: AppColors.white,
                                    fontSize: 18,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Enter Description',
                                    hintStyle:
                                        AppTextStyle.smallNormalText.copyWith(
                                      color: AppColors.textGreyColor,
                                      fontSize: 15,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                  ),
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                ),
                              ),
                              15.height,

                              // Action Buttons
                              Container(
                                padding:
                                    const EdgeInsets.only(top: 20, bottom: 20),
                                child: Column(
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      child: GetBuilder<NewAssetsController>(
                                        id: controller.applyButtonKey,
                                        builder: (controller) =>
                                            PrimaryElevatedButton(
                                          label: controller.isCreating
                                              ? 'Applying...'
                                              : 'Apply',
                                          onPressed: controller.isCreating
                                              ? null
                                              : () {
                                                  controller.formSubmitted =
                                                      true;
                                                  controller.update([
                                                    controller.assetRequestKey
                                                  ]);
                                                  if (formKey.currentState
                                                          ?.validate() ??
                                                      false) {
                                                    if (controller
                                                            .selectedAssetName ==
                                                        null) {
                                                      ToastServices.error(
                                                          'Error',
                                                          'Please select an asset');
                                                      return;
                                                    }
                                                   
                                                    controller
                                                        .createAssetRequest();
                                                  }
                                                  FocusScope.of(context)
                                                      .requestFocus(
                                                          FocusNode());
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
                                    20.height
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
              title: 'Create Request',
            ),
          ),
        ],
      ),
    );
  }
}
