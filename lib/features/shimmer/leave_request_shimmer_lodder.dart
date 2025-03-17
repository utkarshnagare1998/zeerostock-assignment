import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:shimmer/shimmer.dart';

import '../../utils/constants/app_colors.dart';

class LeaveRequestShimmerLoader extends StatelessWidget {
  const LeaveRequestShimmerLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 4,
      padding: const EdgeInsets.symmetric(vertical: 10),
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.shimmerGreyDark,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _shimmerBox(width: 150, height: 20),
                    _shimmerBox(width: 100, height: 30),
                  ],
                ),
                10.height,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _shimmerBox(width: 80, height: 15),
                        const SizedBox(height: 5),
                        _shimmerBox(width: 100, height: 20),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _shimmerBox(width: 80, height: 15),
                        const SizedBox(height: 5),
                        _shimmerBox(width: 100, height: 20),
                      ],
                    ),
                  ],
                ),
                10.height,
                _shimmerBox(width: double.infinity, height: 40),
                10.height,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _shimmerBox(width: 100, height: 40),
                    _shimmerBox(width: 100, height: 40),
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
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
