import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../model/trips_card_details_model.dart' as card_detail;

class TripDetailPopup extends StatelessWidget {
  const TripDetailPopup({super.key, required this.tripDetail});

  final card_detail.Data tripDetail;

  @override
  Widget build(BuildContext context) {
    final String routeTitle =
        '${tripDetail.route?.boardingPoint ?? '-'} - ${tripDetail.route?.droppingPoint ?? '-'}';

    return Dialog(
      backgroundColor: AppColors.backgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.92,
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Trip Details',
                            style: AppTextStyle.largeHeader
                                .copyWith(color: AppColors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            routeTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.mediumNormalText
                                .copyWith(color: AppColors.hintTextColor),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(
                        Icons.close,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _sectionDivider(),
                const SizedBox(height: 12),
                const _SectionTitle(title: 'Trip Information'),
                _doubleRow(
                  leftLabel: 'Start Date',
                  leftValue: _formatDate(tripDetail.startDate),
                  rightLabel: 'Start Time',
                  rightValue: _formatTime(tripDetail.startTime),
                ),
                const SizedBox(height: 12),
                _doubleRow(
                  leftLabel: 'End Date',
                  leftValue: _formatDate(tripDetail.endDate),
                  rightLabel: 'End Time',
                  rightValue: _formatTime(tripDetail.endTime),
                ),
                const SizedBox(height: 16),
                _sectionDivider(),
                const SizedBox(height: 12),
                const _SectionTitle(title: 'Route Information'),
                _doubleRow(
                  leftLabel: 'Route Number',
                  leftValue: (tripDetail.route?.routeNumber ?? '').toString(),
                  rightLabel: 'Boarding Point',
                  rightValue: tripDetail.route?.boardingPoint ?? '-',
                ),
                const SizedBox(height: 12),
                _infoRow(
                  label: 'Dropping Point',
                  value: tripDetail.route?.droppingPoint ?? '-',
                ),
                const SizedBox(height: 16),
                _sectionDivider(),
                const SizedBox(height: 12),
                const _SectionTitle(title: 'Driver Information'),
                _doubleRow(
                  leftLabel: 'Name',
                  leftValue: _driverName(tripDetail.driver),
                  rightLabel: 'Phone',
                  rightValue: tripDetail.driver?.phone ?? '-',
                ),
                const SizedBox(height: 16),
                _sectionDivider(),
                const SizedBox(height: 12),
                const _SectionTitle(title: 'Vehicle Information'),
                _doubleRow(
                  leftLabel: 'Vehicle Number',
                  leftValue: tripDetail.vehicle?.vehicleNumber ?? '-',
                  rightLabel: 'Vehicle Type',
                  rightValue: tripDetail.vehicle?.vehicleType ?? '-',
                ),
                const SizedBox(height: 12),
                _infoRow(
                  label: 'Capacity',
                  value: (tripDetail.vehicle?.capacity ?? '').toString(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _formatDate(dynamic date) {
    if (date == null) return '-';
    try {
      if (date is DateTime) {
        return DateFormat('dd/MM/yyyy').format(date);
      }
      return DateFormat('dd/MM/yyyy').format(DateTime.parse(date.toString()));
    } catch (_) {
      return '-';
    }
  }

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
    return combined.isEmpty ? '-' : combined;
  }

  Widget _infoRow({required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.mediumNormalText
                  .copyWith(color: AppColors.hintTextColor),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style:
                  AppTextStyle.mediumHeader.copyWith(color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _doubleRow({
    required String leftLabel,
    required String leftValue,
    required String rightLabel,
    required String rightValue,
  }) {
    return Row(
      children: [
        Expanded(child: _infoRow(label: leftLabel, value: leftValue)),
        const SizedBox(width: 12),
        Expanded(child: _infoRow(label: rightLabel, value: rightValue)),
      ],
    );
  }

  Widget _sectionDivider() {
    return const Divider(color: AppColors.divideColor, thickness: 1);
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style:
            AppTextStyle.smallHeader.copyWith(color: AppColors.white),
      ),
    );
  }
}


