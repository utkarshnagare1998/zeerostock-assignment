import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../../utils/date_conversion.dart';
import '../../../../utils/extension/sized_box_extension.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/mic/calenadar_helper.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../../utils/widgets/buttons/primary_outlined_button.dart';
import '../../../../utils/widgets/custom_drawer_widget.dart';
import '../../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../controller/getpass_controller.dart';
import '../model/getpass_response_model.dart';

class CreateGatepassScreen extends StatefulWidget {
  final Gatepass? gatepass;
  const CreateGatepassScreen({super.key, this.gatepass});

  @override
  State<CreateGatepassScreen> createState() => _CreateGatepassScreenState();
}

class _CreateGatepassScreenState extends State<CreateGatepassScreen> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final GatepassController controller = Get.find<GatepassController>();

  @override
  void initState() {
    super.initState();
    if (widget.gatepass != null) {
      controller.formForEdit(widget.gatepass!);
    } else {
      controller.clearForm(); // 👈 this clears the old form data
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
       bottom: true,
      top: false,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        key: scaffoldKey,
        drawer: const CustomDrawer(),
        backgroundColor: AppColors.backgroundColor,
        body: Stack(
          children: [
            Column(
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
                Expanded(
                  child: GetBuilder<GatepassController>(
                    id: controller.createFormKey,
                    builder: (_) => Form(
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
                                  Text(
                                    widget.gatepass != null
                                        ? 'Update Gatepass'
                                        : 'Create New Gatepass',
                                    style: AppTextStyle.smallNormalText.copyWith(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  20.height,
      
                                
                                  20.height,
      
                                  /// Start Date Field
                                 Row(
                                    children: [
                                      Text(
                                        'Start Date ',
                                        style: AppTextStyle.smallNormalText.copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.white,
                                        ),
                                      ), Text(
                                        '*',
                                        style: AppTextStyle.smallNormalText.copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.redColorDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                  8.height,
                                  GestureDetector(
                                    onTap: () async {
                                      final DateTime? pickedDate =
                                          await CalendarHelper.showCustomCalendar(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
                                        lastDate:
                                            DateTime.now().add(const Duration(days: 365)),
                                        title: 'Select Start Date',
                                      );
                                      if (pickedDate != null) {
                                        controller.setStartDate(pickedDate);
                                        controller.startDateController.text = DateTimeConversion.formatDateTime(pickedDate);
                                      }
                                    },
                                    child: AbsorbPointer(
                                      child: CustomTextField(
                                        border: true,
                                        controller: controller.startDateController,
                                        hintText: 'Select start date',
                                        readOnly: true,
                                        textColor: AppColors.white,
                                        suffixIcon: const Icon(
                                          Icons.calendar_today,
                                          color: AppColors.greyTextColor,
                                        ),
                                        validator: (value) {
                                          if (value == null || value.trim().isEmpty) {
                                            return 'Please select start date';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ),
                                  20.height,
      
                                  /// Return Date Field
                                  Row(
                                    children: [
                                      Text(
                                        'Return Date ',
                                        style: AppTextStyle.smallNormalText.copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.white,
                                        ),
                                      ),
                                      Text(
                                        '*',
                                        style: AppTextStyle.smallNormalText.copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.redColorDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                  8.height,
                                  GestureDetector(
                                    onTap: () async {
                                      if (controller.selectedStartDate == null) {
                                        ToastServices.error(
                                          'Error',
                                          'Please select start date first',
                                        );
                                        return;
                                      }
                                      final DateTime? pickedDate =
                                          await CalendarHelper.showCustomCalendar(
                                        context: context,
                                        initialDate: controller.selectedStartDate!,
                                        firstDate: controller.selectedStartDate!,
                                        lastDate:
                                            DateTime.now().add(const Duration(days: 365)),
                                        title: 'Select Return Date',
                                      );
                                      if (pickedDate != null) {
                                        controller.setReturnDate(pickedDate);
                                        controller.returnDateController.text = DateTimeConversion.formatDateTime(pickedDate);
                                      }
                                    },
                                    child: AbsorbPointer(
                                      child: CustomTextField(
                                        border: true,
                                        controller: controller.returnDateController,
                                        hintText: 'Select return date',
                                        readOnly: true,
                                        textColor: AppColors.white,
                                        suffixIcon: const Icon(
                                          Icons.calendar_today,
                                          color: AppColors.greyTextColor,
                                        ),
                                        validator: (value) {
                                          if (value == null || value.trim().isEmpty) {
                                            return 'Please select return date';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ),
                                  20.height,
                                    /// Reason Field
                                Row(
                                    children: [
                                      Text(
                                        'Reason ',
                                        style: AppTextStyle.smallNormalText.copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.white,
                                        ),
                                      ),
                                      Text(
                                        '*',
                                        style: AppTextStyle.smallNormalText.copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.redColorDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                  8.height,
                                  CustomTextField(
                                        border: true,
                                        controller: controller.reasonController,
                                        hintText: 'Enter reason for gatepass',
                                        readOnly: false,
                                        maxLines: 4,
                                       
                                        validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return 'Please enter reason';
                                      }
                                      if (value.trim().length < 3) {
                                        return 'Reason must be at least 3 characters';
                                      }
                                      return null;
                                    },
                                      ),
                                  40.height,
                                   Column(
                                     children: [
                                       SizedBox(
                                         width: double.infinity,
                                         child: GetBuilder<GatepassController>(
                                           id: controller.applyButtonKey,
                                           builder: (_) => PrimaryElevatedButton(
                                             label: controller.isCreating
                                                 ? 'Applying...'
                                                 : widget.gatepass != null
                                                     ? 'Update'
                                                     : 'Apply',
                                             onPressed: controller.isCreating
                                                 ? null
                                                 : () {
                                                  FocusScope.of(context).unfocus(); 
                                                     controller.formSubmitted = true;
                                                     controller.update([controller.createFormKey]);
                                                     if (formKey.currentState?.validate() ?? false) {
                                                       if (controller.selectedStartDate == null) {
                                                         ToastServices.error('Error', 'Please select start date');
                                                         return;
                                                       }
                                                       if (controller.selectedReturnDate == null) {
                                                         ToastServices.error('Error', 'Please select return date');
                                                         return;
                                                       }
                                                       if (controller.selectedReturnDate!
                                                           .isBefore(controller.selectedStartDate!)) {
                                                         ToastServices.error('Error', 'Return date cannot be before start date');
                                                         return;
                                                       }
                                                       if (widget.gatepass != null &&
                                                           widget.gatepass!
                                                               .gatepassId != null) {
                                                                
                                                         controller.updateGatepass(
                                                           context,
                                                           widget.gatepass!
                                                               .gatepassId!,

                                                         );
                                                         
                                                       } else {
                                                         controller
                                                             .createGatepass(context);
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
                                             controller.clearForm();
                                             LocalStorageKeyStrings
                                                 .appNavKey.currentContext
                                                 ?.pop();
                                           },
                                           borderColor: AppColors.parentBgColor,
                                           textColor: AppColors.parentBgColor,
                                           label: 'Cancel',
                                         ),
                                       ),
                                     ],
                                   ),
                                   30.height,
                                ],
                              ),
                              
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
              top: 0,
              left: 20,
              right: 20,
              child: HcNormalAppbarWidget(
                title: widget.gatepass != null ? 'Update Gatepass' : 'Create Gatepass',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
