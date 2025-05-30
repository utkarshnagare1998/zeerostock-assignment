import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/themes/app_text_style.dart';

class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String? subtitle;

  const EmptyStateWidget({
    super.key,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.book_outlined,
            size: 100,
            color: Colors.grey,
          ),
          16.height,
          Text(
            title,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          if (subtitle != null) ...[
            8.height,
            Text(
              subtitle!,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
