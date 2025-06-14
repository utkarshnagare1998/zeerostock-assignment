import 'package:flutter/material.dart';
import 'package:office_book_app/utils/widgets/bottomSheet/under_development_dailog_box.dart';

class DialogHelper {
    const DialogHelper._();
  static void showCustomDialog({
    required BuildContext context,
    required String title,
    required String subtitle,
    IconData? icon = Icons.construction,
    Color? iconColor = Colors.orange,
    String? buttonText = 'OK',
    VoidCallback? onPressed,
    bool showInfoBox = true,
    String? infoText,
    bool barrierDismissible = true,
  }) {
    showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        return UnderDevelopmentDailogBox(
          title: title,
          subtitle: subtitle,
          icon: icon,
          iconColor: iconColor,
          buttonText: buttonText,
          onPressed: onPressed,
          showInfoBox: showInfoBox,
          infoText: infoText,
        );
      },
    );
  }
}
