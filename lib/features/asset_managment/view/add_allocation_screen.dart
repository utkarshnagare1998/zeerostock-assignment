import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/add_allocation_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/validator_error_msg.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';

class AddAllocationScreen extends StatefulWidget {
  final String? memberName;
  final String? assetType;
  const AddAllocationScreen({super.key, required this.memberName,required this.assetType});

  @override
  State<AddAllocationScreen> createState() => _AddAllocationScreenState();
}

class _AddAllocationScreenState extends State<AddAllocationScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final AddAllocationController addAllocationController =
      Get.find<AddAllocationController>();

       @override
  void initState() {
    super.initState();
    addAllocationController.initData(
      memberName: widget.memberName,
      assetType: widget.assetType,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: const CustomDrawer(),
      backgroundColor: AppColors.backgroundColor,
      body: Stack(children: [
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
                "Add Allocation",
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
                "Add allocation details",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                  fontSize: 15,
                ),
              ),
            ),
            20.height,
            Form(
              key: formKey,
              // autovalidateMode: controller.formSubmitted
              //     ? AutovalidateMode.always
              //     : AutovalidateMode.disabled,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "User *",
                      style: AppTextStyle.hintStyle.copyWith(),
                    ),
                    CustomTextField(
                      hintText:addAllocationController.userNameController.text.toString(),
                      controller: addAllocationController.userNameController,
                      // onChanged: (value) => controller.validProfile(),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return ValidatorErrorMsg.nameRequired;
                        } else if (!RegExp(r'^[a-zA-Z]+$').hasMatch(value)) {
                          return ValidatorErrorMsg.lettersAllow;
                        }
                        return null;
                      },
                      readOnly: true,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
                      ],
                    ),
                    15.height,
                    Text(
                      "Asset Type *",
                      style: AppTextStyle.hintStyle.copyWith(),
                    ),
                    CustomTextField(
                      hintText: addAllocationController.assetNameController.text.toString(),
                      controller: addAllocationController.assetNameController,
                      // onChanged: (value) => controller.validProfile(),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return ValidatorErrorMsg.assetType;
                        } else if (!RegExp(r'^[a-zA-Z]+$').hasMatch(value)) {
                          return ValidatorErrorMsg.lettersAllow;
                        }
                        return null;
                      },
                      readOnly: true,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
                      ],
                    ),
                    15.height,
                    Text(
                      "Select Asset *",
                      style: AppTextStyle.hintStyle.copyWith(),
                    ),
                    GetBuilder<AddAllocationController>(
                      id: addAllocationController.assetWidgetKey,
                      builder: (controller) {
                        return TitleDropdown(
                          isDence: true,
                          textStyle: AppTextStyle.largeNormalText
                              .copyWith(color: AppColors.white),
                          items: controller.assetDropdownItems,
                          selectedValue: controller.selectAsset,
                          onChanged: (value) {
                            controller.selectAsset = value;
                            controller.update([controller.assetWidgetKey]);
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
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                        );
                      },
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
            title: 'Add Allocation',
          ),
        ),
      ]),
    );
  }
}
