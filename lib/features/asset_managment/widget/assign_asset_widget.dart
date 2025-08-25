import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_management_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/custom_drawer_widget.dart';
import '../../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/mic/calenadar_helper.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import 'package:go_router/go_router.dart';

class AssignAssetWidget extends StatefulWidget {
  const AssignAssetWidget({super.key});

  @override
  State<AssignAssetWidget> createState() => _AssignAssetWidgetState();
}

class _AssignAssetWidgetState extends State<AssignAssetWidget> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final AssetController controller = Get.find<AssetController>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    controller.clearFields();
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
                  "CREATE NEW ALLOCATION",
                  style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold),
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
                              GetBuilder<AssetController>(
                                id: controller.assetListKey,
                                builder: (controller) {
                                  return TitleDropdown(
                                    isDence: true,
                                    title: "Select Asset *",
                                    textStyle: AppTextStyle.largeNormalText
                                        .copyWith(color: AppColors.white),
                                    items: controller.assetDropdownItems,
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
                              17.height,

                              // select user
                              GetBuilder<AssetController>(
                                id: controller.allocationKey,
                                builder: (controller) {
                                  return TitleDropdown(
                                    title: "Select User *",
                                    isDence: true,
                                    textStyle: AppTextStyle.largeNormalText
                                        .copyWith(color: AppColors.white),
                                    items: controller.userDropdownItems,
                                    selectedValue: controller.selectedUserId,
                                    onChanged: (value) {
                                      controller.selectUser(value.toString());
                                    },
                                    hintTextColor: AppColors.white,
                                    isSearchable: true,
                                    hintText: "Select user",
                                    validator: (value) {
                                      if (value == null) {
                                        return "User Selection is required";
                                      }
                                      return null;
                                    },
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                  );
                                },
                              ),
                              17.height,

                              // Serial number field
                              Text(
                                'Serial Number *',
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
                                child: TextFormField(
                                  controller: controller.serialNoController,
                                  maxLines: 1,
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: AppColors.white,
                                    fontSize: 18,
                                  ),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp(r'[a-zA-Z0-9 ]')),
                                  ],
                                  decoration: InputDecoration(
                                    hintText: 'Enter Serial Number',
                                    hintStyle:
                                        AppTextStyle.smallNormalText.copyWith(
                                      color: AppColors.textGreyColor,
                                      fontSize: 15,
                                    ),
                                    enabledBorder: const UnderlineInputBorder(
                                      borderSide:
                                          BorderSide(color: Colors.grey),
                                    ),
                                    focusedBorder: const UnderlineInputBorder(
                                      borderSide:
                                          BorderSide(color: Colors.grey),
                                    ),
                                    errorBorder: const UnderlineInputBorder(
                                      borderSide: BorderSide(color: Colors.red),
                                    ),
                                    focusedErrorBorder:
                                        const UnderlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Colors.red, width: 2),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter Serial Number';
                                    }
                                    return null;
                                  },
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                ),
                              ),

                              20.height,

                              //Assigned Date Field
                              Text(
                                'Assigned Date *',
                                style: AppTextStyle.smallNormalText.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.white,
                                ),
                              ),
                              8.height,
                              GestureDetector(
                                onTap: () async {
                                  final DateTime? pickedDate =
                                      await CalendarHelper.showCustomCalendar(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now()
                                        .add(const Duration(days: 365)),
                                    title: 'Select Start Date',
                                  );
                                  if (pickedDate != null) {
                                    controller.setAssignedDate(pickedDate);
                                    controller.assignDateController.text =
                                        DateTimeConversion.formatDateTime(
                                            pickedDate);
                                  }
                                },
                                child: AbsorbPointer(
                                  child: CustomTextField(
                                    controller: controller.assignDateController,
                                    hintText: 'Select assign date',
                                    readOnly: true,
                                    suffixIcon: const Icon(
                                      Icons.calendar_today,
                                      color: AppColors.parentBgColor,
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Please select assign date';
                                      }
                                      return null;
                                    },
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                  ),
                                ),
                              ),
                              20.height,

                              /// Return Date Field
                              Text(
                                'Return Date *',
                                style: AppTextStyle.smallNormalText.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.white,
                                ),
                              ),
                              8.height,
                              GestureDetector(
                                onTap: () async {
                                  if (controller.selectedAssignDate == null) {
                                    ToastServices.error(
                                      'Error',
                                      'Please select assign date first',
                                    );
                                    return;
                                  }
                                  final DateTime? pickedDate =
                                      await CalendarHelper.showCustomCalendar(
                                    context: context,
                                    initialDate: controller.selectedAssignDate!,
                                    firstDate: controller.selectedAssignDate!,
                                    lastDate: DateTime.now()
                                        .add(const Duration(days: 365)),
                                    title: 'Select Return Date',
                                  );
                                  if (pickedDate != null) {
                                    controller.setReturnDate(pickedDate);
                                    controller.returnDateController.text =
                                        DateTimeConversion.formatDateTime(
                                            pickedDate);
                                  }
                                },
                                child: AbsorbPointer(
                                  child: CustomTextField(
                                    controller: controller.returnDateController,
                                    hintText: 'Select return date',
                                    readOnly: true,
                                    suffixIcon: const Icon(
                                      Icons.calendar_today,
                                      color: AppColors.parentBgColor,
                                    ),
                                  
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                  ),
                                ),
                              ),
                              17.height,
                              Text(
                                'Notes',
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
                                  controller: controller.notesController,
                                  maxLines: 5,
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: AppColors.white,
                                    fontSize: 18,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Enter Notes',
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
                              GetBuilder<AssetController>(
                                id: controller.allocationKey,
                                builder: (controller) => Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      "Active",
                                      style: AppTextStyle.mediumNormalText
                                          .copyWith(
                                        color: AppColors.textGreyColor,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Checkbox(
                                      value: controller.isActive,
                                      onChanged: (value) {
                                        controller
                                            .allocationActive(value ?? true);
                                      },
                                      activeColor: AppColors.parentBgColor,
                                      checkColor: AppColors.white,
                                    ),
                                  ],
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
                                      child: GetBuilder<AssetController>(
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
                                                    controller
                                                        .createAllocationKey
                                                  ]);
                                                  if (formKey.currentState
                                                          ?.validate() ??
                                                      false) {
                                                    if (controller
                                                            .selectedAssignDate ==
                                                        null) {
                                                      ToastServices.error(
                                                          'Error',
                                                          'Please select assign date');
                                                      return;
                                                    }
                                                   
                                                    controller
                                                        .createAllocationRequest();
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
              title: 'Create Allocation',
            ),
          ),
        ],
      ),
    );
  }
}
