import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../widget/visitor_approval_widget.dart';

class VisitorApprovalScreen extends StatelessWidget {
  const VisitorApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox(
        height: MediaQuery.of(context).size.height,
        child: Stack(
          children: [
            Container(
              height: 205,
              decoration: const BoxDecoration(
                  image: DecorationImage(
                      image: NetworkImage(
                          "https://images.unsplash.com/photo-1595147389795-37094173bfd8?w=500&auto=format&fit=crop&q=60&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTB8fGltYWdlfGVufDB8fDB8fHww"),
                      fit: BoxFit.cover)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  10.height,
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: SvgPicture.asset(AppImages.backArrowIosIcon),
                        ),
                       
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
              top: 181,
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),
                            Center(
                              child: Column(
                                children: [
                                  Text(
                                    "Seema Karkera",
                                    style:
                                        AppTextStyle.veryLargeHeader.copyWith(
                                      color: AppColors.white,
                                      fontSize: 25,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    "Manager",
                                    style:
                                        AppTextStyle.veryLargeHeader.copyWith(
                                      color: AppColors.white,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 20),
                                    child: Divider(),
                                  ),
                                ],
                              ),
                            ),
                            // Information Section
                            const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20),
                                child: InformationContainerWidget(
                                    phonenumbervalue: "9876543211",
                                    reasonvalue: "Looking for the job",
                                    emailvalue: "seema.karkera@gmail.com",
                                    withmeetNamevalue: "Saiprasad Jaybhaye",
                                    requestNamevalue: "Dilip Katkade",
                                    arrivalTimevalue: "arrivalTimevalue",
                                    arrivalDatevalue: "10 / 02 / 2025",
                          )),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              child: Text(
                                "All rights reserved ©baapcompany",
                                style: AppTextStyle.veryLargeHeader.copyWith(
                                    color: AppColors.textGreyColor,
                                    fontSize: 15),
                              ),
                            ),
                            10.height,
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
      ),
    );
  }
}
