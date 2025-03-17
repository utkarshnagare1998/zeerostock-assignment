import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/background_profile_widget.dart';
import '../widget/visitor_approval_widget.dart';

class VisitorApprovalScreen extends StatelessWidget {
  const VisitorApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BackgroundProfileWidget(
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
                ],
              ),
            ],
          ),
        ),
        backgroundImageUrl:
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSAzBE_P3rPclK8gJnC-y1Mq7kNOvyL8yUHlg&s",
        bodyWidget: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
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
                    const InformationContainerWidget(
                      phonenumbervalue: "9876543211",
                      reasonvalue: "Looking for the job",
                      emailvalue: "seema.karkera@gmail.com",
                      withmeetNamevalue: "Saiprasad Jaybhaye",
                      requestNamevalue: "Dilip Katkade",
                      arrivalTimevalue: "arrivalTimevalue",
                      arrivalDatevalue: "10 / 02 / 2025",
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Text(
                  "All rights reserved ©baapcompany",
                  style: AppTextStyle.veryLargeHeader
                      .copyWith(color: AppColors.textGreyColor, fontSize: 15),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
