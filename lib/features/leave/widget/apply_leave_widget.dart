import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/leave/controller/leave_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import 'custom_datepicked_filed_widget.dart';
import 'custom_dropdown_widget.dart';
import 'custom_textfiled_widget.dart';

class ApplyLeaveWidget extends StatelessWidget {
  const ApplyLeaveWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LeaveController controller = Get.find<LeaveController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const UserHeaderWidget(),
        100.height,
        Row(
          children: [
            InkWell(
                onTap: () {
                  controller.toggleLeaveView();
                },
                child: SvgPicture.asset(AppImages.coreArrowRight)),
            10.width,
            Text(
              "APPLY FOR LEAVE",
              style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
        20.height,
        // Leave Type Dropdown
        CustomDropdown(
          id: 'leaveType',
          hint: 'Leave Type',
          items: controller.leaveTypes,
          onChanged: controller.selectLeaveType,
          controller: controller,
        ),
        20.height,
        // Reason Text Field
        CustomTextField(
          id: 'reason',
          hint: 'Reason',
          onChanged: controller.setReason,
          controller: controller,
        ),
        20.height,
        // Date Pickers
        DatePickerField(
          id: 'startDate',
          hint: 'Leave Start Date',
          controller: controller,
        ),
        20.height,
        DatePickerField(
          id: 'endDate',
          hint: 'Leave End Date',
          controller: controller,
        ),
        20.height,
        // Manager Dropdown
        CustomDropdown(
          id: 'manager',
          hint: 'Manager',
          items: controller.managers,
          onChanged: controller.selectManager,
          controller: controller,
        ),
        40.height,
        PrimaryElevatedButton(
          label: "Apply",
          onPressed: controller.submitApplication,
          buttonColor: AppColors.bottomBarBackColor,
          showIcon: true,
          iconPath: AppImages.coreArrowRight,
        ),
        20.height,
        const FooterWidget(getStart: false),
      ],
    );
  }
}
