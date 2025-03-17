import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:shimmer/shimmer.dart';
import '../../../utils/constants/app_colors.dart';

class AttendanceShimmerLoader extends StatelessWidget {
  const AttendanceShimmerLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Shimmer.fromColors(
            baseColor: AppColors.shimmerBaseColor,
            highlightColor: AppColors.shimmmerHighlightColor,
            child: Container(
              width: 150,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.shimmerGreyDark,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        Shimmer.fromColors(
          baseColor: AppColors.shimmerBaseColor,
          highlightColor: AppColors.shimmmerHighlightColor,
          child: Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              color: AppColors.shimmerGreyDark,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        20.height,
        Row(
          children: List.generate(
            3,
            (index) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: index == 0 ? 0 : 8,
                  right: index == 2 ? 0 : 8,
                ),
                child: Shimmer.fromColors(
                  baseColor: AppColors.shimmerBaseColor,
                  highlightColor: AppColors.shimmmerHighlightColor,
                  child: Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerGreyDark,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        3.height,
        Row(
          children: [
            Expanded(
              child: Shimmer.fromColors(
                baseColor: AppColors.shimmerBaseColor,
                highlightColor: AppColors.shimmmerHighlightColor,
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.shimmerGreyDark,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            16.width,
            Expanded(
              child: Shimmer.fromColors(
                baseColor: AppColors.shimmerBaseColor,
                highlightColor: AppColors.shimmmerHighlightColor,
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.shimmerGreyDark,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
