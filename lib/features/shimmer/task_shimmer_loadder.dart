import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:shimmer/shimmer.dart';

import '../../utils/constants/app_colors.dart';

class TaskShimmerLoader extends StatelessWidget {
  const TaskShimmerLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              3,
              (index) => const ShimmerContainer(width: 100, height: 80),
            ),
          ),
        ),
        20.height,
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: 2,
            itemBuilder: (context, index) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 16.0),
                child: ShimmerContainer(width: double.infinity, height: 80),
              );
            },
          ),
        ),
      ],
    );
  }
}

class ShimmerContainer extends StatelessWidget {
  final double width;
  final double height;

  const ShimmerContainer(
      {super.key, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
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
