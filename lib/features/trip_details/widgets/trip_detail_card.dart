import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';
import '../model/trips_retrieved_model.dart';

class TripDetailCard extends StatelessWidget {
  const TripDetailCard({
    super.key,
    required this.trip,
    this.onViewPressed,
    this.onTap,
    this.margin,
    this.onPaymentHistoryTap,
  });

  final Datum trip;
  final VoidCallback? onViewPressed;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onPaymentHistoryTap;

  @override
  Widget build(BuildContext context) {
    final String driverName = _buildDriverName(trip.driver);
    final String startTime = _formatTime(trip.startTime);
    final String endTime = _formatTime(trip.endTime?.toString());

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap ?? onViewPressed,
        child: Container(
          margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.divideColor.withOpacity(0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Route Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: _getStatusColor().withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.route,
                                  color: _getStatusColor(),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      trip.route?.boardingPoint ?? 'N/A',
                                      style: AppTextStyle.largeHeader.copyWith(
                                        color: AppColors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.arrow_forward,
                                          size: 12,
                                          color: AppColors.hintTextColor,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            trip.route?.droppingPoint ?? 'N/A',
                                            style: AppTextStyle.mediumNormalText.copyWith(
                                              color: AppColors.hintTextColor,
                                              fontSize: 13,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Payment History link
                        TextButton(
                          onPressed: onPaymentHistoryTap,
                          child: Text(
                            'Payment History',
                            style: AppTextStyle.smallHeader.copyWith(
                              color: AppColors.parentBgColor,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        _StatusChip(status: trip.status),
                      ],
                    ),
                  ],
                ),
              ),

              // Divider
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Divider(
                  color: AppColors.divideColor.withOpacity(0.3),
                  height: 1,
                ),
              ),

              // Content Section
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Driver Info
                    _DetailTile(
                      icon: Icons.person_outline,
                      label: 'Driver',
                      value: driverName,
                      iconColor: AppColors.blueColor,
                    ),
                    const SizedBox(height: 12),

                    // Time Info
                    Row(
                      children: [
                        Expanded(
                          child: _DetailTile(
                            icon: Icons.access_time,
                            label: 'Start Time',
                            value: startTime,
                            iconColor: AppColors.greenColor,
                            isCompact: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DetailTile(
                            icon: Icons.event_available,
                            label: 'End Time',
                            value: endTime,
                            iconColor: AppColors.yellowColor,
                            isCompact: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Additional Info
                    Row(
                      children: [
                        Expanded(
                          child: _DetailTile(
                            icon: Icons.people_outline,
                            label: 'Participants',
                            value: (trip.participantsCount ?? 0).toString(),
                            iconColor: AppColors.brushOranageColor,
                            isCompact: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DetailTile(
                            icon: Icons.category_outlined,
                            label: 'Type',
                            value: trip.type ?? 'N/A',
                            iconColor: Colors.purple,
                            isCompact: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Button Section
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: onViewPressed ?? onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _getStatusColor(),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'View Details',
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (trip.status?.toLowerCase()) {
      case 'completed':
      case 'done':
        return AppColors.greenColor;
      case 'ongoing':
      case 'active':
        return AppColors.blueColor;
      case 'cancelled':
      case 'canceled':
        return AppColors.redColorDark;
      default:
        return AppColors.brushOranageColor;
    }
  }

  String _buildDriverName(Driver? driver) {
    final String first = driver?.firstName?.trim() ?? '';
    final String last = driver?.lastName?.trim() ?? '';
    final String title = driver?.title?.trim() ?? '';
    final String combined =
        [title, first, last].where((e) => e.isNotEmpty).join(' ');
    return combined.isEmpty ? 'N/A' : combined;
  }

  String _formatTime(String? time) {
    if (time == null || time.isEmpty) return 'N/A';
    final List<String> patterns = ['HH:mm:ss', 'HH:mm', 'h:mm a'];
    for (final pattern in patterns) {
      try {
        final DateTime parsed = DateFormat(pattern).parse(time);
        return DateFormat('h:mm a').format(parsed);
      } catch (_) {}
    }
    return time;
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    this.isCompact = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor.withOpacity(0.3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.divideColor.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              size: 16,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyle.smallHeader.copyWith(
                    color: AppColors.hintTextColor,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTextStyle.mediumHeader.copyWith(
                    color: AppColors.white,
                    fontSize: isCompact ? 13 : 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({this.status});

  final String? status;

  Color _getColor() {
    switch (status?.toLowerCase()) {
      case 'completed':
      case 'done':
        return AppColors.greenColor;
      case 'ongoing':
      case 'active':
        return AppColors.blueColor;
      case 'cancelled':
      case 'canceled':
        return AppColors.redColorDark;
      default:
        return AppColors.brushOranageColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        (status ?? 'Unknown').toUpperCase(),
        style: AppTextStyle.smallHeader.copyWith(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}