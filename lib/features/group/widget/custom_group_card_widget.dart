import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/themes/app_text_style.dart';

class GroupCustomWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final String? path;

  const GroupCustomWidget({
    super.key,
    required this.title,
    required this.subtitle,
    this.onTap, this.path,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackgroundColor, 
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent, 
              ),
              child: SvgPicture.asset(
                path ?? "", 
                colorFilter: const ColorFilter.mode(
                  Colors.pinkAccent,
                  BlendMode.srcIn,
                ),
                width: 28,
                height: 28,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                       style: AppTextStyle.mediumNormalText
                    .copyWith(color: AppColors.whiteColor, fontSize: 20,fontWeight: FontWeight.bold)
                      ),
                      5.height,
                      Text(
                        subtitle,
                        style: AppTextStyle.mediumNormalText
                    .copyWith(color: AppColors.textGreyColor, fontSize: 15)
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 18,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
