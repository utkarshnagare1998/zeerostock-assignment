import 'package:flutter/material.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomInOutRowHistoryWidget extends StatelessWidget {
  final String title;
  final String location;
  final String buttonText;
  final Color buttonColor;
  final Function() onTap;
  const CustomInOutRowHistoryWidget({
    super.key,
    required this.title,
    required this.location,
    required this.buttonText,
    required this.buttonColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: buttonColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(
            width: 90,
            child: Text(
              buttonText,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: buttonColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}