import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/visitor/widget/multi_options_select_dropdown.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/trip_controller.dart';
import '../widget/passenger_card.dart';
import '../widget/staticstics_count.dart';

class CurrentTripScreen extends StatelessWidget with BackNavigationHandler {
  const CurrentTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TripController tripController = Get.find<TripController>();
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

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
                    child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "TRIPS",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          InkWell(
                            onTap: (){
                              tripController.endTrip();
                            },
                            child: Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                  color: AppColors.bottomBarBackColor),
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
                      ),
                      Divider(),
                      Expanded(
                        child: RefreshIndicator.adaptive(
                          color: AppColors.parentBgColor,
                          onRefresh: () async {
                            await tripController.getAllActiveParticipents();
                                await tripController.getStaticsticsCountTrip();
                          },
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              GetBuilder<TripController>(
                                id: tripController.getStaticticsWidgetKey,
                                builder: (TripController controller) {
                                  // Add loading indicator for statistics
                                  if (controller.isLoading) {
                                    return Container(
                                      height: 80,
                                      child: const Center(
                                        child: CircularProgressIndicator(
                                          color: AppColors.parentBgColor,
                                        ),
                                      ),
                                    );
                                  }

                                  // Get statistics data
                                  final statsData =
                                      controller.getTripStaticsticsModel?.data;

                                  return Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: StaticsticsCountWidget(
                                          title: "Passenger",
                                          count:
                                              statsData?.participantCount ?? 0,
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
                              ),

                              20.height,
                              GetBuilder<TripController>(
                                id: tripController.getNextStopWidgetKey,
                                builder: (controller) {
                                  if (controller.getNextStopModel == null) {
                                    return Container(
                                      padding: const EdgeInsets.all(8),
                                      child: const Text(
                                        "No route data available",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                        ),
                                      ),
                                    );
                                  }

                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    child: Column(
                                      children: [
                                        // Current Stop Info
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    controller
                                                        .currentStopDisplayText,
                                                    style: AppTextStyle
                                                        .mediumNormalText
                                                        .copyWith(
                                                      color: AppColors.white,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    "Stop ${controller.currentStopNumber} of ${controller.totalStops}",
                                                    style: AppTextStyle
                                                        .mediumNormalText
                                                        .copyWith(
                                                      color: AppColors.white,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    controller.hasNextStop
                                                        ? AppColors
                                                            .bottomBarBackColor
                                                        : Colors.grey,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 20,
                                                        vertical: 8),
                                              ),
                                              onPressed: controller.hasNextStop
                                                  ? () => controller
                                                      .moveToNextStop()
                                                  : null,
                                              child: Text(
                                                controller.isLastStop
                                                    ? "Completed"
                                                    : "Next",
                                                style: AppTextStyle
                                                    .mediumNormalText
                                                    .copyWith(
                                                  color: AppColors.white,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),

                                        // Next Stop Preview (if available)
                                        if (controller.hasNextStop) ...[
                                          const SizedBox(height: 12),
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color:
                                                  Colors.white.withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.arrow_forward,
                                                  color: Colors.white70,
                                                  size: 16,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  controller
                                                      .nextStopDisplayText,
                                                  style: AppTextStyle
                                                      .mediumNormalText
                                                      .copyWith(
                                                    color: AppColors.white,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],

                                        // Journey Complete Message
                                        if (controller.isLastStop) ...[
                                          const SizedBox(height: 12),
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: AppColors.parentBgColor
                                                  .withOpacity(0.2),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.check_circle,
                                                  color:
                                                      AppColors.parentBgColor,
                                                  size: 16,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  "Final destination",
                                                  style: AppTextStyle
                                                      .mediumNormalText
                                                      .copyWith(
                                                    color: AppColors.greenColor,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                                const Spacer(),
                                                TextButton(
                                                  onPressed: () => controller
                                                      .resetToFirstStop(),
                                                  child: Text(
                                                    "Reset",
                                                    style: AppTextStyle
                                                        .mediumNormalText
                                                        .copyWith(
                                                      color:
                                                          AppColors.greenColor,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  );
                                },
                              ),
                              Divider(),

                              20.height,

                              /// Dynamic Passenger List using GetBuilder
                              // Inside ListView children (in RefreshIndicator)
                              GetBuilder<TripController>(
                                id: tripController
                                    .activeTripParticipentsWidgetKey,
                                builder: (controller) {
                                  final participants = controller
                                          .tripParticipantsResponseModel
                                          ?.data ??
                                      [];

                                  if (participants.isEmpty) {
                                    return const Center(
                                      child: Padding(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 20),
                                        child: Text(
                                          "No active participants found.",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    );
                                  }

                                  return ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: participants.length,
                                    itemBuilder: (context, index) {
                                      final participant = participants[index];
                                      final user = participant.user;

                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 12),
                                        child: PassengerTileWidget(
                                          name:
                                              "${user?.firstName ?? ''} ${user?.lastName ?? ''}",
                                          location:
                                              "${participant.route?.boardingPoint ?? '-'} ➝ ${participant.route?.droppingPoint ?? '-'}",
                                          imageUrl:
                                              '', 
                                          isOnboarded:
                                              false, 
                                          onboardedTime:
                                              '', // Set time if available
                                          onTap: () {
                                          },

                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 20, bottom: 20),
                        child: FooterWidget(getStart: false),
                      ),
                    ],
                  ),
                )),
              ],
            ),

            /// Header
            Padding(
              padding: const EdgeInsets.all(10),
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
}
