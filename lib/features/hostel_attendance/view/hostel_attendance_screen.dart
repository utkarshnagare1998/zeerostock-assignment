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
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/data_not_found_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/pagination/pagination_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/hostel_attendance_controller.dart';
import '../model/student_attendence_model.dart' as bottomsheet_model;
import '../model/hostel_attendance_data_model.dart';
import '../widget/hostel_attendance_card.dart';
import '../widget/hostel_attendance_shimmer_loader.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown_widget.dart';

class HostelAttendanceScreen extends StatefulWidget {
  const HostelAttendanceScreen({super.key});

  @override
  State<HostelAttendanceScreen> createState() => _HostelAttendanceScreenState();
}

class _HostelAttendanceScreenState extends State<HostelAttendanceScreen>
    with BackNavigationHandler {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  int _attendanceTabIndex = 0;

  @override
  void initState() {
    super.initState();
    final controller = Get.put(HostelAttendanceController());
    controller.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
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
        resizeToAvoidBottomInset:
            false, // Prevents layout squishing and overflow errors
        backgroundColor: AppColors.backgroundColor,
        drawer: const CustomDrawer(),
        body: Stack(
          children: [
            Column(
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.25, // Restored to original UI height
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),

                _buildExpandableFiltersSection(controller, context),
                10.height,
                _buildAttendanceTabs(controller),

                12.height,

                Expanded(
                  child: GetBuilder<HostelAttendanceController>(
                    id: 'students_list',
                    builder: (_) {
                      if (controller.isLoading) {
                        return const HostelAttendanceShimmerLoader();
                      }

                      if (controller.errorMessage != null) {
                        return NoDataFoundScreen(
                          title: 'Failed to load students',
                          message:
                              'Please check your connection and try again.',
                          primaryButtonText: 'Retry',
                          secondaryButtonText: '',
                          primaryColor: AppColors.parentBgColor,
                          backgroundColor: AppColors.backgroundColor,
                          textColor: AppColors.white,
                          noDataIcon: Icons.error_outline_rounded,
                          onPrimaryButtonPressed: () {
                            controller.fetchHostelStudents(isInitialLoad: true);
                          },
                        );
                      }

                      if (controller.filteredStudents.isEmpty) {
                        return RefreshIndicator.adaptive(
                          onRefresh: () => controller.refreshData(),
                          color: AppColors.parentBgColor,
                          backgroundColor: AppColors.cardBackgroundColor,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.5,
                                child: const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(20),
                                    child: SingleChildScrollView(
                                      child: DataNotFoundButtonWidget(
                                        title: "No Hostel Student Found",
                                        buttonActive: false,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return RefreshIndicator.adaptive(
                        onRefresh: () => controller.refreshData(),
                        color: AppColors.parentBgColor,
                        backgroundColor: AppColors.cardBackgroundColor,
                        child: PaginationWidget(
                          totalRecords: controller.totalStudents,
                          itemCount: controller.filteredStudents.length,
                          fetchData: (page, pageSize) =>
                              controller.fetchHostelStudents(
                            page: page,
                            limit: pageSize,
                            isLoadMore: page > 1,
                          ),
                          shimmer: const HostelAttendanceShimmerLoader(),
                          separatorBuilder: (_, __) => 0.height,
                          itemBuilder: (context, index) {
                            final student = controller.filteredStudents[index];
                            return HostelAttendanceCard(
                              key: ValueKey(
                                  'student_${student.hostelAddmissionId}'),
                              student: student,
                              index: index,
                            );
                          }, noResultFound: DataNotFoundButtonWidget(
                            title: "No students found ",
                            buttonActive: false,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                GetBuilder<HostelAttendanceController>(
                  id: 'filter_expansion',
                  builder: (_) {
                    if (controller.hasChanges()) {
                      return _buildCompactBottomActions(controller, context);
                    }
                    return const SizedBox.shrink();
                  },
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 20, bottom: 20),
                  child: FooterWidget(getStart: false, isLast: true),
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

  Widget _buildAttendanceTabs(HostelAttendanceController controller) {
    return GetBuilder<HostelAttendanceController>(
      id: 'student_count',
      builder: (countController) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildStatusChip(
                label: 'P: ${countController.presentCount}',
                dotColor: Colors.green,
                onTap: () async {
                  _attendanceTabIndex = 0;
                  await controller.fetchBottomSheetAttendance(
                      isPresentTab: true);
                  await _showAttendanceTabBottomSheet(isPresentTab: true);
                },
              ),
              8.width,
              _buildStatusChip(
                label: 'A: ${countController.absentCount}',
                dotColor: Colors.redAccent,
                onTap: () async {
                  _attendanceTabIndex = 1;
                  await controller.fetchBottomSheetAttendance(
                      isPresentTab: false);
                  await _showAttendanceTabBottomSheet(isPresentTab: false);
                },
              ),
              8.width,
              GetBuilder<HostelAttendanceController>(
                id: 'filter_badge',
                builder: (ctrl) {
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _buildFilterActionButton(
                        onTap: () => _showFilterBottomSheet(context, ctrl),
                      ),
                      if (ctrl.appliedFilterCount > 0)
                        Positioned(
                          right: -5,
                          top: -5,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.parentBgColor,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '${ctrl.appliedFilterCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusChip({
    required String label,
    required Color dotColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.cardBackgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.divideColor.withOpacity(0.2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            8.width,
            Text(
              label,
              style: AppTextStyle.mediumHeader.copyWith(
                color: AppColors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterActionButton({required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 34,
        width: 34,
        decoration: BoxDecoration(
          color: AppColors.cardBackgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.divideColor.withOpacity(0.2),
          ),
        ),
        child: const Icon(
          Icons.filter_alt_outlined,
          color: AppColors.white,
          size: 18,
        ),
      ),
    );
  }

  String _getInitials(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _showAttendanceTabBottomSheet(
      {required bool isPresentTab}) async {
    final controller = Get.find<HostelAttendanceController>();

    if (isPresentTab) {
      controller.presentBottomSheetSearchController.clear();
      controller.presentBottomSheetSearchQuery = '';
    } else {
      controller.absentBottomSheetSearchController.clear();
      controller.absentBottomSheetSearchQuery = '';
    }
    controller.fetchBottomSheetAttendance(isPresentTab: isPresentTab);

    final Set<int> expandedNameIndexes = <int>{};

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.75,
              child: Padding(
                padding:  EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                  decoration: const BoxDecoration(
                    color: AppColors.cardBackgroundColor,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.hintTextColor.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      14.height,
                      Text(
                        isPresentTab ? 'Present Students' : 'Absent Students',
                        style: AppTextStyle.mediumHeader.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      10.height,
                      TextFormField(
                        controller: isPresentTab
                            ? controller.presentBottomSheetSearchController
                            : controller.absentBottomSheetSearchController,
                        autocorrect: false,
                        enableSuggestions: false,
                        textCapitalization: TextCapitalization.none,
                        onChanged: (value) {
                          controller.fetchBottomSheetAttendance(
                            isPresentTab: isPresentTab,
                            search: value,
                          );
                          setModalState(() {});
                        },
                        style: AppTextStyle.mediumHeader.copyWith(
                          color: AppColors.white,
                          fontSize: 12,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search hosteler',
                          hintStyle: AppTextStyle.hintStyle.copyWith(
                            color: AppColors.hintTextColor,
                            fontSize: 11,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: AppColors.hintTextColor,
                            size: 18,
                          ),
                          suffixIcon: ((isPresentTab
                                      ? controller.presentBottomSheetSearchQuery
                                      : controller.absentBottomSheetSearchQuery)
                                  .isNotEmpty)
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.clear,
                                    color: AppColors.hintTextColor,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    if (isPresentTab) {
                                      controller.presentBottomSheetSearchController.clear();
                                    } else {
                                      controller.absentBottomSheetSearchController.clear();
                                    }
                                    controller.fetchBottomSheetAttendance(
                                      isPresentTab: isPresentTab,
                                      search: '',
                                    );
                                    setModalState(() {});
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: AppColors.backgroundColor.withOpacity(0.45),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: AppColors.hintTextColor,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: AppColors.hintTextColor,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppColors.hintTextColor,
                              width: 1.2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          isDense: true,
                        ),
                      ),
                      12.height,
                      Expanded(
                        child: GetBuilder<HostelAttendanceController>(
                          id: HostelAttendanceController.bottomSheetStudentsKey,
                          builder: (bottomController) {
                            final List<bottomsheet_model.Datum> students =
                                isPresentTab
                                    ? bottomController.presentBottomSheetStudents
                                    : bottomController.absentBottomSheetStudents;

                            if (bottomController.isBottomSheetLoading) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.parentBgColor,
                                ),
                              );
                            }

                            if (students.isEmpty) {
                              return Center(
                                child: DataNotFoundButtonWidget(
                                  title: isPresentTab
                                      ? 'No present students found'
                                      : 'No absent students found',
                                  buttonActive: false,
                                ),
                              );
                            }

                            final totalRecords = isPresentTab
                                ? bottomController.presentBottomSheetTotalRecords
                                : bottomController.absentBottomSheetTotalRecords;
                            final safeTotalRecords =
                                totalRecords < students.length
                                    ? students.length
                                    : totalRecords;

                            return PaginationWidget(
                              totalRecords: safeTotalRecords,
                              itemCount: students.length,
                              fetchData: (page, pageSize) => bottomController
                                  .fetchBottomSheetAttendancePaginated(
                                isPresentTab: isPresentTab,
                                page: page,
                                pageSize: pageSize,
                              ),
                              noResultFound: SingleChildScrollView(
                                child: DataNotFoundButtonWidget(
                                  title: isPresentTab
                                      ? 'No present students found'
                                      : 'No absent students found',
                                  buttonActive: false,
                                ),
                              ),
                              shimmer: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                child: Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.parentBgColor,
                                    ),
                                  ),
                                ),
                              ),
                              separatorBuilder: (_, __) => 8.height,
                              itemBuilder: (_, index) {
                                final student = students[index];
                                final fullName =
                                    '${student.firstName} ${student.lastName}'
                                        .trim();
                                final rawStatus = student.attendanceStatus.trim();
                                final status =
                                    controller.getBottomSheetReadableStatus(
                                  rawStatus: rawStatus,
                                  displayStatus: student.displayStatus,
                                  fallbackStatus: student.attendanceStatus,
                                );
                                final phone = student.phone.trim().isNotEmpty
                                    ? student.phone
                                    : '-';

                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.backgroundColor
                                        .withOpacity(0.45),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color:
                                          AppColors.divideColor.withOpacity(0.25),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppColors.cardBackgroundColor,
                                          border: Border.all(
                                            color: AppColors.divideColor
                                                .withOpacity(0.4),
                                          ),
                                        ),
                                        child: Text(
                                          _getInitials(fullName),
                                          style:
                                              AppTextStyle.mediumHeader.copyWith(
                                            color: AppColors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      10.width,
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                setModalState(() {
                                                  if (expandedNameIndexes
                                                      .contains(index)) {
                                                    expandedNameIndexes
                                                        .remove(index);
                                                  } else {
                                                    expandedNameIndexes
                                                        .add(index);
                                                  }
                                                });
                                              },
                                              child: Text(
                                                fullName,
                                                maxLines: expandedNameIndexes
                                                        .contains(index)
                                                    ? null
                                                    : 1,
                                                overflow: expandedNameIndexes
                                                        .contains(index)
                                                    ? TextOverflow.visible
                                                    : TextOverflow.ellipsis,
                                                style: AppTextStyle.mediumHeader
                                                    .copyWith(
                                                  color: AppColors.white,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            2.height,
                                            RichText(
                                              text: TextSpan(
                                                text: 'Status: ',
                                                style: AppTextStyle
                                                    .mediumNormalText
                                                    .copyWith(
                                                  color: AppColors.hintTextColor,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                                children: [
                                                  TextSpan(
                                                    text: status,
                                                    style: AppTextStyle
                                                        .mediumNormalText
                                                        .copyWith(
                                                      color: controller
                                                          .getBottomSheetStatusColor(
                                                              rawStatus),
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            2.height,
                                            Text(
                                              'Phone: $phone',
                                              style: AppTextStyle.mediumNormalText
                                                  .copyWith(
                                                color: AppColors.hintTextColor,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showFilterBottomSheet(
      BuildContext context, HostelAttendanceController controller) {
    controller.syncFilters();
    controller.fetchCourses();
    controller.fetchClasses();
    controller.fetchDivisions();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding:  EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.85,
            decoration: const BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                _buildFilterHeader(context),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GetBuilder<HostelAttendanceController>(
                            id: 'gender_filter',
                            builder: (ctrl) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomTextField(
                                    onFieldTap: () => ctrl.toggleGenderList(),
                                    cursorColor: AppColors.hintTextColor,
                                    labelText: "Gender",
                                    isMandatory: false,
                                    textColor: AppColors.white,
                                    controller: ctrl.genderSearchController,
                                    hintText: "Select gender",
                                    border: true,
                                    readOnly: true,
                                    suffixIcon: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (ctrl.selectedGender != null)
                                          IconButton(
                                            icon: const Icon(Icons.clear, color: AppColors.white, size: 18),
                                            onPressed: () => ctrl.clearGender(),
                                          )
                                        else
                                          GestureDetector(
                                            onTap: () => ctrl.toggleGenderList(),
                                            child: Icon(
                                              ctrl.isGenderListVisible
                                                  ? Icons.keyboard_arrow_up
                                                  : Icons.keyboard_arrow_down,
                                              color: AppColors.white,
                                            ),
                                          ),
                                        8.width,
                                      ],
                                    ),
                                  ),
                                  if (ctrl.isGenderListVisible)
                                    Container(
                                      padding:
                                          const EdgeInsets.symmetric(vertical: 8),
                                      constraints:
                                          const BoxConstraints(maxHeight: 200),
                                      margin: const EdgeInsets.only(top: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.cardBackgroundColor,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                            color: AppColors.divideColor),
                                      ),
                                      child: ListView(
                                        shrinkWrap: true,
                                        padding: EdgeInsets.zero,
                                        children: ['Male', 'Female'].map((g) {
                                          return InkWell(
                                            onTap: () => ctrl.setGender(g),
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 16, vertical: 12),
                                              child: Text(
                                                g,
                                                style: AppTextStyle.hintStyle
                                                    .copyWith(
                                                        color: AppColors.white),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                          20.height,
                          GetBuilder<HostelAttendanceController>(
                            id: HostelAttendanceController.courseFilterKey,
                            builder: (ctrl) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomTextField(
                                    onFieldTap: () => ctrl.toggleCourseList(),
                                    cursorColor: AppColors.hintTextColor,
                                    labelText: "Course",
                                    isMandatory: false,
                                    textColor: AppColors.white,
                                    controller: ctrl.courseSearchController,
                                    hintText: "Search course",
                                    border: true,
                                    onChanged: (val) =>
                                        ctrl.onCourseSearchChanged(val),
                                    suffixIcon: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (ctrl.selectedCourseId != null)
                                          IconButton(
                                            icon: const Icon(Icons.clear, color: AppColors.white, size: 18),
                                            onPressed: () => ctrl.clearCourse(),
                                          )
                                        else
                                          GestureDetector(
                                            onTap: () => ctrl.toggleCourseList(),
                                            child: Icon(
                                              ctrl.isCourseListVisible
                                                  ? Icons.keyboard_arrow_up
                                                  : Icons.keyboard_arrow_down,
                                              color: AppColors.white,
                                            ),
                                          ),
                                        8.width,
                                      ],
                                    ),
                                  ),
                                  if (ctrl.isCourseListVisible)
                                    Container(
                                      padding:
                                          const EdgeInsets.symmetric(vertical: 8),
                                      constraints:
                                          const BoxConstraints(maxHeight: 200),
                                      margin: const EdgeInsets.only(top: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.cardBackgroundColor,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                            color: AppColors.divideColor),
                                      ),
                                      child: ctrl.isCoursesLoading
                                          ? const Center(
                                              child: Padding(
                                                padding: EdgeInsets.all(16.0),
                                                child: CircularProgressIndicator(
                                                  color: AppColors.parentBgColor,
                                                  strokeWidth: 2,
                                                ),
                                              ),
                                            )
                                          : ctrl.coursesList.isEmpty
                                              ? Center(
                                                  child: Padding(
                                                    padding: const EdgeInsets.all(
                                                            16.0),
                                                    child: Text(
                                                      "No courses found",
                                                      style: AppTextStyle
                                                          .hintStyle
                                                          .copyWith(
                                                              color: AppColors
                                                                  .hintTextColor),
                                                    ),
                                                  ),
                                                )
                                              : ListView.builder(
                                                  shrinkWrap: true,
                                                  padding: EdgeInsets.zero,
                                                  itemCount:
                                                      ctrl.coursesList.length,
                                                  itemBuilder: (context, index) {
                                                    final course =
                                                        ctrl.coursesList[index];
                                                    return InkWell(
                                                      onTap: () =>
                                                          ctrl.onCourseSelected(
                                                              course),
                                                      child: Padding(
                                                        padding: const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 16,
                                                                vertical: 12),
                                                        child: Text(
                                                          course.courseName,
                                                          style: AppTextStyle
                                                              .hintStyle
                                                              .copyWith(
                                                                  color: AppColors
                                                                      .white),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                              )],
                              );
                            },
                          ),
                          20.height,
                          GetBuilder<HostelAttendanceController>(
                            id: HostelAttendanceController.classFilterKey,
                            builder: (ctrl) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomTextField(
                                    onFieldTap: () => ctrl.toggleClassList(),
                                    cursorColor: AppColors.hintTextColor,
                                    labelText: "Class",
                                    isMandatory: false,
                                    textColor: AppColors.white,
                                    controller: ctrl.classSearchController,
                                    hintText: "Search class",
                                    border: true,
                                    onChanged: (val) =>
                                        ctrl.onClassSearchChanged(val),
                                    suffixIcon: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (ctrl.selectedClassId != null)
                                          IconButton(
                                            icon: const Icon(Icons.clear, color: AppColors.white, size: 18),
                                            onPressed: () => ctrl.clearClass(),
                                          )
                                        else
                                          GestureDetector(
                                            onTap: () => ctrl.toggleClassList(),
                                            child: Icon(
                                              ctrl.isClassListVisible
                                                  ? Icons.keyboard_arrow_up
                                                  : Icons.keyboard_arrow_down,
                                              color: AppColors.white,
                                            ),
                                          ),
                                        8.width,
                                      ],
                                    ),
                                  ),
                                  if (ctrl.isClassListVisible)
                                    Container(
                                              padding:
                                                  const EdgeInsets.symmetric(vertical: 8),
                                      constraints:
                                          const BoxConstraints(maxHeight: 200),
                                      margin: const EdgeInsets.only(top: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.cardBackgroundColor,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                            color: AppColors.divideColor),
                                      ),
                                      child: ctrl.isClassesLoading
                                          ? const Center(
                                              child: Padding(
                                                padding: EdgeInsets.all(16.0),
                                                        child: CircularProgressIndicator(
                                                          color: AppColors.parentBgColor,
                                                  strokeWidth: 2,
                                                ),
                                              ),
                                            )
                                          : ctrl.classesList.isEmpty
                                              ? Center(
                                                  child: Padding(
                                                            padding: const EdgeInsets.all(
                                                            16.0),
                                                    child: Text(
                                                      "No classes found",
                                                      style: AppTextStyle
                                                          .hintStyle
                                                          .copyWith(
                                                              color: AppColors
                                                                  .hintTextColor),
                                                    ),
                                                  ),
                                                )
                                              : ListView.builder(
                                                  shrinkWrap: true,
                                                  padding: EdgeInsets.zero,
                                                  itemCount:
                                                      ctrl.classesList.length,
                                                          itemBuilder: (context, index) {
                                                    final classroom =
                                                        ctrl.classesList[index];
                                                    return InkWell(
                                                      onTap: () =>
                                                          ctrl.onClassSelected(
                                                              classroom),
                                                      child: Padding(
                                                                padding: const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 16,
                                                                vertical: 12),
                                                        child: Text(
                                                          classroom.className,
                                                          style: AppTextStyle
                                                              .hintStyle
                                                              .copyWith(
                                                                  color: AppColors
                                                                      .white),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                    ),
                                ],
                              );
                            },
                          ),
                          20.height,
                          GetBuilder<HostelAttendanceController>(
                            id: HostelAttendanceController.divisionFilterKey,
                            builder: (ctrl) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomTextField(
                                    onFieldTap: () => ctrl.toggleDivisionList(),
                                    cursorColor: AppColors.hintTextColor,
                                    labelText: "Division",
                                    isMandatory: false,
                                    textColor: AppColors.white,
                                    controller: ctrl.divisionSearchController,
                                    hintText: "Search division",
                                    border: true,
                                    onChanged: (val) =>
                                        ctrl.onDivisionSearchChanged(val),
                                    suffixIcon: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (ctrl.selectedDivisionId != null)
                                          IconButton(
                                            icon: const Icon(Icons.clear, color: AppColors.white, size: 18),
                                            onPressed: () => ctrl.clearDivision(),
                                          )
                                        else
                                          GestureDetector(
                                            onTap: () => ctrl.toggleDivisionList(),
                                            child: Icon(
                                              ctrl.isDivisionListVisible
                                                  ? Icons.keyboard_arrow_up
                                                  : Icons.keyboard_arrow_down,
                                              color: AppColors.white,
                                            ),
                                          ),
                                        8.width,
                                      ],
                                    ),
                                  ),
                                  if (ctrl.isDivisionListVisible)
                                    Container(
                                              padding:
                                                  const EdgeInsets.symmetric(vertical: 8),
                                      constraints:
                                          const BoxConstraints(maxHeight: 200),
                                      margin: const EdgeInsets.only(top: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.cardBackgroundColor,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                            color: AppColors.divideColor),
                                      ),
                                      child: ctrl.isDivisionsLoading
                                          ? const Center(
                                              child: Padding(
                                                padding: EdgeInsets.all(16.0),
                                                        child: CircularProgressIndicator(
                                                          color: AppColors.parentBgColor,
                                                  strokeWidth: 2,
                                                ),
                                              ),
                                            )
                                          : ctrl.divisionsList.isEmpty
                                              ? Center(
                                                  child: Padding(
                                                            padding: const EdgeInsets.all(
                                                            16.0),
                                                    child: Text(
                                                      "No divisions found",
                                                      style: AppTextStyle
                                                          .hintStyle
                                                          .copyWith(
                                                              color: AppColors
                                                                  .hintTextColor),
                                                    ),
                                                  ),
                                                )
                                              : ListView.builder(
                                                  shrinkWrap: true,
                                                  padding: EdgeInsets.zero,
                                                  itemCount:
                                                      ctrl.divisionsList.length,
                                                          itemBuilder: (context, index) {
                                                            final division =
                                                                ctrl.divisionsList[index];
                                                    return InkWell(
                                                              onTap: () =>
                                                                  ctrl.onDivisionSelected(
                                                              division),
                                                      child: Padding(
                                                                padding: const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 16,
                                                                vertical: 12),
                                                        child: Text(
                                                          division.division,
                                                          style: AppTextStyle
                                                              .hintStyle
                                                              .copyWith(
                                                                  color: AppColors
                                                                      .white),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                    ),
                                ],
                              );
                            },
                          ),

                        ],
                      ),
                    ),
                  ),
                ),
                                              _buildFilterActions(context, controller),

              ],
            ),
            
          ),
          
        );
      },
    );

  }
}

Widget _buildFilterHeader(BuildContext context) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: AppColors.divideColor.withOpacity(0.1)),
      ),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Filter Attendance',
          style: AppTextStyle.mediumHeader.copyWith(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          onPressed: () =>
              LocalStorageKeyStrings.appNavKey.currentContext!.pop(),
          icon: const Icon(Icons.cancel, color: AppColors.white, size: 24),
        ),
      ],
    ),
  );
}

Widget _buildFilterActions(
    BuildContext context, HostelAttendanceController controller) {
  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      border: Border(
          top: BorderSide(color: AppColors.divideColor.withOpacity(0.1))),
    ),
    child: Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              controller.applyFilterSettings();
              LocalStorageKeyStrings.appNavKey.currentContext!.pop();
            },
            icon: const Icon(Icons.save, size: 18),
            label: const Text('Apply Filter'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.parentBgColor,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
        15.width,
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              controller.resetFilters();
              Navigator.pop(context);
            },
            icon: const Icon(Icons.filter_list_off, size: 18),
            label: const Text('Clear All'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.white,
                side:const BorderSide(color: AppColors.textGreyColor),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
      ],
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
                      padding: const EdgeInsets.all(5),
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

                    TextField(
                      controller: controller.searchController,
                      focusNode: controller.searchFocusNode,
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
                        prefixIcon: GetBuilder<HostelAttendanceController>(
                          id: 'search_control',
                          builder: (controller) {
                            return SizedBox(
                              width: 40,
                              child: Center(
                                child: controller.isSearching
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation(
                                            AppColors.parentBgColor,
                                          ),
                                        ),
                                      )
                                    : const Icon(
                                        Icons.search,
                                        color: AppColors.hintTextColor,
                                        size: 18,
                                      ),
                              ),
                            );
                          },
                        ),
                        suffixIcon: GetBuilder<HostelAttendanceController>(
                          id: 'search_control',
                          builder: (controller) {
                            return SizedBox(
                              width: 40,
                              child: controller.searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.clear,
                                        color: AppColors.hintTextColor,
                                        size: 18,
                                      ),
                                      onPressed: controller.clearSearch,
                                    )
                                  : const SizedBox.shrink(),
                            );
                          },
                        ),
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
                    ),

                    // 10.height,
                    const SizedBox.shrink(),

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

Widget _buildCompactBottomActions(
    HostelAttendanceController controller, BuildContext context) {
  return GetBuilder<HostelAttendanceController>(
    id: 'submit_button',
    builder: (_) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 5, bottom:10),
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
            bottom: false,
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
                                        style:
                                            AppTextStyle.mediumHeader.copyWith(
                                        color: AppColors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    content: Text(
                                      'You have unsaved changes. Are you sure you want to discard them?',
                                      style: AppTextStyle.mediumNormalText
                                          .copyWith(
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
                                          style: AppTextStyle.mediumHeader
                                              .copyWith(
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
                  flex: 1,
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
                                 
                                Text(
                                  'Save',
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
