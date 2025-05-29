import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../../utils/constants/app_colors.dart';



class LibraryShimmerLoader extends StatelessWidget {
  const LibraryShimmerLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: Card(
            color: AppColors.backgroundColor,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Shimmer.fromColors(
                baseColor: AppColors.shimmerBaseColor,
                highlightColor: AppColors.shimmmerHighlightColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Book Image Shimmer
                        Container(
                          width: 80,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.shimmerGreyDark,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Book Details Shimmer
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 20,
                                width: double.infinity,
                                color: AppColors.shimmerGreyDark,
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 16,
                                width: 150,
                                color: AppColors.shimmerGreyDark,
                              ),
                              const SizedBox(height: 12),
                              Container(
                                height: 24,
                                width: 120,
                                color: AppColors.shimmerGreyDark,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Additional Info Shimmer
                    Column(
                      children: List.generate(4, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Container(
                                height: 12,
                                width: 100,
                                color: AppColors.shimmerGreyDark,
                              ),
                              const SizedBox(width: 8),
                              Container(
                                height: 12,
                                width: 80,
                                color: AppColors.shimmerGreyDark,
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    // Button Shimmer
                    Container(
                      height: 45,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.shimmerGreyDark,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
