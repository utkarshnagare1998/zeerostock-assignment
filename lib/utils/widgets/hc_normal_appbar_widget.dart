import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../constants/app_colors.dart';
import '../constants/local_storage_key_strings.dart';
import '../logger_service.dart';
import '../themes/app_text_style.dart';
import 'package:go_router/go_router.dart';

// ignore: must_be_immutable
class HcNormalAppbarWidget extends StatelessWidget {
  String title;
  Color? textColor; 
  HcNormalAppbarWidget({super.key, required this.title,this.textColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!kIsWeb) 30.height,
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            InkWell(
              onTap: () {
                if (LocalStorageKeyStrings.appNavKey.currentContext?.canPop() ??
                    false) {
                  LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                } else {
                  LoggerService.log("handle is not working");
                }
              },
              child:  Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Icon(
                  Icons.arrow_back_ios,
                  color:textColor?? AppColors.black,
                  // size: 20,
                ),
              ),
            ),
            7.width,
            Text(
              title,
              style: AppTextStyle.largeHeader.copyWith(
                  color: textColor?? AppColors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            50.width,
          ],
        ),
      ],
    );
  }
}
