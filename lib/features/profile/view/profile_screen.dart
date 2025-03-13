import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/background_profile_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/profile_controller.dart';
import '../widgets/imformation_container_widget.dart';
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      init: ProfileController(),
      builder: (controller) {
        return Scaffold(
          body: BackgroundProfileWidget(
            backgroundImageUrl: controller.profileImage.value != null
                ? controller.profileImage.value!.path
                : "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSAzBE_P3rPclK8gJnC-y1Mq7kNOvyL8yUHlg&s",
            headerWidget: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () {
                          LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                        },
                        child: SvgPicture.asset(AppImages.backArrowIosIcon),
                      ),
                      InkWell(
                        onTap: () => controller.showImagePickerDialog(context),
                        child: SvgPicture.asset(AppImages.cameraIcon),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            bodyWidget: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Column(
                            children: [
                              Text(
                                "Seema Karkera",
                                style: AppTextStyle.veryLargeHeader.copyWith(
                                  color: AppColors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "Manager",
                                style: AppTextStyle.veryLargeHeader.copyWith(
                                  color: AppColors.white,
                                  fontSize: 16,
                                ),
                              ),
                              const Divider(),
                            ],
                          ),
                        ),
                        const InformationContainerWidget(
                          phonenumbervalue: "98765424567",
                          datebirthvalue: "11 Sept, 1939",
                          emailvalue: "seema.karke@gmail.com",
                          locationvalue: "Paregaon LIVE",
                          deptvalue: "Information Tech",
                          managervalue: "Raosaheb Ghuge",
                          joiningDatevalue: "11 August, 2024",
                          empIdvalue: "EMP-2356",
                          statusLabel: "Active",
                        ),
                        10.height,
                      ],
                    ),
                  ),
                ),
                Text(
                  "All rights reserved ©baapcompany",
                  style: AppTextStyle.veryLargeHeader
                      .copyWith(color: AppColors.textGreyColor, fontSize: 15),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
