import 'package:flutter/material.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/date_conversion.dart';

class TripHistoryCard extends StatelessWidget {
  final String? route;
  final String? dateOfTrip;
  final String? onBoardedCount;
  final String? startTime;
  final String? endTime;
  final VoidCallback? onTap;

  const TripHistoryCard({
    super.key,
    this.route,
    this.dateOfTrip,
    this.onBoardedCount,
    this.startTime,
    this.endTime,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.white.withOpacity(0.08),
                  AppColors.white.withOpacity(0.03),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.white.withOpacity(0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            route ?? "Unknown Route",
                            style: AppTextStyle.mediumHeader.copyWith(
                              color: AppColors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          4.height,
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 14,
                                color: AppColors.dateTextColor,
                              ),
                              6.width,
                              Text(
                                DateTimeConversion.formatDateTimeString(
                                        dateOfTrip) ??
                                    "Date not available",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.dateTextColor,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Status indicator
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.green.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'Completed',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: Colors.green,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),

                16.height,

                // Divider
                Container(
                  height: 1,
                  width: double.infinity,
                  color: AppColors.white.withOpacity(0.1),
                ),

                16.height,

                // Trip Details Section
                Row(
                  children: [
                    Expanded(
                      child: _buildTripInfoColumn(
                        icon: Icons.people_outline,
                        title: "Passengers",
                        value: (onBoardedCount != null &&
                                onBoardedCount!.isNotEmpty)
                            ? onBoardedCount!
                            : "0",
                        subtitle: "onboarded",
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: AppColors.white.withOpacity(0.1),
                    ),
                    Expanded(
                      child: _buildTripInfoColumn(
                        icon: Icons.play_circle_outline,
                        title: "Started",
                        value: startTime ?? "--:--",
                        subtitle: null,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: AppColors.white.withOpacity(0.1),
                    ),
                    Expanded(
                      child: _buildTripInfoColumn(
                        icon: Icons.stop_circle_outlined,
                        title: "Ended",
                        value: endTime ?? "--:--",
                        subtitle: null,
                      ),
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

  Widget _buildTripInfoColumn({
    required IconData icon,
    required String title,
    required String value,
    String? subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Icon(
            icon,
            size: 20,
            color: AppColors.dateTextColor,
          ),
          4.height,
          Text(
            title,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.dateTextColor,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
          2.height,
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              text: value,
              style: AppTextStyle.mediumHeader.copyWith(
                color: AppColors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              children: subtitle != null
                  ? [
                      TextSpan(
                        text: '\n$subtitle',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.dateTextColor,
                          fontSize: 10,
                        ),
                      ),
                    ]
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
