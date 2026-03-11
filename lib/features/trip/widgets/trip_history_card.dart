import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../widgets/trip_passengers_bottom_sheet.dart';

class TripHistoryCard extends StatelessWidget {
  final String? route;
  final String? dateOfTrip;
  final String? onBoardedCount;
  final String? startTime;
  final String? endTime;
  final String? type;
  final String? tripId;
  final String? routeId;
  final DateTime? startDate;
  final String? tripStatus;
  final DateTime? endDate;
  final VoidCallback? onTap;

  const TripHistoryCard({
    super.key,
    this.route,
    this.dateOfTrip,
    this.onBoardedCount,
    this.startTime,
    this.endTime,
    this.type,
    this.tripId,
    this.routeId,
    this.startDate,
    this.tripStatus,
    this.endDate,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 6),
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
                  AppColors.white.withValues(alpha:0.08),
                  AppColors.white.withValues(alpha:0.03),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.white.withValues(alpha:0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha:0.1),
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
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 14,
                                color: AppColors.dateTextColor,
                              ),
                              6.width,
                              Text(
                                DateTimeConversion.formatDateTimeString(
                                        dateOfTrip),
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.dateTextColor,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                                                    4.height,

                          Row(
                            children: [
                              if (type != null && type!.isNotEmpty) ...[
                            4.height,
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.parentBgColor.withValues(alpha:0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.parentBgColor.withValues(alpha:0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                type!.toUpperCase(),
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.parentBgColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],                         
                           9.width,

                              // Status indicator
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha:0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.green.withValues(alpha:0.3),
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
                          
                          
                        ],
                      ),
                    ),
                    
                  ],
                ),

                16.height,

                // Divider
                Container(
                  height: 1,
                  width: double.infinity,
                  color: AppColors.white.withValues(alpha:0.1),
                ),

                16.height,

                // Trip Details Section
                Row(
                  children: [
                    Expanded(
                      child: _buildPassengersColumn(
                        icon: Icons.people_outline,
                        title: "Passengers",
                        value: (onBoardedCount != null &&
                                onBoardedCount!.isNotEmpty)
                            ? onBoardedCount!
                            : "0",
                        subtitle: "onboarded",
                        tripId: tripId,
                        routeId: routeId,
                        type: type,
                        startDate: startDate,
                        startTime: startTime,
                        tripStatus: tripStatus,
                        endDate: endDate,
                        endTime: endTime,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: AppColors.white.withValues(alpha:0.1),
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
                      color: AppColors.white.withValues(alpha:0.1),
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

  Widget _buildPassengersColumn({
    required IconData icon,
    required String title,
    required String value,
    String? subtitle,
    String? tripId,
    String? routeId,
    String? type,
    DateTime? startDate,
    String? startTime,
    String? tripStatus,
    DateTime? endDate,
    String? endTime,
  }) {
    final passengerCount = int.tryParse(value) ?? 0;
    final isClickable = passengerCount > 0 && tripId != null && routeId != null;

    Widget content = Padding(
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

    if (isClickable) {
      return Builder(
        builder: (context) => GestureDetector(
          onTap: () {
            CommonBottomSheet.show(
              body: TripPassengersBottomSheet(
                tripId: tripId,
                routeId: routeId,
                type: type,
                tripStartDate: startDate,
                tripStartTime: startTime,
                tripStatus: tripStatus,
                tripEndDate: endDate,
                tripEndTime: endTime,
              ),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width,
                maxHeight: MediaQuery.of(context).size.height * 0.5,
              ),
            );
          },
          child:content,
           
          ),
        );
      
    }

    return content;
  }
}



