import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/asset_managment/controller/add_allocation_controller.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_management_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/mic/calenadar_helper.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import 'package:go_router/go_router.dart';

import '../controller/assets_requiest_controller.dart';

class AddAllocationScreen extends StatefulWidget {
  final String? memberName;
  final String? assetType;
  final String? assetRequestId;
  const AddAllocationScreen(
      {super.key,
      required this.memberName,
      required this.assetType,
      this.assetRequestId});

  @override
  State<AddAllocationScreen> createState() => _AddAllocationScreenState();
}

class _AddAllocationScreenState extends State<AddAllocationScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final AddAllocationController addAllocationController =
      Get.find<AddAllocationController>();
  final AssetsController assetsController = Get.find<AssetsController>();

  @override
  void initState() {
    super.initState();
    addAllocationController.initData(
      memberName: widget.memberName,
      assetType: widget.assetType,
      assetRequestId: widget.assetRequestId,
    );
    addAllocationController.assignDateController.clear();
    addAllocationController.returnDateController.clear();
    addAllocationController.selectAsset = null;
    addAllocationController.update([addAllocationController.assetWidgetKey]);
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
                    fontSize: 18,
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
            Expanded(
              child: Form(
                key: formKey,
                autovalidateMode: addAllocationController.formSubmitted
                    ? AutovalidateMode.always
                    : AutovalidateMode.disabled,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            text: 'User ',
                            style: AppTextStyle.hintStyle.copyWith(),
                            children: const [
                              TextSpan(text: '*', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                        CustomTextField(
                          hintText: addAllocationController
                              .userNameController.text
                              .toString(),
                          controller:
                              addAllocationController.userNameController,
                          readOnly: true,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'[a-zA-Z]')),
                          ],
                        ),
                        15.height,
                        RichText(
                          text: TextSpan(
                            text: 'Asset Type ',
                            style: AppTextStyle.hintStyle.copyWith(fontSize: 14),
                            children: const [
                              TextSpan(text: '*', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                        CustomTextField(
                          hintText: addAllocationController
                              .assetNameController.text
                              .toString(),
                          controller:
                              addAllocationController.assetNameController,
                          readOnly: true,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'[a-zA-Z]')),
                          ],
                        ),
                        15.height,

                        GetBuilder<AddAllocationController>(
                          id: addAllocationController.assetWidgetKey,
                          builder: (controller) {
                            final dropdownItems =
                                controller.assetDropdownItems.isNotEmpty
                                    ? controller.assetDropdownItems
                                    : [
                                        {
                                          "id": "NA",
                                            "name":
                                                "No unique identifier found",
                                          "enable": false
                                        }
                                      ];
                            final selectedValue = dropdownItems.any(
                                    (e) => e["id"] == controller.selectAsset)
                                ? controller.selectAsset
                                : null;
                            return TitleDropdown(
                              title: "Asset ",
                              isDence: true,
                                textStyle: AppTextStyle.largeNormalText
                                    .copyWith(
                                        color: AppColors.textGreyColor,
                                        fontSize: 14),
                              items: dropdownItems,
                              selectedValue: selectedValue,
                              onChanged: (value) {
                                if (value != null && value != "NA") {
                                  controller.selectAsset = value;
                                } else {
                                  controller.selectAsset = null;
                                }
                                  controller
                                      .update([controller.assetWidgetKey]);
                              },
                              hintTextColor: AppColors.white,
                              hintText: "Select asset *",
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
                        15.height,

                        //Assigned Date Field
                        RichText(
                          text: TextSpan(
                            text: 'Assigned Date ',
                            style: AppTextStyle.largeNormalText.copyWith(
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
                            final DateTime? pickedDate =
                                await CalendarHelper.showCustomCalendar(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now(),
                                lastDate: DateTime.now()
                                    .add(const Duration(days: 365)),
                              title: 'Select Assign Date',
                            );
                            if (pickedDate != null) {
                              addAllocationController
                                  .setAssignedDate(pickedDate);
                              addAllocationController
                                      .assignDateController.text =
                                    DateTimeConversion.formatDateTime(
                                        pickedDate);
                            }
                          },
                          child: AbsorbPointer(
                            child: CustomTextField(
                                controller: addAllocationController
                                    .assignDateController,
                              hintText: 'Select assign date',
                              readOnly: true,
                              suffixIcon: const Icon(
                                Icons.calendar_today,
                                color: AppColors.parentBgColor,
                              ),
                             
                            ),
                          ),
                        ),
                        20.height,

                        // Return Date Field
                        Text(
                          'Return Date',
                          style: AppTextStyle.smallNormalText.copyWith(
                            fontSize: 14,
                            color: AppColors.textGreyColor,
                          ),
                        ),
                        8.height,
                        GestureDetector(
                          onTap: () async {
                            if (addAllocationController.selectedAssignDate ==
                                null) {
                              ToastServices.error(
                                'Error',
                                'Please select assign date first',
                              );
                              return;
                            }
                            final DateTime? pickedDate =
                                await CalendarHelper.showCustomCalendar(
                              context: context,
                              initialDate:
                                  addAllocationController.selectedAssignDate!,
                              firstDate:
                                  addAllocationController.selectedAssignDate!,
                                lastDate: DateTime.now()
                                    .add(const Duration(days: 365)),
                              title: 'Select Return Date',
                            );
                            if (pickedDate != null) {
                                addAllocationController
                                    .setReturnDate(pickedDate);
                              addAllocationController
                                      .returnDateController.text =
                                    DateTimeConversion.formatDateTime(
                                        pickedDate);
                            }
                          },
                          child: AbsorbPointer(
                            child: CustomTextField(
                                controller: addAllocationController
                                    .returnDateController,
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
                            fontSize: 14,
                            color: AppColors.textGreyColor,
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
                              controller:
                                  addAllocationController.notesController,
                            maxLines: 5,
                            style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800),
                            decoration: InputDecoration(
                              hintText: 'Enter Notes',
                                hintStyle:
                                    AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.textGreyColor,
                                fontSize: 15,
                              ),
                              border: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 16),
                            ),
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                          ),
                        ),
                        15.height,
                        GetBuilder<AddAllocationController>(
                          id: addAllocationController.assetKey,
                          builder: (controller) => Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                "Active",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.textGreyColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Checkbox(
                                value: controller.isActive,
                                onChanged: (value) {
                                  controller.allocationActive(value ?? true);
                                },
                                activeColor: AppColors.parentBgColor,
                                checkColor: AppColors.white,
                              ),
                            ],
                          ),
                        ),
                        15.height,
                        Container(
                          padding: const EdgeInsets.only(top: 20, bottom: 20),
                          child: Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: GetBuilder<AddAllocationController>(
                                  id: addAllocationController.applyButtonKey,
                                  builder: (controller) =>
                                      PrimaryElevatedButton(
                                    label: controller.isCreating
                                        ? 'Applying...'
                                        : 'Apply',
                                    onPressed: controller.isCreating
                                        ? null
                                        : () {
                                            controller.formSubmitted = true;
                                            controller.update([
                                              addAllocationController
                                                  .createAllocatedKey
                                            ]);
                                            if (formKey.currentState
                                                    ?.validate() ??
                                                false) {
                                              if (controller
                                                      .selectedAssignDate ==
                                                  null) {
                                                ToastServices.error('Error',
                                                    'Please select assign date');
                                                return;
                                              }

                                              controller
                                                  .assignAllocationRequest();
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
                                    // Clear the form so values don't persist when user cancels
                                    addAllocationController.clearData();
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
