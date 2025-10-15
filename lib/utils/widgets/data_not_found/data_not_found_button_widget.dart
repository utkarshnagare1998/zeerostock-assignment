import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../constants/app_colors.dart';
import '../../constants/local_storage_key_strings.dart';
import '../../themes/app_text_style.dart';
import '../buttons/primary_elevated_button.dart';
import 'package:go_router/go_router.dart';

class DataNotFoundButtonWidget extends StatelessWidget {
  final bool buttonActive;
  final String? title;
  final String? des;
  
const DataNotFoundButtonWidget({super.key, this.buttonActive = true,this.title, this.des});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset(
            "assets/images/marketing_no_data_found.svg",
            colorFilter: const ColorFilter.mode(
              AppColors.parentBgColor,
              BlendMode.srcIn,
            ),
          ),
          10.height,
          Text(
           title ?? "No Data Available",
            style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),
          10.height,
          Text(
           des ?? "No information is available at this time.",
            style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.lightGreyColor,
                fontSize: 16,
                fontWeight: FontWeight.w500),
          ),
          20.height,
          if (buttonActive) PrimaryElevatedButton(
            label: "Go to dashboard",
            buttonColor: AppColors.parentBgColor,
            onPressed: () {
              LocalStorageKeyStrings.appNavKey.currentContext?.pop();
            },
          ),
        ],
      ),
    );
  }
}