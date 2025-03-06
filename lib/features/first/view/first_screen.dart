import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/header_widget.dart';


class FirstScreen extends StatelessWidget {
  const FirstScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
HeaderWidget(),
50.height,
              SvgPicture.asset(
                AppImages.fingerPrint,
              ),
              40.height,
              Text(
                "One stop office HRMS solution for MSMEs, you can do everything from attendance, visitor management and payroll",
                style: AppTextStyle.mediumNormalText
                    .copyWith(color: AppColors.whiteColor, fontSize: 15),
              ),
              40.height,
              PrimaryElevatedButton(
                label: "Log In",
                fontSize: 15,
                iconPath: AppImages.coreArrowRight,
                showIcon: true,
                onPressed: (){ LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRouter.login);},
              ),
              Spacer(),
              10.height,
              FooterWidget(
                getStart: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
