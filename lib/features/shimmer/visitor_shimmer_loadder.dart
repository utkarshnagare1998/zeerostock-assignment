import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:shimmer/shimmer.dart';
import '../../../utils/constants/app_colors.dart';

class VisitorShimmerLoader extends StatelessWidget {
  const VisitorShimmerLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Shimmer.fromColors(
              baseColor: AppColors.shimmerBaseColor,
              highlightColor: AppColors.shimmmerHighlightColor,
              child: Container(
                width: 120,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.shimmerGreyDark,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Shimmer.fromColors(
              baseColor: AppColors.shimmerBaseColor,
              highlightColor: AppColors.shimmmerHighlightColor,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.shimmerGreyDark,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        10.height,
        Shimmer.fromColors(
          baseColor: AppColors.shimmerBaseColor,
          highlightColor: AppColors.shimmmerHighlightColor,
          child: Container(
            width: double.infinity,
            height: 1,
            color: AppColors.shimmerGreyDark,
          ),
        ),
        16.height,
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 5,
            itemBuilder: (context, index) {
              return _buildVisitorCardShimmer();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVisitorCardShimmer() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Shimmer.fromColors(
        baseColor: AppColors.shimmerBaseColor,
        highlightColor: AppColors.shimmmerHighlightColor,
        child: Container(
          width: double.infinity,
          height: 180,
          decoration: BoxDecoration(
            color: AppColors.shimmerGreyDark,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.shimmerGreyDark,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    16.width,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 150,
                          height: 22,
                          decoration: BoxDecoration(
                            color: AppColors.shimmerGreyDark,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        10.height,
                        Container(
                          width: 80,
                          height: 16,
                          decoration: BoxDecoration(
                            color: AppColors.shimmerGreyDark,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      width: 80,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppColors.shimmerGreyDark,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
                24.height,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 80,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppColors.shimmerGreyDark,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        10.height,
                        Container(
                          width: 90,
                          height: 16,
                          decoration: BoxDecoration(
                            color: AppColors.shimmerGreyDark,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 60,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppColors.shimmerGreyDark,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        8.height,
                        Container(
                          width: 70,
                          height: 16,
                          decoration: BoxDecoration(
                            color: AppColors.shimmerGreyDark,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 70,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppColors.shimmerGreyDark,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        8.height,
                        Container(
                          width: 90,
                          height: 16,
                          decoration: BoxDecoration(
                            color: AppColors.shimmerGreyDark,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
