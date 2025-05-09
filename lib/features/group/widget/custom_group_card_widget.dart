  import 'package:flutter/material.dart';
  import 'package:flutter_svg/flutter_svg.dart';
  import 'package:cached_network_image/cached_network_image.dart';
  import 'package:office_book_app/utils/constants/app_colors.dart';
  import 'package:office_book_app/utils/extension/sized_box_extension.dart';
  import 'package:office_book_app/utils/themes/app_text_style.dart';

  class GroupCustomWidget extends StatelessWidget {
    final String title;
    final String subtitle;
    final VoidCallback? onTap;
    final String? path;
    final bool isNetworkImage;
    final Color iconColor;

    const GroupCustomWidget({
      super.key,
      required this.title,
      required this.subtitle,
      this.onTap,
      this.path,
      this.isNetworkImage = false,
      this.iconColor = Colors.pinkAccent,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.transparent, 
                ),
                child: _buildImage(),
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
                              .copyWith(color: AppColors.whiteColor, fontSize: 20, fontWeight: FontWeight.bold)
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
Widget _buildImage() {
  if (path == null || path!.isEmpty) {
    return SizedBox(width: 28, height: 28);
  }

  if (isNetworkImage) {
    if (path!.toLowerCase().endsWith('.svg')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SvgPicture.network(
          path!,
          colorFilter: ColorFilter.mode(
            iconColor,
            BlendMode.srcIn,
          ),
          width: 28,
          height: 28,
          placeholderBuilder: (BuildContext context) => Container(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: iconColor,
            ),
          ),
        ),
      );
    } else {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8), 
        child: CachedNetworkImage(
          imageUrl: path!,
          width: 40,
          height: 40,
          fit: BoxFit.contain,
          colorBlendMode: BlendMode.srcIn,
          placeholder: (context, url) => Container(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: iconColor,
            ),
          ),
          errorWidget: (context, url, error) => Icon(
            Icons.error,
            color: iconColor,
            size: 28,
          ),
        ),
      );
    }
  } else {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8), 
      child: SvgPicture.asset(
        path!,
        colorFilter: ColorFilter.mode(
          iconColor,
          BlendMode.srcIn,
        ),
        width: 28,
        height: 28,
      ),
    );
  }
}  } 