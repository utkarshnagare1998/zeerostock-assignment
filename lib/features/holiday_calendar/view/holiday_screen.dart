// holiday_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../controller/holiday_calendar_controller.dart';
import '../model/holiday_response_model.dart';

class HolidayScreen extends StatelessWidget {
  const HolidayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HolidayController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getAllHolidays(page: 1, pageSize: 10, reset: true);
    });

    return Scaffold(
      backgroundColor: const Color(0xFF2C2E3E),
      appBar: AppBar(
        title:  Text(
          'Holidays',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        elevation: 0,
        backgroundColor: const Color(0xFFADD500),
        foregroundColor: const Color(0xFF2C2E3E),
        actions: [
          GetBuilder<HolidayController>(
            id: controller.uiUpdate,
            builder: (ctrl) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C2E3E).withValues(alpha:0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: PopupMenuButton<int>(
                  icon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${ctrl.selectedYear}',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C2E3E),
                        ),
                      ),
                     4.width,
                      const Icon(Icons.arrow_drop_down, color: Color(0xFF2C2E3E)),
                    ],
                  ),
                  offset: const Offset(0, 40),
                  color: const Color(0xFF3A3D50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onSelected: (year) => ctrl.changeYear(year),
                  itemBuilder: (context) => ctrl.availableYears
                      .map((year) => PopupMenuItem(
                            value: year,
                            child: Row(
                              children: [
                                Icon(
                                  year == ctrl.selectedYear
                                      ? Icons.check_circle
                                      : Icons.circle_outlined,
                                  size: 20,
                                  color: year == ctrl.selectedYear
                                      ? const Color(0xFFADD500)
                                      : Colors.grey,
                                ),
                                12.width,
                                Text(
                                  '$year',
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    fontWeight: year == ctrl.selectedYear
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: year == ctrl.selectedYear
                                        ? const Color(0xFFADD500)
                                        : Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              );
            },
          ),
        ],
      ),
      body: GetBuilder<HolidayController>(
        id: controller.uiUpdate,
        builder: (ctrl) {
          if (ctrl.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.parentBgColor,
              ),
            );
          }

          if (ctrl.allHolidays.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.event_busy_rounded,
                    size: 100,
                    color: Colors.grey[700],
                  ),
                  16.height,
                   Text(
                    'No holidays found',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                  8.height,
                  Text(
                    'There are no holidays for ${ctrl.selectedYear}',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 14,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF3A3D50),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.parentBgColor.withValues(alpha:0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                   _buildStatItem(
                      'Upcoming',
                      '${ctrl.allHolidays.where((h) => ctrl.isHolidayInFuture(h.date)).length}',
                      Icons.upcoming_rounded,
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: Colors.white.withValues(alpha:0.2),
                    ),
                     _buildStatItem(
                      'Total Holidays',
                      '${ctrl.totalHolidays}',
                      Icons.event_note_rounded,
                    ),
                    
                  ],
                ),
              ),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (scrollInfo) {
                    if (scrollInfo.metrics.pixels ==
                            scrollInfo.metrics.maxScrollExtent &&
                        !ctrl.isPaginationLoading &&
                        ctrl.currentPage < ctrl.totalPages) {
                      ctrl.fetchHolidays();
                    }
                    return true;
                  },
                  child: RefreshIndicator(
                    color: AppColors.parentBgColor,
                    backgroundColor: const Color(0xFF3A3D50),
                    onRefresh: () async {
                      await ctrl.getAllHolidays(
                          page: 1, pageSize: 10, reset: true);
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: ctrl.allHolidays.length +
                          (ctrl.isPaginationLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == ctrl.allHolidays.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(
                                color: AppColors.parentBgColor,
                              ),
                            ),
                          );
                        }

                        final holiday = ctrl.allHolidays[index];
                        return _HolidayCard(
                          holiday: holiday,
                          isFuture: ctrl.isHolidayInFuture(holiday.date),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: () {
      //     ToastServices.success(
      //       'Coming Soon',
      //       'Add holiday feature will be available soon',
      //     );
      //   },
      //   backgroundColor: const Color(0xFFADD500),
      //   foregroundColor: const Color(0xFF2C2E3E),
      //   icon: const Icon(Icons.add),
      //   label: const Text(
      //     'Add Holiday',
      //     style: TextStyle(fontWeight: FontWeight.w600),
      //   ),
      // ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.parentBgColor, size: 28),
       8.height,
        Text(
          value,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 12,
            color: Colors.white70,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _HolidayCard extends StatelessWidget {
  final Holiday holiday;
  final bool isFuture;

  const _HolidayCard({
    required this.holiday,
    required this.isFuture,
  });

  @override
  Widget build(BuildContext context) {
    if (holiday.date == null) {
      return const SizedBox.shrink();
    }

    final holidayDate = holiday.date!;
    final dayName = DateFormat('EEEE').format(holidayDate);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF3A3D50),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isFuture
              ? AppColors.parentBgColor.withValues(alpha:0.5)
              : Colors.white.withValues(alpha:0.1),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showHolidayDetails(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date Box
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: isFuture
                        ? AppColors.parentBgColor
                        : const Color(0xFF4A4D60),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('dd').format(holidayDate),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: isFuture
                              ? const Color(0xFF2C2E3E)
                              : Colors.white70,
                        ),
                      ),
                      Text(
                        DateFormat('MMM').format(holidayDate).toUpperCase(),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isFuture
                              ? const Color(0xFF2C2E3E)
                              : Colors.white70,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                16.width,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              holiday.name ?? 'Unnamed Holiday',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (holiday.type != null) ...[
                            8.width,
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: holiday.type == 'mandatory'
                                    ? Colors.orange.withValues(alpha:0.2)
                                    : const Color(0xFF6B9EFF).withValues(alpha:0.2),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: holiday.type == 'mandatory'
                                      ? Colors.orange
                                      : const Color(0xFF6B9EFF),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                holiday.type == 'mandatory'
                                    ? 'Mandatory'
                                    : 'Optional',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: holiday.type == 'mandatory'
                                      ? Colors.orange
                                      : const Color(0xFF6B9EFF),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                     8.height,
                      Row(
                        children: [
                          const Icon(Icons.calendar_today,
                              size: 14, color: Colors.white54),
                         6.width,
                          Text(
                            dayName,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 13,
                              color: Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (isFuture) ...[
                           8.width,
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.parentBgColor.withValues(alpha:0.2),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: AppColors.parentBgColor,
                                  width: 1,
                                ),
                              ),
                              child:  Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.upcoming,
                                      size: 10, color: AppColors.parentBgColor),
                                  3.width,
                                  Text(
                                    'Upcoming',
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFFADD500),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (holiday.location != null ||
                          holiday.department != null) ...[
                        8.height,
                        if (holiday.location != null && holiday.location!.name != null)
                          Row(
                            children: [
                              const Icon(Icons.location_on,
                                  size: 14, color: Color(0xFFFF6B6B)),
                              6.width,
                              Expanded(
                                child: Text(
                                  holiday.location!.name!,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 12,
                                    color: Colors.white70,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        if (holiday.department != null && holiday.department!.name != null) ...[
                        4.height,
                          Row(
                            children: [
                              const Icon(Icons.business,
                                  size: 14, color: Color(0xFF6B9EFF)),
                             6.width,
                              Expanded(
                                child: Text(
                                  holiday.department!.name!.trim(),
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 12,
                                    color: Colors.white70,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showHolidayDetails(BuildContext context) {
    if (holiday.date == null) return;

    final holidayDate = holiday.date!;
    final formattedDate = DateFormat('EEEE, dd MMMM yyyy').format(holidayDate);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF3A3D50),
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            24.height,
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isFuture
                        ? AppColors.parentBgColor
                        : const Color(0xFF4A4D60),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.event,
                    color: isFuture ? const Color(0xFF2C2E3E) : Colors.white70,
                    size: 28,
                  ),
                ),
               16.width,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        holiday.name ?? 'Unnamed Holiday',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (holiday.type != null) ...[
                       4.height,
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: holiday.type == 'mandatory'
                                ? Colors.orange.withValues(alpha:0.2)
                                : const Color(0xFF6B9EFF).withValues(alpha:0.2),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: holiday.type == 'mandatory'
                                  ? Colors.orange
                                  : const Color(0xFF6B9EFF),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            holiday.type == 'mandatory'
                                ? 'Mandatory Holiday'
                                : 'Optional Holiday',
                            style: AppTextStyle.mediumNormalText.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: holiday.type == 'mandatory'
                                  ? Colors.orange
                                  : const Color(0xFF6B9EFF),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            24.height,
            Divider(color: Colors.white.withValues(alpha:0.1)),
            16.height,
            _detailRow(Icons.calendar_month, 'Date', formattedDate),
            if (holiday.location != null && holiday.location!.name != null)
              _detailRow(Icons.location_on, 'Location', holiday.location!.name!),
            if (holiday.department != null && holiday.department!.name != null)
              _detailRow(Icons.business, 'Department',
                  holiday.department!.name!.trim()),
            if (holiday.description != null && holiday.description!.isNotEmpty)
              _detailRow(Icons.description, 'Description', holiday.description!),
         16.height,
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF4A4D60),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: const Color(0xFFADD500)),
          ),
          16.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 12,
                    color: Colors.white54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                4.height,
                Text(
                  value,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 15,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}