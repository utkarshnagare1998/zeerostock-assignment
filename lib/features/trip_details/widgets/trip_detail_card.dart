import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../model/trips_retrieved_model.dart';

class TripDetailCard extends StatelessWidget {
  const TripDetailCard({
    super.key,
    required this.trip,
    this.onViewPressed,
    this.onLiveTrackingPressed,
    this.onTap,
    this.margin,
  });

  final Datum trip;
  final VoidCallback? onViewPressed;
  final VoidCallback? onLiveTrackingPressed;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final String driverName = _buildDriverName(trip.driver);
    final String startTime = _formatTime(trip.startTime);
    final String endTime = _formatTime(trip.endTime?.toString());
    final bool isActiveTrip = _isActiveTrip(trip.status);

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap ?? onViewPressed,
        child: Container(
          margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.divideColor.withValues(alpha:0.2),
              width: 1.5,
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
              // Status Badge at Top
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: _getStatusColor().withValues(alpha:0.15),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: _getStatusColor().withValues(alpha:0.3),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: _getStatusColor(),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _getStatusIcon(),
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                        10.width,
                        Text(
                          'Trip Status',
                          style: AppTextStyle.smallHeader.copyWith(
                            color: AppColors.hintTextColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getStatusColor(),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        (trip.status ?? 'Unknown').toUpperCase(),
                        style: AppTextStyle.smallHeader.copyWith(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Route Section with Clear Labels
                    Text(
                      'ROUTE',
                      style: AppTextStyle.smallHeader.copyWith(
                        color: AppColors.hintTextColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                    12.height,
                    
                    // From Location
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.greenColor.withValues(alpha:0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.trip_origin,
                            color: AppColors.greenColor,
                            size: 16,
                          ),
                        ),
                        12.width,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'From',
                                style: AppTextStyle.smallHeader.copyWith(
                                  color: AppColors.hintTextColor,
                                  fontSize: 11,
                                ),
                              ),
                              2.height,
                              Text(
                                trip.route?.boardingPoint ?? 'Not specified',
                               // trip.boardingPoint?.boardingPoint ?? 'Not specified',
                                style: AppTextStyle.mediumHeader.copyWith(
                                  color: AppColors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    // Route Line
                    Padding(
                      padding: const EdgeInsets.only(left: 15, top: 4, bottom: 4),
                      child: Container(
                        width: 2,
                        height: 20,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.greenColor.withValues(alpha:0.5),
                              AppColors.redColorDark.withValues(alpha:0.5),
                            ],
                          ),
                        ),
                      ),
                    ),
                    
                    // To Location
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.redColorDark.withValues(alpha:0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.location_on,
                            color: AppColors.redColorDark,
                            size: 16,
                          ),
                        ),
                        12.width,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'To',
                                style: AppTextStyle.smallHeader.copyWith(
                                  color: AppColors.hintTextColor,
                                  fontSize: 11,
                                ),
                              ),
                              2.height,
                              Text(
                                trip.route?.droppingPoint ?? 'Not specified',
                              //  trip.droppingPoint?.boardingPoint ?? 'Not specified',
                                style: AppTextStyle.mediumHeader.copyWith(
                                  color: AppColors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    20.height,

                    // Driver Section
                    Text(
                      'DRIVER DETAILS',
                      style: AppTextStyle.smallHeader.copyWith(
                        color: AppColors.hintTextColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                    12.height,
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.blueColor.withValues(alpha:0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.blueColor.withValues(alpha:0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.blueColor.withValues(alpha:0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person,
                              color: AppColors.blueColor,
                              size: 20,
                            ),
                          ),
                          12.width,
                          Expanded(
                            child: Text(
                              driverName,
                              style: AppTextStyle.mediumHeader.copyWith(
                                color: AppColors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),

                    20.height,

                    // Caretaker Section
                    if (trip.caretaker != null) ...[
                      Text(
                        'CARETAKER DETAILS',
                        style: AppTextStyle.smallHeader.copyWith(
                          color: AppColors.hintTextColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                      12.height,
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.purple.withValues(alpha:0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.purple.withValues(alpha:0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.purple.withValues(alpha:0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.person_outline,
                                color: Colors.purple,
                                size: 20,
                              ),
                            ),
                            12.width,
                            Expanded(
                              child: Text(
                                _buildCaretakerName(trip.caretaker),
                                style: AppTextStyle.mediumHeader.copyWith(
                                  color: AppColors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      20.height,
                    ],

                    20.height,

                    // Trip Info Grid
                    Text(
                      'TRIP INFORMATION',
                      style: AppTextStyle.smallHeader.copyWith(
                        color: AppColors.hintTextColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                    12.height,
                    
                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.access_time,
                            label: 'Start Time',
                            value: startTime,
                            iconColor: AppColors.greenColor,
                          ),
                        ),
                        12.width,
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.event_available,
                            label: 'End Time',
                            value: endTime,
                            iconColor: AppColors.yellowColor,
                          ),
                        ),
                      ],
                    ),
                    12.height,
                    
                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.people,
                            label: 'Passengers',
                            value: (trip.participantsCount ?? 0).toString(),
                            iconColor: AppColors.brushOranageColor,
                          ),
                        ),
                        12.width,
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.directions_bus,
                            label: 'Trip Type',
                            value: trip.type ?? 'N/A',
                            iconColor: Colors.purple,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: onViewPressed ?? onTap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _getStatusColor(),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.visibility, size: 20),
                              10.width,
                              Flexible(
                                child: Text(
                                  'View Details',
                                  style: AppTextStyle.mediumHeader.copyWith(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                              8.width,
                              const Icon(Icons.arrow_forward, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (isActiveTrip) 12.width,
                    if (isActiveTrip)
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: onLiveTrackingPressed,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.parentBgColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.directions_bus, size: 20),
                                10.width,
                                Flexible(
                                  child: Text(
                                    'Live Tracking',
                                    style: AppTextStyle.mediumHeader.copyWith(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isActiveTrip(String? status) {
    final normalized = status?.toLowerCase().trim();
    return normalized == 'active' || normalized == 'ongoing';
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

  IconData _getStatusIcon() {
    switch (trip.status?.toLowerCase()) {
      case 'completed':
      case 'done':
        return Icons.check_circle;
      case 'ongoing':
      case 'active':
        return Icons.play_circle_filled;
      case 'cancelled':
      case 'canceled':
        return Icons.cancel;
      default:
        return Icons.schedule;
    }
  }

  String _buildDriverName(Driver? driver) {
    final String first = driver?.firstName?.trim() ?? '';
    final String last = driver?.lastName?.trim() ?? '';
    final String title = driver?.title?.trim() ?? '';
    final String combined =
        [title, first, last].where((e) => e.isNotEmpty).join(' ');
    return combined.isEmpty ? 'Driver not assigned' : combined;
  }

  String _buildCaretakerName(Caretaker? caretaker) {
    if (caretaker == null) return 'Not assigned';
    final String first = caretaker.firstName?.trim() ?? '';
    final String last = caretaker.lastName?.trim() ?? '';
    final String combined =
        [first, last].where((e) => e.isNotEmpty).join(' ');
    return combined.isEmpty ? 'Not assigned' : combined;
  }

  String _formatTime(String? time) {
    if (time == null || time.isEmpty) return '00:00';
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

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor.withValues(alpha:0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.divideColor.withValues(alpha:0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: iconColor,
              ),
              6.width,
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyle.smallHeader.copyWith(
                    color: AppColors.hintTextColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          6.height,
          Text(
            value,
            style: AppTextStyle.mediumHeader.copyWith(
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}