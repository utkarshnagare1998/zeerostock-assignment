import 'package:flutter/material.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

class TripHistoryCard extends StatelessWidget {
  final String? route;
  final String? dateOfTrip;
  final String? onBoardedCount;
  final String? startTime;
  final String? endTime;

  const TripHistoryCard({
    super.key,
    this.route,
    this.dateOfTrip,
    this.onBoardedCount,
    this.startTime,
    this.endTime,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            route ?? "--",
            style: AppTextStyle.mediumHeader.copyWith(
              color: AppColors.white,
              fontSize: 15,
            ),
          ),
          Text(
            "On ${dateOfTrip ?? "--"}",
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.dateTextColor,
              fontSize: 14,
            ),
          ),
          5.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTripInfoColumn(
                title: "Pickup",
                value: (onBoardedCount != null && onBoardedCount!.isNotEmpty)
                    ? "OnBoarded - $onBoardedCount"
                    : "--",
              ),
              _buildTripInfoColumn(
                title: "Started",
                value: startTime ?? "--",
              ),
              _buildTripInfoColumn(
                title: "Ended",
                value: endTime ?? "--",
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTripInfoColumn({required String title, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.dateTextColor,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: AppTextStyle.mediumHeader.copyWith(
            color: AppColors.white,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
