import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:office_book_app/utils/widgets/dropdown/title_dropdown_widget.dart';

class TaskviewScreen extends StatelessWidget {
  const TaskviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Expanded(
        child: Column(
          children: [
            BackgroundImageWidget(
              mobileHeightFactor: 0.25,
              webHeight: 0.2,
              imagePath: AppImages.dashboardScreenBgImage,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PrimaryElevatedButton(
                        label: "Blocked",
                        fontSize: 15,
                        buttonColor: AppColors.orangeColor,
                        textColor: AppColors.white,
                        borderRadius: 10,
                        showIcon: true,
                        onPressed: () {},
                      ),
                    ],
                  ),
                  10.height,
                  Row(
                    children: [
                      SvgPicture.asset(
                        AppImages.coreArrowRight,
                        height: 20,
                        width: 20,
                        color: AppColors.white,
                      ),
                      5.width,
                      Text(
                        "TASK DETAILS",
                        style: AppTextStyle.regularTextStyle
                            .copyWith(fontSize: 13, color: AppColors.white),
                      ),
                    ],
                  ),
                  10.height,
                  Divider(color: AppColors.textGreyColor),
                  10.height,
                  Text(
                    "Get Building Permissions",
                    style: AppTextStyle.mediumHeader
                        .copyWith(color: AppColors.white, fontSize: 13),
                  ),
                  10.height,
                  Text(
                    "We need to get building permission in the next two days urgently for planning our next leave. There are many things we need.",
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: AppColors.textGreyColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  20.height,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Date Created",
                            style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.textGreyColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w300),
                          ),
                          Text(
                            "03 March, 2025",
                            style: AppTextStyle.mediumHeader
                                .copyWith(color: AppColors.white, fontSize: 13),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Due On",
                            style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.textGreyColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w300),
                          ),
                          Text(
                            "03 March, 2025",
                            style: AppTextStyle.mediumHeader
                                .copyWith(color: AppColors.white, fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ),
                  20.height,
                  Text(
                    "Update Status",
                    style: AppTextStyle.mediumHeader.copyWith(
                        color: AppColors.textGreyColor, fontSize: 10),
                  ),
                  // 10.height,
                  // TextFormField(
                  //   maxLines: 5,
                  //   decoration: InputDecoration(
                  //     filled: true,
                  //     fillColor: AppColors.cardBackgroundColor,
                  //     border: OutlineInputBorder(
                  //       borderRadius: BorderRadius.circular(10),
                  //       borderSide: BorderSide.none,
                  //     ),
                  //   ),
                  // ),
                  20.height,
                  Row(
                    children: [
                      Text(
                        "Update Status",
                        style: AppTextStyle.mediumHeader.copyWith(
                            color: AppColors.textGreyColor, fontSize: 10),
                      ),
                      10.width,
                      Expanded(
                        child: TitleDropdownWidget(
                          items: ["Option 1", "Option 2", "Option 3", "Option 4"],
                          selectedValue: "Option 1",
                          onChanged: (newValue) {
                           Icon(Icons.import_contacts);
                          },
                        ),

                       
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
