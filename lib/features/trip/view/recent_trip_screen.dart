// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/pagination/pagination_widget.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../../leave/widget/table_calender_range_widget.dart';
import '../controller/trip_controller.dart';
import '../model/route_response_model.dart';
import '../widget/start_trip_dailoag_box_widget.dart';
import '../widgets/trip_history_card.dart';

class RecentTripScreen extends StatelessWidget with BackNavigationHandler {
  const RecentTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RecentTripScreenState();
  }
}

class RecentTripScreenState extends StatefulWidget {
  const RecentTripScreenState({super.key});

  @override
  State<RecentTripScreenState> createState() => _RecentTripScreenStateState();
}

class _RecentTripScreenStateState extends State<RecentTripScreenState>
    with BackNavigationHandler {
  final TripController tripController = Get.find<TripController>();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final BottomNavBarController bottomNavController =
      Get.find<BottomNavBarController>();

  String? selectedRoute;
  RouteData? selectedRouteData;

  @override
  void initState() {
    super.initState();
    tripController.getAllAvalaibleRoute();
    tripController.getAllRecentTrip();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (didPop) return;
        bool shouldExit = await handleBackPress(context);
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
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: RefreshIndicator.adaptive(
                          color: AppColors.parentBgColor,
                          backgroundColor: AppColors.cardBackgroundColor,
                          onRefresh: () async {
                            await tripController.refreshRecentTrips();
                          },
                          child: Column(
                            children: [
                              SingleChildScrollView(
                                child: Form(
                                  key: _formKey,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildTitleWithTrailing(
                                          title: "MY TRIPS",
                                          trailingWidget: bottomNavController
                                                  .hasPermissionAction(
                                                      'TM', 'read')
                                              ? PrimaryElevatedButton(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 25,
                                                      vertical: 5),
                                                  label: "Start",
                                                  textColor: AppColors.white,
                                                  buttonColor: AppColors.white
                                                      .withOpacity(0.09),
                                                  onPressed:
                                                      _onStartTripPressed,
                                                )
                                              : const PrimaryElevatedButton(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 25,
                                                      vertical: 5),
                                                  label: "Start",
                                                  textColor: AppColors.white,
                                                  buttonColor:
                                                      AppColors.textGreyColor,
                                                  onPressed: null,
                                                ),
                                        ),
                                        const Divider(),
                                        10.height,
                                        GetBuilder<TripController>(
                                          id: tripController
                                              .getAllRouteWidgetKey,
                                          builder: (controller) {
                                            if (controller.isLoading) {
                                              return Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 15),
                                                child: Row(
                                                  children: [
                                                    const SizedBox(
                                                      width: 20,
                                                      height: 20,
                                                      child:
                                                          CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        valueColor:
                                                            AlwaysStoppedAnimation<
                                                                    Color>(
                                                                AppColors
                                                                    .white),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Text(
                                                      "Loading routes...",
                                                      style: AppTextStyle
                                                          .mediumHeader
                                                          .copyWith(
                                                        color: AppColors.white,
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }

                                            if (controller.routeResponseModel
                                                        ?.data ==
                                                    null ||
                                                controller.routeResponseModel!
                                                    .data!.isEmpty) {
                                              return Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 15),
                                                child: Text(
                                                  "No routes available",
                                                  style: AppTextStyle
                                                      .mediumHeader
                                                      .copyWith(
                                                    color: AppColors.white
                                                        .withOpacity(0.7),
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              );
                                            }

                                            List<String> routeItems = controller
                                                .routeResponseModel!.data!
                                                .map((routeData) =>
                                                    _formatRouteDisplay(
                                                        routeData))
                                                .toList();

                                            if (routeItems.length == 1 &&
                                                selectedRoute == null) {
                                              selectedRoute = routeItems.first;
                                              selectedRouteData = controller
                                                  .routeResponseModel
                                                  ?.data
                                                  ?.first;
                                              _printSelectedRouteDetails();
                                            }

                                            if (routeItems.length == 1) {
                                              return Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    "Selected Route",
                                                    style: AppTextStyle
                                                        .mediumHeader
                                                        .copyWith(
                                                      color: AppColors.white,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 10,
                                                        horizontal: 12),
                                                    decoration: BoxDecoration(
                                                      border: Border.all(
                                                          color:
                                                              Colors.white54),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                    ),
                                                    child: Text(
                                                      selectedRoute ?? '',
                                                      style: AppTextStyle
                                                          .mediumHeader
                                                          .copyWith(
                                                        color: AppColors.white,
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            }
                                            return TitleDropdownWidget(
                                              title: "Select Route",
                                              isTitleRequired: true,
                                              items: routeItems,
                                              selectedValue:
                                                  selectedRoute.toString(),
                                              hintText: "Choose a route",
                                              hintTextColor: AppColors.white
                                                  .withOpacity(0.7),
                                              textStyle: AppTextStyle
                                                  .mediumHeader
                                                  .copyWith(
                                                      color: AppColors.white),
                                              onChanged: (String? value) {
                                                setState(() {
                                                  selectedRoute = value;
                                                  if (value != null) {
                                                    int index = routeItems
                                                        .indexOf(value);
                                                    if (index != -1) {
                                                      selectedRouteData =
                                                          controller
                                                              .routeResponseModel!
                                                              .data![index];
                                                      _printSelectedRouteDetails();
                                                    }
                                                  } else {
                                                    selectedRouteData = null;
                                                  }
                                                });
                                              },
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return "Please select a route to start the trip";
                                                }
                                                return null;
                                              },
                                              autovalidateMode: AutovalidateMode
                                                  .onUserInteraction,
                                            );
                                          },
                                        ),
                                        10.height,
                                        if (selectedRouteData != null)
                                          _buildSelectedRouteInfo(),
                                        10.height,
                                        _buildTitleWithTrailing(
                                          title: "RECENT TRIPS",
                                          trailingWidget: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              GetBuilder<TripController>(
                                                id: tripController
                                                    .recentTripWidgetKey,
                                                builder: (controller) {
                                                  if (controller
                                                              .selectedStartDate !=
                                                          null &&
                                                      controller
                                                              .selectedEndDate !=
                                                          null) {
                                                    return Container(
                                                      margin:
                                                          const EdgeInsets.only(
                                                              right: 8),
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 8,
                                                          vertical: 4),
                                                      decoration: BoxDecoration(
                                                        color: AppColors.white
                                                            .withOpacity(0.1),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4),
                                                        border: Border.all(
                                                            color: AppColors
                                                                .white
                                                                .withOpacity(
                                                                    0.3)),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Text(
                                                            controller
                                                                .dateRangeText,
                                                            style: AppTextStyle
                                                                .mediumHeader
                                                                .copyWith(
                                                              color: AppColors
                                                                  .white,
                                                              fontSize: 10,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                              width: 4),
                                                          GestureDetector(
                                                            onTap: () => controller
                                                                .clearDateFilter(),
                                                            child: Icon(
                                                              Icons.close,
                                                              size: 14,
                                                              color: AppColors
                                                                  .white
                                                                  .withOpacity(
                                                                      0.8),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  }
                                                  return const SizedBox
                                                      .shrink();
                                                },
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  ShowCalenderRageSheet
                                                      .showCalenderRangeBottomSheet(
                                                    startDate: tripController
                                                        .selectedStartDate,
                                                    endDate: tripController
                                                        .selectedEndDate,
                                                    onDateRangeSelected:
                                                        (start, end) {
                                                      tripController
                                                          .setDateRange(
                                                              start, end);
                                                    },
                                                  );
                                                },
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(5),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.white
                                                        .withOpacity(0.05),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            5),
                                                  ),
                                                  child: SvgPicture.asset(
                                                      AppImages.calendarIcon),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Divider(),
                                        10.height,
                                        GetBuilder<TripController>(
                                          id: tripController
                                              .recentTripWidgetKey,
                                          builder: (controller) {
                                            if (controller.selectedStartDate !=
                                                    null &&
                                                controller.selectedEndDate !=
                                                    null) {
                                              return Container(
                                                padding:
                                                    const EdgeInsets.all(12),
                                                margin: const EdgeInsets.only(
                                                    bottom: 10),
                                                decoration: BoxDecoration(
                                                  color: AppColors.white
                                                      .withOpacity(0.05),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                      color: AppColors.white
                                                          .withOpacity(0.2)),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Icon(Icons.filter_list,
                                                        color: AppColors.white
                                                            .withOpacity(0.8),
                                                        size: 16),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      "Filtered by: ${controller.dateRangeText}",
                                                      style: AppTextStyle
                                                          .mediumHeader
                                                          .copyWith(
                                                        color: AppColors.white
                                                            .withOpacity(0.9),
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                    const Spacer(),
                                                    GestureDetector(
                                                      onTap: () => controller
                                                          .clearDateFilter(),
                                                      child: Text(
                                                        "Clear Filter",
                                                        style: AppTextStyle
                                                            .mediumHeader
                                                            .copyWith(
                                                          color:
                                                              AppColors.white,
                                                          fontSize: 12,
                                                          decoration:
                                                              TextDecoration
                                                                  .underline,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }
                                            return const SizedBox.shrink();
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  child: GetBuilder<TripController>(
                                    id: tripController.recentTripWidgetKey,
                                    builder: (controller) {
                                      if (controller.isLoading) {
                                        return const Center(
                                          child: CircularProgressIndicator(
                                              color: AppColors.parentBgColor),
                                        );
                                      }

                                      final recentTrips =
                                          controller.allRecentTrips;
                                      final totalRecords =
                                          controller.totalRecords;

                                      return PaginationWidget(
                                        totalRecords: totalRecords,
                                        itemCount: recentTrips.length,
                                        pageSize: controller.pageSize,
                                        fetchData: controller
                                            .fetchRecentTripsPaginated,
                                        shimmer: const Center(
                                          child: CircularProgressIndicator(
                                              color: AppColors.parentBgColor),
                                        ),
                                        noResultFound:
                                            const SingleChildScrollView(
                                          child: DataNotFoundButtonWidget(
                                            title: "No Trips found",
                                            buttonActive: false,
                                          ),
                                        ),
                                        shrinkWrap: true,
                                        itemBuilder: (context, index) {
                                          final trip = recentTrips[index];
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 12.0),
                                            child: TripHistoryCard(
                                              route:
                                                  "${trip.route?.routeNumber ?? 'N/A'} - "
                                                  "${trip.route?.boardingPoint ?? 'N/A'} - "
                                                  "${trip.route?.droppingPoint ?? 'N/A'}",
                                              dateOfTrip:
                                                  trip.updatedAt.toString() ?? 'N/A',
                                              endTime: trip.endTime ?? "N/A",
                                              startTime:
                                                  trip.startTime ?? "N/A",
                                              startDate: trip.startDate,
                                              tripStatus: trip.status,
                                              endDate: trip.endDate,
                                              onBoardedCount:
                                                  "${trip.participantsCount ?? 0}",
                                              type: trip.type,
                                              tripId: trip.tripsId,
                                              routeId: trip.routeId,
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 20, bottom: 20),
                        child: FooterWidget(getStart: false, isLast: true),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [UserHeaderWidget(scaffoldKey: scaffoldKey)],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatRouteDisplay(RouteData routeData) {
    String display = "Route ${routeData.route?.routeNumber ?? 'N/A'}";
    if (routeData.route?.boardingPoint != null &&
        routeData.route?.droppingPoint != null) {
      display +=
          " - ${routeData.route!.boardingPoint!} to ${routeData.route!.droppingPoint!}";
    }
    if (routeData.vehicle?.vehicleNumber != null) {
      display += " (${routeData.vehicle!.vehicleNumber!})";
    }
    return display;
  }

  void _printSelectedRouteDetails() {
    if (selectedRouteData != null) {
      LoggerService.log("=== SELECTED ROUTE DETAILS ===");
      LoggerService.log("Route ID: ${selectedRouteData!.route?.id}");
      LoggerService.log("Vehicle ID: ${selectedRouteData!.vehicleId}");
      LoggerService.log("Driver ID: ${selectedRouteData!.driverId}");
      LoggerService.log("Caretaker ID: ${selectedRouteData!.caretakerId}");
      LoggerService.log(
          "Route Number: ${selectedRouteData!.route?.routeNumber}");
      LoggerService.log(
          "Boarding Point: ${selectedRouteData!.route?.boardingPoint}");
      LoggerService.log(
          "Dropping Point: ${selectedRouteData!.route?.droppingPoint}");
      LoggerService.log(
          "Vehicle Number: ${selectedRouteData!.vehicle?.vehicleNumber}");
      LoggerService.log(
          "Driver Name: ${selectedRouteData!.driver?.firstName} ${selectedRouteData!.driver?.lastName}");
      LoggerService.log(
          "Caretaker Name: ${selectedRouteData!.caretaker?.firstName} ${selectedRouteData!.caretaker?.lastName}");
      LoggerService.log("===============================");
    }
  }

  void _onStartTripPressed() {
    if (!_formKey.currentState!.validate()) {
      Get.snackbar(
        "Validation Error",
        "Please select a route to start the trip",
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (selectedRouteData == null ||
        selectedRouteData!.vehicleId == null ||
        selectedRouteData!.driverId == null ||
        selectedRouteData!.route?.id == null) {
      Get.snackbar(
        "Incomplete Route Data",
        "Selected route is missing required information",
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    _showStartTripConfirmation();
  }

  void _showStartTripConfirmation() {
    context.showStartTripDialog(
      routeNumber: selectedRouteData!.route?.routeNumber.toString() ?? 'N/A',
      boardingPoint: selectedRouteData!.route?.boardingPoint ?? 'N/A',
      droppingPoint: selectedRouteData!.route?.droppingPoint ?? 'N/A',
      vehicleNumber: selectedRouteData!.vehicle?.vehicleNumber ?? 'N/A',
      driverName:
          "${selectedRouteData!.driver?.firstName ?? ''} ${selectedRouteData!.driver?.lastName ?? ''}"
              .trim(),
      onConfirm: (selectedPath) {
        GetStorage().write(LocalStorageKeyStrings.tripType, selectedPath);
        _callStartTripAPI(selectedPath);
      },
    );
  }

  void _callStartTripAPI(String selectedPath) {
    DateTime now = DateTime.now();
    String formattedDate = DateFormat('yyyy-MM-dd').format(now);
    String formattedTime = DateFormat('HH:mm:ss').format(now);
     final normalizedType = selectedPath.toLowerCase().replaceAll('-', '').trim();

    Map<String, dynamic> data = {
      "start_date": formattedDate,
      "start_time": formattedTime,
      "type": normalizedType,
      "route_id": selectedRouteData!.route!.id!,
      "driver_id": selectedRouteData!.driverId!,
      "vehicle_id": selectedRouteData!.vehicleId!,
    };
    
    if (selectedRouteData!.caretakerId != null) {
      data["caretaker_id"] = selectedRouteData!.caretakerId;
    }

    tripController.startTrip(data: data);
  }

  Widget _buildSelectedRouteInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Selected Route Details",
              style: AppTextStyle.mediumHeader.copyWith(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          _buildInfoRow(
              "Route", "Route ${selectedRouteData!.route?.routeNumber}"),
          _buildInfoRow(
              "From", selectedRouteData!.route?.boardingPoint ?? "N/A"),
          _buildInfoRow("To", selectedRouteData!.route?.droppingPoint ?? "N/A"),
          _buildInfoRow(
              "Vehicle", selectedRouteData!.vehicle?.vehicleNumber ?? "N/A"),
          _buildInfoRow(
              "Driver",
              "${selectedRouteData!.driver?.firstName ?? ''} ${selectedRouteData!.driver?.lastName ?? ''}"
                  .trim()),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text("$label: ",
              style: AppTextStyle.mediumHeader.copyWith(
                  color: AppColors.white.withOpacity(0.7), fontSize: 12)),
          Text(value,
              style: AppTextStyle.mediumHeader
                  .copyWith(color: AppColors.white, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildTitleWithTrailing({
    required String title,
    required Widget trailingWidget,
  }) {
    return Row(
      children: [
        Text(title,
            style: AppTextStyle.mediumHeader
                .copyWith(color: AppColors.white, fontSize: 15, height: 1)),
        const Spacer(),
        trailingWidget,
      ],
    );
  }
}
