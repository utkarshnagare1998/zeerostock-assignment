import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/hostel_attendance_controller.dart';
import '../widget/hostel_attendance_card.dart';
import '../widget/hostel_attendance_shimmer_loader.dart';

class HostelAttendanceScreen extends StatefulWidget {
  const HostelAttendanceScreen({super.key});

  @override
  State<HostelAttendanceScreen> createState() => _HostelAttendanceScreenState();
}

class _HostelAttendanceScreenState extends State<HostelAttendanceScreen> with BackNavigationHandler {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = Get.put(HostelAttendanceController());
      controller.fetchHostelStudents(isInitialLoad: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.put(HostelAttendanceController());

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final shouldExit = await handleBackPress(context);
        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: AppColors.backgroundColor,
        drawer: const CustomDrawer(),
        body: Stack(
          children: [
            Column(
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
                
                _buildExpandableFiltersSection(controller, context),

                12.height,

                Expanded(
                  child: GetBuilder<HostelAttendanceController>(
                    builder: (_) {
                      if (controller.isLoading) {
                        return const HostelAttendanceShimmerLoader();
                      }

                      if (controller.errorMessage != null) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: AppColors.redColorDark,
                                  size: 60,
                                ),
                                16.height,
                                Text(
                                  controller.errorMessage!,
                                  style: AppTextStyle.mediumHeader.copyWith(
                                    color: AppColors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                20.height,
                                PrimaryElevatedButton(
                                  label: 'Retry',
                                  onPressed: () {
                                    controller.fetchHostelStudents(isInitialLoad: true);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return RefreshIndicator.adaptive(
                        onRefresh: () => controller.refreshData(),
                        color: AppColors.parentBgColor,
                        backgroundColor: AppColors.cardBackgroundColor,
                        child: controller.filteredStudents.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: [
                                  SizedBox(
                                    height: MediaQuery.of(context).size.height * 0.3,
                                    child: const Center(
                                      child: DataNotFoundButtonWidget(
                                        title: "No Hostel Student Found",
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                itemCount: controller.filteredStudents.length,
                                itemBuilder: (context, index) {
                                  final student = controller.filteredStudents[index];
                                  return HostelAttendanceCard(
                                    key: ValueKey('student_${student.hostelAddmissionId}'),
                                    student: student,
                                    index: index,
                                  );
                                },
                              ),
                      );
                    },
                  ),
                ),
                _buildCompactBottomActions(controller, context),
                const Padding(
                  padding: EdgeInsets.only(left: 20, bottom: 20),
                  child: FooterWidget(getStart: false),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                   UserHeaderWidget(
                    scaffoldKey: scaffoldKey,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandableFiltersSection(
      HostelAttendanceController controller, BuildContext context) {
    return GetBuilder<HostelAttendanceController>(
      id: 'filter_expansion',
      builder: (_) {
        final isExpanded = controller.isFilterExpanded;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.divideColor.withOpacity(0.2),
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
            children: [
              InkWell(
                onTap: () => controller.toggleFilterExpansion(),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.parentBgColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.hotel,
                          color: AppColors.parentBgColor,
                          size: 20,
                        ),
                      ),
                      12.width,
                      Expanded(
                        child: Text(
                          'Hostel Attendance',
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      // if (!isExpanded) ...[
                      //   _buildCompactStatChip(
                      //     icon: Icons.people,
                      //     label: '${controller.filteredStudents.length}',
                      //     color: AppColors.parentBgColor,
                      //   ),
                      //   8.width,
                      //   _buildCompactStatChip(
                      //     icon: Icons.check_circle,
                      //     label: '${controller.attendanceMap.length}',
                      //     color: AppColors.greenColor,
                      //   ),
                      //   8.width,
                      // ],
                      Icon(
                        isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: AppColors.parentBgColor,
                        size: 24,
                      ),
                    ],
                  ),
                ),
              ),

              if (isExpanded) ...[
                Divider(
                  height: 1,
                  color: AppColors.divideColor.withOpacity(0.2),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GetBuilder<HostelAttendanceController>(
                        id: 'date_filter',
                        builder: (_) {
                          return InkWell(
                            onTap: () async {
                              final DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: controller.selectedDate,
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                                builder: (BuildContext context, Widget? child) {
                                  return Theme(
                                    data: ThemeData.dark().copyWith(
                                      colorScheme: const ColorScheme.dark(
                                        primary: AppColors.parentBgColor,
                                        surface: AppColors.cardBackgroundColor,
                                        onSurface: Colors.white,
                                      ),
                                      dialogBackgroundColor: AppColors.cardBackgroundColor,
                                    ),
                                    child: child!,
                                  );
                                },
                              );

                              if (picked != null && picked != controller.selectedDate) {
                                controller.setAttendanceDate(picked);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.backgroundColor.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.parentBgColor.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: AppColors.parentBgColor.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Icon(
                                      Icons.calendar_today,
                                      color: AppColors.parentBgColor,
                                      size: 14,
                                    ),
                                  ),
                                  10.width,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Attendance Date',
                                          style: AppTextStyle.smallHeader.copyWith(
                                            color: AppColors.hintTextColor,
                                            fontSize: 10,
                                          ),
                                        ),
                                        2.height,
                                        Text(
                                          DateFormat('dd MMM yyyy').format(controller.selectedDate),
                                          style: AppTextStyle.mediumHeader.copyWith(
                                            color: AppColors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_drop_down,
                                    color: AppColors.parentBgColor,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      12.height,

                      GetBuilder<HostelAttendanceController>(
                        id: 'search_loading',
                        builder: (_) {
                          return TextField(
                            controller: controller.searchController,
                            style: AppTextStyle.mediumHeader.copyWith(
                              color: AppColors.white,
                              fontSize: 13,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search by name, building, floor, or room',
                              hintStyle: AppTextStyle.hintStyle.copyWith(
                                color: AppColors.hintTextColor,
                                fontSize: 12,
                              ),
                              prefixIcon: controller.isSearching
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: Padding(
                                        padding: EdgeInsets.all(12.0),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            AppColors.parentBgColor,
                                          ),
                                        ),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.search,
                                      color: AppColors.hintTextColor,
                                      size: 18,
                                    ),
                              suffixIcon: controller.searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.clear,
                                        color: AppColors.hintTextColor,
                                        size: 18,
                                      ),
                                      onPressed: controller.clearSearch,
                                    )
                                  : null,
                              filled: true,
                              fillColor: AppColors.backgroundColor.withOpacity(0.5),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: AppColors.divideColor.withOpacity(0.2),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: AppColors.divideColor.withOpacity(0.2),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.parentBgColor,
                                  width: 1.5,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              isDense: true,
                            ),
                          );
                        },
                      ),

                      // 10.height,

                      // Row(
                      //   children: [
                      //     _buildStatChip(
                      //       icon: Icons.people,
                      //       label: '${controller.filteredStudents.length} students',
                      //       color: AppColors.parentBgColor,
                      //     ),
                      //     10.width,
                      //     _buildStatChip(
                      //       icon: Icons.check_circle,
                      //       label: '${controller.attendanceMap.length} marked',
                      //       color: AppColors.greenColor,
                      //     ),
                      //   ],
                      // ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildCompactStatChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: color,
            size: 12,
          ),
          4.width,
          Text(
            label,
            style: AppTextStyle.smallHeader.copyWith(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: color,
            size: 13,
          ),
          5.width,
          Text(
            label,
            style: AppTextStyle.smallHeader.copyWith(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactBottomActions(
      HostelAttendanceController controller, BuildContext context) {
    return GetBuilder<HostelAttendanceController>(
      id: 'submit_button',
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              border: Border(
                top: BorderSide(
                  color: AppColors.divideColor.withOpacity(0.2),
                  width: 1,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 40,
                      child: OutlinedButton(
                        onPressed: controller.isSubmitting
                            ? null
                            : () {
                                final hasChanges = controller.hasChanges();

                                if (hasChanges) {
                                  showDialog(
                                    context: context,
                                    builder: (dialogContext) => AlertDialog(
                                      backgroundColor:
                                          AppColors.cardBackgroundColor,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      title: Text(
                                        'Discard Changes?',
                                        style: AppTextStyle.mediumHeader.copyWith(
                                          color: AppColors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      content: Text(
                                        'You have unsaved changes. Are you sure you want to discard them?',
                                        style: AppTextStyle.mediumNormalText.copyWith(
                                          color: AppColors.hintTextColor,
                                          fontSize: 13,
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            LocalStorageKeyStrings
                                                .appNavKey.currentContext!
                                                .pop();
                                          },
                                          child: Text(
                                            'Cancel',
                                            style: AppTextStyle.mediumHeader.copyWith(
                                              color: AppColors.hintTextColor,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                             LocalStorageKeyStrings
                                                .appNavKey.currentContext!
                                                .pop();
                                            controller.cancelChanges();
                                          },
                                          style: TextButton.styleFrom(
                                            backgroundColor: AppColors.redColorDark.withOpacity(0.2),
                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: Text(
                                            'Discard',
                                            style: AppTextStyle.mediumHeader.copyWith(
                                              color: AppColors.redColorDark,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                } else {
                                    LocalStorageKeyStrings
                                                .appNavKey.currentContext!
                                                .pop();
                                }
                              },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: AppColors.divideColor.withOpacity(0.5),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          backgroundColor: Colors.transparent,
                        ),
                        child: Text(
                          'Cancel',
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: AppColors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  10.width,
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 40,
                      child: ElevatedButton(
                        onPressed: controller.isSubmitting
                            ? null
                            : () {
                                controller.submitAttendance();
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.parentBgColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 2,
                        ),
                        child: controller.isSubmitting
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  ),
                                  8.width,
                                  Text(
                                    'Saving...',
                                    style: AppTextStyle.mediumHeader.copyWith(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.check_circle_outline,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  6.width,
                                  Text(
                                    'Save Attendance',
                                    style: AppTextStyle.mediumHeader.copyWith(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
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
          ),
        );
      },
    );
  }
}