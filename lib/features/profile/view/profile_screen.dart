import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../widgets/imformation_container_widget.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height,
            child: Stack(
              children: [
                Container(
                  height:MediaQuery.of(context).size.height * 0.28,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(
                          "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSAzBE_P3rPclK8gJnC-y1Mq7kNOvyL8yUHlg&s"),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      20.height,
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: () {
                                LocalStorageKeyStrings.appNavKey.currentContext
                                    ?.pop();
                              },
                              child:
                                  SvgPicture.asset(AppImages.backArrowIosIcon),
                            ),
                            SvgPicture.asset(AppImages.cameraIcon),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  top: MediaQuery.of(context).size.height * 0.25,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: AppColors.backgroundColor,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: Column(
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
                                        style: AppTextStyle.veryLargeHeader
                                            .copyWith(
                                          color: AppColors.white,
                                          fontSize: 25,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        "Manager",
                                        style: AppTextStyle.veryLargeHeader
                                            .copyWith(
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
                          style: AppTextStyle.veryLargeHeader.copyWith(
                              color: AppColors.textGreyColor, fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
