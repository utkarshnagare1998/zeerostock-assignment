import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/date_conversion.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../model/trips_card_details_model.dart' as card_detail;

class TripDetailBottomSheet extends StatelessWidget {
  const TripDetailBottomSheet({super.key, required this.tripDetail});

  final card_detail.Data tripDetail;

  @override
  Widget build(BuildContext context) {
    final String routeTitle =
        '${tripDetail.boardingPoint?.boardingPoint ?? 'Not specified'} → ${tripDetail.droppingPoint?.boardingPoint ?? 'Not specified'}';

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.backgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha:0.2),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag Handle
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.hintTextColor.withValues(alpha:0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.blueColor.withValues(alpha:0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.route,
                        color: AppColors.blueColor,
                        size: 24,
                      ),
                    ),
                    12.width,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Trip Details',
                            style: AppTextStyle.largeHeader.copyWith(
                              color: AppColors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          4.height,
                          Text(
                            routeTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.hintTextColor,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.divideColor.withValues(alpha:0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: AppColors.white, size: 20),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Trip Schedule Section
                      _buildSectionHeader(
                        icon: Icons.schedule,
                        title: 'Trip Schedule',
                        color: AppColors.greenColor,
                      ),
                      12.height,
                      _buildScheduleCard(),
                      24.height,

                      // Route Information Section
                      _buildSectionHeader(
                        icon: Icons.map,
                        title: 'Route Information',
                        color: AppColors.blueColor,
                      ),
                      12.height,
                      _buildRouteCard(),
                      24.height,

                      // Driver Information Section
                      _buildSectionHeader(
                        icon: Icons.person,
                        title: 'Driver Information',
                        color: AppColors.brushOranageColor,
                      ),
                      12.height,
                      _buildDriverCard(),
                      24.height,

                      // Caretaker Information Section
                       if (tripDetail.caretaker != null) ...[
                        _buildSectionHeader(
                          icon: Icons.person_outline,
                          title: 'Caretaker Information',
                          color: Colors.purple,
                        ),
                        12.height,
                        _buildCaretakerCard(),
                        24.height,
                      ],

                      // Vehicle Information Section
                      _buildSectionHeader(
                        icon: Icons.directions_bus,
                        title: 'Vehicle Information',
                        color: Colors.purple,
                      ),
                      12.height,
                      _buildVehicleCard(),
                      20.height,
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha:0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        10.width,
        Text(
          title.toUpperCase(),
          style: AppTextStyle.smallHeader.copyWith(
            color: AppColors.hintTextColor,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.divideColor.withValues(alpha:0.2),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.event,
                  label: 'Start Date',
                  value: DateTimeConversion.formatBackendDateWithIST(tripDetail.startDate.toString()),
                  iconColor: AppColors.greenColor,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.divideColor.withValues(alpha:0.3),
                margin: const EdgeInsets.symmetric(horizontal: 12),
              ),
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.access_time,
                  label: 'Start Time',
                  value: _formatTime(tripDetail.startTime),
                  iconColor: AppColors.greenColor,
                ),
              ),
            ],
          ),
          16.height,
          Container(
            height: 1,
            color: AppColors.divideColor.withValues(alpha:0.2),
          ),
          16.height,
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.event_available,
                  label: 'End Date',
                  value: DateTimeConversion.formatBackendDateWithIST(tripDetail.endDate.toString()),
                  iconColor: AppColors.yellowColor,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.divideColor.withValues(alpha:0.3),
                margin: const EdgeInsets.symmetric(horizontal: 12),
              ),
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.schedule,
                  label: 'End Time',
                  value: _formatTime(tripDetail.endTime),
                  iconColor: AppColors.yellowColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.divideColor.withValues(alpha:0.2),
        ),
      ),
      child: Column(
        children: [
          _buildDataRow(
            label: 'Route Number',
            value: (tripDetail.route?.routeNumber ?? '').toString(),
            icon: Icons.numbers,
          ),
          16.height,
          _buildLocationRow(
            label: 'Boarding Point',
            value: tripDetail.boardingPoint?.boardingPoint ?? 'Not specified',
            icon: Icons.trip_origin,
            iconColor: AppColors.greenColor,
          ),
          12.height,
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Row(
              children: [
                Container(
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
                8.width,
                const Icon(
                  Icons.arrow_downward,
                  size: 16,
                  color: AppColors.hintTextColor,
                ),
              ],
            ),
          ),
          12.height,
          _buildLocationRow(
            label: 'Dropping Point',
            value: tripDetail.droppingPoint?.boardingPoint ?? 'Not specified',
            icon: Icons.location_on,
            iconColor: AppColors.redColorDark,
          ),
        ],
      ),
    );
  }

  Widget _buildDriverCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.divideColor.withValues(alpha:0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.brushOranageColor.withValues(alpha:0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              color: AppColors.brushOranageColor,
              size: 32,
            ),
          ),
          16.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Driver Name',
                  style: AppTextStyle.smallHeader.copyWith(
                    color: AppColors.hintTextColor,
                    fontSize: 11,
                  ),
                ),
                4.height,
                Text(
                  _driverName(tripDetail.driver),
                  style: AppTextStyle.mediumHeader.copyWith(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                12.height,
                Row(
                  children: [
                    const Icon(
                      Icons.phone,
                      size: 16,
                      color: AppColors.hintTextColor,
                    ),
                    6.width,
                    Text(
                      tripDetail.driver?.phone ?? 'Not available',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white.withValues(alpha:0.9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaretakerCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.divideColor.withValues(alpha:0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.purple.withValues(alpha:0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline,
              color: Colors.purple,
              size: 32,
            ),
          ),
          16.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Caretaker Name',
                  style: AppTextStyle.smallHeader.copyWith(
                    color: AppColors.hintTextColor,
                    fontSize: 11,
                  ),
                ),
                4.height,
                Text(
                  _caretakerName(tripDetail.caretaker),
                  style: AppTextStyle.mediumHeader.copyWith(
                    color: AppColors.white,
                    fontSize: 16,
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
    );
  }

  Widget _buildVehicleCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.divideColor.withValues(alpha:0.2),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.confirmation_number,
                  label: 'Vehicle Number',
                  value: tripDetail.vehicle?.vehicleNumber ?? 'Not specified',
                  iconColor: Colors.purple,
                ),
              ),
            ],
          ),
          16.height,
          Container(
            height: 1,
            color: AppColors.divideColor.withValues(alpha:0.2),
          ),
          16.height,
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.category,
                  label: 'Vehicle Type',
                  value: tripDetail.vehicle?.vehicleType ?? 'Not specified',
                  iconColor: Colors.purple,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.divideColor.withValues(alpha:0.3),
                margin: const EdgeInsets.symmetric(horizontal: 12),
              ),
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.airline_seat_flat_angled_rounded,
                  label: 'Capacity',
                  value: (tripDetail.vehicle?.capacity ?? 0).toString(),
                  iconColor: Colors.purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 14,
              color: iconColor,
            ),
            6.width,
            Expanded(
              child: Text(
                label,
                style: AppTextStyle.smallHeader.copyWith(
                  color: AppColors.hintTextColor,
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        6.height,
        Text(
          value.isEmpty ? 'Not specified' : value,
          style: AppTextStyle.mediumHeader.copyWith(
            color: AppColors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildDataRow({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: AppColors.blueColor,
        ),
        12.width,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyle.smallHeader.copyWith(
                  color: AppColors.hintTextColor,
                  fontSize: 11,
                ),
              ),
              4.height,
              Text(
                value.isEmpty ? 'Not specified' : value,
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
    );
  }

  Widget _buildLocationRow({
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha:0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 16,
            color: iconColor,
          ),
        ),
        12.width,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyle.smallHeader.copyWith(
                  color: AppColors.hintTextColor,
                  fontSize: 11,
                ),
              ),
              4.height,
              Text(
                value,
                style: AppTextStyle.mediumHeader.copyWith(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // static String _formatDate(dynamic date) {
  //   if (date == null) return 'Not specified';
  //   try {
  //     if (date is DateTime) {
  //       return DateFormat('MMM dd, yyyy').format(date);
  //     }
  //     return DateFormat('MMM dd, yyyy').format(DateTime.parse(date.toString()));
  //   } catch (_) {
  //     return 'Not specified';
  //   }
  // }

  static String _formatTime(dynamic time) {
    if (time == null) return '-';
    final String timeStr = time.toString();
    final List<String> patterns = ['HH:mm:ss', 'HH:mm', 'h:mm a'];
    for (final pattern in patterns) {
      try {
        final DateTime parsed = DateFormat(pattern).parse(timeStr);
        return DateFormat('h:mm a').format(parsed);
      } catch (_) {}
    }
    return timeStr;
  }

  static String _driverName(card_detail.Driver? driver) {
    final first = driver?.firstName?.trim() ?? '';
    final last = driver?.lastName?.trim() ?? '';
    final title = driver?.title?.trim() ?? '';
    final combined = [title, first, last].where((e) => e.isNotEmpty).join(' ');
    return combined.isEmpty ? 'Not assigned' : combined;
  }

  static String _caretakerName(card_detail.Caretaker? caretaker) {
    if (caretaker == null) return 'Not assigned';
    final first = caretaker.firstName?.trim() ?? '';
    final last = caretaker.lastName?.trim() ?? '';
    final combined = [first, last].where((e) => e.isNotEmpty).join(' ');
    // Handle case where id is present but names are empty? unlikely but good to have fallback
    if (combined.isEmpty && (caretaker.id?.isNotEmpty ?? false)) return 'Caretaker #${caretaker.id}';
    return combined.isEmpty ? 'Not assigned' : combined;
  }
}