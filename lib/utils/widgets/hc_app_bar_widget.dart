import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/navigation/route_manager.dart';

import '../constants/app_colors.dart';
import '../constants/local_storage_key_strings.dart';
import '../themes/app_text_style.dart';
import 'package:go_router/go_router.dart';

// ignore: must_be_immutable
class HcAppBarWidget extends StatelessWidget {
  BuildContext? context;
  HcAppBarWidget({super.key, this.context});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            if (LocalStorageKeyStrings.appNavKey.currentContext?.canPop() ??
                false) {
              LocalStorageKeyStrings.appNavKey.currentContext?.pop();
            } else {
              LocalStorageKeyStrings.appNavKey.currentContext?.push(AppRouter.dashboardScreen);
              // Handle case where pop is not possible
            }
          },
        ),
        // const Spacer(),
        Text("Office",
            style: AppTextStyle.largeHeader.copyWith(
                color: AppColors.whiteColor,
                fontSize: 34,
                fontWeight: FontWeight.bold)),
        Text(
          "Book",
          style: AppTextStyle.largeHeader.copyWith(
              color: AppColors.black,
              fontSize: 34,
              fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        50.width,
      ],
    );
  }
}
