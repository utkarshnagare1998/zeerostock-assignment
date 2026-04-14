import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../controller/trip_passenger_controller.dart';
import '../widget/passenger_card.dart';


class TripPassengersBottomSheet extends StatelessWidget {
  final String tripId;
  final String routeId;
  final String? type;
  final DateTime? tripStartDate;
  final String? tripStartTime;
  final String? tripStatus;
  final DateTime? tripEndDate;
  final String? tripEndTime;

  const TripPassengersBottomSheet({
    super.key,
    required this.tripId,
    required this.routeId,
    this.type,
    this.tripStartDate,
    this.tripStartTime,
    this.tripStatus,
    this.tripEndDate,
    this.tripEndTime,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TripPassengersController>(
      init: TripPassengersController(
        tripId: tripId,
        routeId: routeId,
        type: type,
        tripStartDate: tripStartDate,
        tripStartTime: tripStartTime,
        tripStatus: tripStatus,
        tripEndDate: tripEndDate,
        tripEndTime: tripEndTime,
      ),
      builder: (controller) {
        return Container(
         padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom,
        ),
          decoration: const BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                  color: AppColors.textGreyColor.withValues(alpha:0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              16.height,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        controller.isTripEnded
                            ? 'Onboarded Passengers'
                            : 'Passengers List',
                        style: AppTextStyle.mediumHeader.copyWith(
                          color: AppColors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              16.height,
              Expanded(
                child: controller.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.parentBgColor,
                        ),
                      )
                    : controller.errorMessage != null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 48,
                                  color: Colors.red.withValues(alpha:0.6),
                                ),
                                16.height,
                                Text(
                                  controller.errorMessage!,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.textGreyColor,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                16.height,
                                ElevatedButton(
                                  onPressed: controller.loadPassengers,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.parentBgColor,
                                  ),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          )
                        : controller.passengers.isEmpty
                            ? Center(
                                child: DataNotFoundButtonWidget(
                                  title: controller.isTripEnded
                                      ? "No passengers were onboarded during this trip"
                                      : "No passengers found",
                                  buttonActive: false,
                                ),
                              )
                            : ListView.builder(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20,),
                                itemCount: controller.passengers.length,
                                itemBuilder: (context, index) {
                                  final passenger = controller.passengers[index];
                                  final user = passenger.participant.user;
                                  final status = passenger.status.toLowerCase();
                                  final isOnboarded =
                                      status == 'onboarded' || status == 'in';
                                  final isOffboarded =
                                      status == 'offboarded' || status == 'out';

                                  final tripType =
                                      controller.type?.toLowerCase() ??
                                          'pick-up';
                                  final location = tripType == 'drop'
                                      ? "${passenger.droppingPoint.boardingPoint} ➝ ${passenger.boardingPoint.boardingPoint}"
                                      : "${passenger.boardingPoint.boardingPoint} ➝ ${passenger.droppingPoint.boardingPoint}";

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: PassengerTileWidget(
                                      name: (user.firstName != null || user.lastName != null)
                                          ? "${user.firstName ?? ''} ${user.lastName ?? ''}"
                                              .trim()
                                              .capitalizeEachWord()
                                          : 'Unknown',
                                      location: location,
                                      imageUrl: '',
                                      isOnboarded: isOnboarded,
                                      isOffboarded: isOffboarded,
                                      onboardedTime: null,
                                      offboardedTime: null,
                                      onTap: null,
                                    ),
                                  );
                                },
                              ),
              ),
              20.height,
            ],
          ),
        );
      },
    );
  }
}

