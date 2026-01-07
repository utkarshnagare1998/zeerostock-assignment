import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';

class HostelAttendanceShimmerLoader extends StatelessWidget {
  const HostelAttendanceShimmerLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.shimmerGreyDark,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _shimmerBox(width: 180, height: 20),
                12.height,
                Row(
                  children: [
                    _shimmerBox(width: 100, height: 16),
                    12.width,
                    _shimmerBox(width: 80, height: 16),
                  ],
                ),
                8.height,
                _shimmerBox(width: 120, height: 16),
                
                16.height,
                
                Row(
                  children: [
                    Expanded(
                      child: _shimmerBox(width: double.infinity, height: 45),
                    ),
                    12.width,
                    Expanded(
                      child: _shimmerBox(width: double.infinity, height: 45),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _shimmerBox({required double width, required double height}) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBaseColor,
      highlightColor: AppColors.shimmmerHighlightColor,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.shimmerGreyDark,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
