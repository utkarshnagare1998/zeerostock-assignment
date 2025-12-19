// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/trip_controller.dart';
import '../controller/current_trip_controller.dart';
import '../widget/passenger_card.dart';
import '../widget/staticstics_count.dart';
import 'show_custom_dailog_box_widget.dart';

class CurrentTripScreen extends StatefulWidget with BackNavigationHandler {
  const CurrentTripScreen({super.key});

  @override
  State<CurrentTripScreen> createState() => _CurrentTripScreenState();
}

class _CurrentTripScreenState extends State<CurrentTripScreen>
    with BackNavigationHandler {
  late final TripController tripController;
  late final CurrentTripController currentTripController;
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    tripController = Get.find<TripController>();
    currentTripController = Get.find<CurrentTripController>();
  }

  @override
  void dispose() {
    // Clean up controller when leaving the screen
    if (Get.isRegistered<CurrentTripController>()) {
      currentTripController.clearCurrentTripData();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (didPop) return;
        bool shouldExit = await widget.handleBackPress(context);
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
                  child: GestureDetector(
                    onTap: () => currentTripController.collapseCard(),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: _buildHeader(),
                        ),
                        const Divider(
                          color: AppColors.lightGrey,
                        ).paddingSymmetric(horizontal: 20),
                        Expanded(
                          child: _buildRefreshableContent()
                              .paddingSymmetric(horizontal: 10),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(left: 20, bottom: 20),
                          child: FooterWidget(
                            getStart: false,
                            isLast: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UserHeaderWidget(scaffoldKey: scaffoldKey),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return GetBuilder<CurrentTripController>(
      id: CurrentTripController.tripsSectionToggleKey,
      builder: (controller) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => controller.toggleTripsSection(),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "TRIPS",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedRotation(
                        turns: controller.isTripsSectionExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 300),
                        child: Icon(
                          Icons.keyboard_arrow_down,
                          color: controller.isTripsSectionExpanded
                              ? AppColors.parentBgColor
                              : AppColors.white,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            InkWell(
              onTap: () => {
                CustomDialogTypes.showTripEndDialog(
                  onConfirm: () {
                    LoggerService.log("Trip ended!");
                    tripController.endTrip();
                  },
                  onCancel: () {
                    LoggerService.log("Trip end cancelled");
                  },
                  tripDetails: "",
                ),
              },
              borderRadius: BorderRadius.circular(4),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.bottomBarBackColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  "End Trip",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCurrentTripCard() {
    return GetBuilder<CurrentTripController>(
      id: CurrentTripController.getCurrentTripWidgetKey,
      builder: (controller) {
        if (controller.isMainLoading) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.parentBgColor,
              ),
            ),
          );
        }

        final currentTrip = controller.currentTripResponseModel?.data;
        if (currentTrip == null) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text(
                "No trip data available",
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        return GetBuilder<CurrentTripController>(
          id: CurrentTripController.tripCardExpansionKey,
          builder: (controller) {
            return GestureDetector(
              onTap: () => controller.toggleCardExpansion(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.parentBgColor.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTripHeader(currentTrip, controller),
                    12.height,
                    if (currentTrip.route != null) _buildRouteInfo(currentTrip),
                    _buildExpandableContent(currentTrip, controller),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTripHeader(
      dynamic currentTrip, CurrentTripController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: (currentTrip.type?.toLowerCase() == "pick-up")
                ? AppColors.parentBgColor
                : AppColors.bottomBarBackColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            currentTrip.type ?? "Unknown",
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getStatusColor(currentTrip.status),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                currentTrip.status?.toUpperCase() ?? "UNKNOWN",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            8.width,
            AnimatedRotation(
              turns: controller.isCardExpanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 300),
              child: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.white,
                size: 20,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRouteInfo(dynamic currentTrip) {
    return Column(
      children: [
        Row(
          children: [
            const Icon(Icons.route, color: AppColors.white, size: 16),
            8.width,
            Expanded(
              child: Text(
                "Route ${currentTrip.route!.routeNumber ?? 'N/A'}",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        8.height,
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  currentTrip.route!.boardingPoint ?? "N/A",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  Icons.arrow_forward,
                  color: AppColors.parentBgColor,
                  size: 16,
                ),
              ),
              Expanded(
                child: Text(
                  currentTrip.route!.droppingPoint ?? "N/A",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExpandableContent(
      dynamic currentTrip, CurrentTripController controller) {
    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 300),
      crossFadeState: controller.isCardExpanded
          ? CrossFadeState.showSecond
          : CrossFadeState.showFirst,
      firstChild: const SizedBox.shrink(),
      secondChild: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          16.height,
          _buildTripDetails(currentTrip),
        ],
      ),
    );
  }

  Widget _buildTripDetails(dynamic currentTrip) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Trip Details",
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          8.height,
          _buildDetailRow([
            _buildDetailItem("Trip ID", currentTrip.tripsId ?? "N/A"),
            _buildDetailItem(
                "Vehicle", currentTrip.vehicle?.vehicleNumber ?? "N/A"),
          ]),
          8.height,
          _buildDetailRow([
            _buildDetailItem(
                "Driver",
                currentTrip.driver != null
                    ? "${currentTrip.driver!.firstName ?? ''} ${currentTrip.driver!.lastName ?? ''}"
                        .trim()
                    : "N/A"),
            _buildDetailItem("Start Time", currentTrip.startTime ?? "N/A"),
          ]),
        ],
      ),
    );
  }

  Widget _buildDetailRow(List<Widget> children) {
    return Row(
      children: children.map((child) => Expanded(child: child)).toList(),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.white.withOpacity(0.7),
            fontSize: 9,
          ),
        ),
        2.height,
        Text(
          value,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.white,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildRefreshableContent() {
    return RefreshIndicator.adaptive(
      color: AppColors.parentBgColor,
      backgroundColor: AppColors.cardBackgroundColor,
      onRefresh: () => currentTripController.refreshAllData(),
      child: ListView(
        padding: EdgeInsets.zero,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          GetBuilder<CurrentTripController>(
            id: CurrentTripController.tripsSectionToggleKey,
            builder: (controller) {
              return AnimatedCrossFade(
                duration: const Duration(milliseconds: 400),
                crossFadeState: controller.isTripsSectionExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                firstChild: const SizedBox.shrink(),
                secondChild: Column(
                  children: [
                    _buildCurrentTripCard(),
                    _buildStatisticsSection(),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            },
          ),

          _buildNextStopSection(),
          const SizedBox(height: 10),
          const Divider(
            color: AppColors.textGreyColor,
          ),
          const SizedBox(height: 20),
          _buildParticipantsSection(),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection() {
    return GetBuilder<CurrentTripController>(
      id: CurrentTripController.getStatisticsWidgetKey,
      builder: (controller) {
        if (controller.isRefreshing) {
          return const SizedBox(
            height: 80,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.parentBgColor),
            ),
          );
        }

        final statsData = controller.getTripStatisticsModel?.data;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: StaticsticsCountWidget(
                title: "Passenger",
                count: statsData?.participantCount ?? 0,
              ),
            ),
            8.width,
            Expanded(
              child: StaticsticsCountWidget(
                title: "Stops",
                count: statsData?.stopCount ?? 0,
              ),
            ),
            8.width,
            Expanded(
              child: StaticsticsCountWidget(
                title: "Onboarded",
                count: statsData?.onboarded ?? 0,
              ),
            ),
          ],
        );
      },
    );
  }

Widget _buildNextStopSection() {
  return GetBuilder<CurrentTripController>(
    id: CurrentTripController.getNextStopWidgetKey,
    builder: (controller) {
      if (controller.getNextStopModel == null) {
        return Container(
          padding: const EdgeInsets.all(8),
          child: const Text(
            "No route data available",
            style: TextStyle(color: Colors.white, fontSize: 14),
          ),
        );
      }

      return Column(
        children: [
          // Current Stop Info and Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.currentStopDisplayText,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    4.height,
                    Text(
                      "Stop ${controller.currentStopNumber} of ${controller.totalStops}",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Navigation Buttons
              Row(
                children: [
                  // Previous Stop Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: controller.hasPreviousStop
                          ? AppColors.bottomBarBackColor
                          : Colors.grey.withOpacity(0.5),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      minimumSize: const Size(60, 32),
                    ),
                    onPressed: controller.hasPreviousStop
                        ? () => controller.moveToPreviousStop()
                        : null,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.arrow_back, size: 14, color: AppColors.white),
                        const SizedBox(width: 4),
                        Text(
                          "Back",
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.white,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(width: 8),
                  
                  // Next Stop Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: controller.hasNextStop
                          ? AppColors.parentBgColor
                          : Colors.grey,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      minimumSize: const Size(60, 32),
                    ),
                    onPressed: controller.hasNextStop
                        ? () => controller.moveToNextStop()
                        : null,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          controller.isLastStop ? "Done" : "Next",
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.white,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          controller.isLastStop ? Icons.check : Icons.arrow_forward,
                          size: 14,
                          color: AppColors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Previous Stop Info (if available)
          if (controller.hasPreviousStop) ...[
            12.height,
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.bottomBarBackColor.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.arrow_back,
                      color: Colors.white60, size: 16),
                  8.width,
                  Text(
                    controller.previousStopDisplayText,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white.withOpacity(0.8),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Next Stop Info (if available)
          if (controller.hasNextStop) ...[
            12.height,
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.parentBgColor.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.arrow_forward,
                      color: Colors.white70, size: 16),
                  8.width,
                  Text(
                    controller.nextStopDisplayText,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
            if (controller.isLastStop) ...[
              12.height,
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.parentBgColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: AppColors.parentBgColor, size: 16),
                    8.width,
                    Text(
                      "Final destination",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.greenColor,
                        fontSize: 12,
                      ),
                    ),
                    // const Spacer(),
                    // TextButton(
                    //   onPressed: () => controller.resetToFirstStop(),
                    //   child: Text(
                    //     "Reset",
                    //     style: AppTextStyle.mediumNormalText.copyWith(
                    //       color: AppColors.greenColor,
                    //       fontSize: 12,
                    //       fontWeight: FontWeight.bold,
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildParticipantsSection() {
    return GetBuilder<CurrentTripController>(
      id: CurrentTripController.activeTripParticipantsWidgetKey,
      builder: (controller) {
        final participants =
            controller.tripParticipantsResponseModel?.data ?? [];

        if (participants.isEmpty) {
          return const Center(
            child: DataNotFoundButtonWidget(
              title: "No active participants found .",
              buttonActive: false,
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: participants.length,
          itemBuilder: (context, index) {
            final participant = participants[index];
            final user = participant.user;

            final status = participant.status?.toLowerCase() ?? '';
            final isOnboarded = status == 'onboarded';
            final isOffboarded = status == 'offboarded';

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: PassengerTileWidget(
                name: "${user?.firstName ?? ''} ${user?.lastName ?? ''}".trim(),
                location:
               (GetStorage().read(LocalStorageKeyStrings.tripType).toString().toLowerCase() == 'drop')
              ? "${participant.droppingPoint?.boardingPoint ?? '-'} ➝ ${participant.boardingPoint?.boardingPoint ?? '-'}"
              : "${participant.boardingPoint?.boardingPoint ?? '-'} ➝ ${participant.droppingPoint?.boardingPoint ?? '-'}",
                imageUrl: user?.profileImage ?? '',
                isOnboarded: isOnboarded,
                isOffboarded: isOffboarded, 
                onboardedTime: isOnboarded
                    ? DateTimeConversion.formatIsoTime(
                        participant.onboardedAt.toString())
                    : null,
                offboardedTime: isOffboarded
                    ? DateTimeConversion.formatIsoTime(
                        participant.offboardedAt.toString())
                    : null,
                onTap: isOffboarded
                    ? null
                    : () {
                        // Disable onTap for offboarded passengers
                        final passengerName =
                            "${user?.firstName ?? ''} ${user?.lastName ?? ''}"
                                .trim();

                        if (isOnboarded) {
                          final currentStopDroppingPointId =
                              controller.currentStop?.id;
                          controller.offBaardParticipents(
                              currentStopDroppingPointId.toString(),
                              participant.tripMemberId.toString());

                          // Show offboard dialog for already onboarded passengers
                          // CustomDialogTypes.showOffboardPassengerDialog(
                          //   passengerName: passengerName,
                          //   onConfirm: () {
                          //     final currentStopDroppingPointId =
                          //         controller.currentStop?.id;
                          //     controller.offBaardParticipents(
                          //         currentStopDroppingPointId.toString(),
                          //         participant.tripMemberId.toString());
                          //     LoggerService.log("Passenger offboarded: $passengerName");
                          //   },
                          //   onCancel: () {
                          //     LoggerService.log("Offboarding cancelled");
                          //   },
                          // );
                        } else if (!isOffboarded) {
                          final currentStopBordingPointId =
                              controller.currentStop?.id;
                          controller.onbaardParticipents(
                            currentStopBordingPointId.toString(),
                            participant.id.toString(),
                            'onboarded',
                          );

                          // Show onboard dialog for passengers who are not onboarded or offboarded
                          // CustomDialogTypes.showOnboardPassengerDialog(
                          //   passengerName: passengerName,
                          //   onConfirm: () {
                          //     final currentStopBordingPointId =
                          //         controller.currentStop?.id;
                          //     controller.onbaardParticipents(
                          //       currentStopBordingPointId.toString(),
                          //       participant.id.toString(),
                          //       'onboarded',
                          //     );
                          //     LoggerService.log("Passenger onboarded: $passengerName");
                          //   },
                          //   onCancel: () {
                          //     LoggerService.log("Onboarding cancelled");
                          //   },
                          // );
                        }
                        // No action for offboarded passengers
                      },
              ),
            );
          },
        );
      },
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'active':
        return AppColors.parentBgColor;
      case 'completed':
        return AppColors.greenColor;
      case 'cancelled':
        return Colors.red;
      default:
        return AppColors.bottomBarBackColor;
    }
  }
}
