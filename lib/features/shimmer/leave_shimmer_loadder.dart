import 'package:flutter/material.dart';
import 'package:office_book_app/features/shimmer/task_shimmer_loadder.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:shimmer/shimmer.dart';

import '../../utils/constants/app_colors.dart';

class LeaveShimmerLoader extends StatelessWidget {
  const LeaveShimmerLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBaseColor,
      highlightColor: AppColors.shimmmerHighlightColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 180,
            height: 22,
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: AppColors.shimmerGreyDark,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Container(
            width: 80,
            height: 20,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.shimmerGreyDark,
              borderRadius: BorderRadius.circular(4),
            ),
          ),

          Column(children: [
         SingleChildScrollView(
          scrollDirection: Axis.horizontal,
           child: Row(
             children: [
               Container(
                  width: 80,
                  height: 80,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: AppColors.shimmerGreyDark,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
           10.width,
                  Container(
                  width:  80,
                  height:  80,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: AppColors.shimmerGreyDark,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                  10.width,
                  Container(
                  width: 80,
                  height: 80,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: AppColors.shimmerGreyDark,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                  10.width,
                  Container(
                  width: 80,
                  height: 80,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: AppColors.shimmerGreyDark,
                    borderRadius: BorderRadius.circular(10),
                  ),
       
                ),
                      10.width,
                  Container(
                  width: 80,
                  height: 80,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: AppColors.shimmerGreyDark,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
             ],
           ),
         ),
         ],),
          // GridView.count(
          //   shrinkWrap: true,
          //   physics: const NeverScrollableScrollPhysics(),
          //   crossAxisCount: 2,
          //   mainAxisSpacing: 16,
          //   crossAxisSpacing: 16,
          //   childAspectRatio: 1.5,
          //   children: List.generate(
          //     4,
          //     (index) => Container(
          //       decoration: BoxDecoration(
          //         color: AppColors.shimmerGreyDark,
          //         borderRadius: BorderRadius.circular(4),
          //       ),
          //       child: Column(
          //         mainAxisAlignment: MainAxisAlignment.center,
          //         children: [
          //           Container(
          //             width: 100,
          //             height: 16,
          //             margin: const EdgeInsets.only(bottom: 16),
          //             decoration: BoxDecoration(
          //               color: AppColors.shimmerGreyDark,
          //               borderRadius: BorderRadius.circular(4),
          //             ),
          //           ),
          //           Container(
          //             width: 60,
          //             height: 16,
          //             decoration: BoxDecoration(
          //               color: AppColors.shimmerGreyDark,
          //               borderRadius: BorderRadius.circular(4),
          //             ),
          //           ),
          //         ],
          //       ),
          //     ),
          //   ),
          // ),
          10.height,
          Container(
            width: 120,
            height: 20,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.shimmerGreyDark,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
            itemBuilder: (context, index) {
              return Container(
                height: 100,
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.shimmerGreyDark,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 100,
                      height: 16,
                      decoration: BoxDecoration(
                        color: AppColors.shimmerGreyDark,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 120,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppColors.shimmerGreyDark,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        Container(
                          width: 80,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.shimmerGreyDark,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          16.height,
          Center(
            child: Container(
              width: double.infinity,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.shimmerGreyDark,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
