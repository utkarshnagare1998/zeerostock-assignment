import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/trip/widgets/trip_history_card.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/custom_drawer_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/trip_controller.dart';
import '../model/route_response_model.dart';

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

  String? selectedRoute;
  RouteData? selectedRouteData;

  @override
  void initState() {
    super.initState();
    // Fetch available routes when screen loads
    tripController.getAllAvalaibleRoute();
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
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        Expanded(
                          child: RefreshIndicator.adaptive(
                            color: AppColors.parentBgColor,
                            onRefresh: () async {
                              await tripController.getAllActiveParticipents();
                              await tripController.getAllAvalaibleRoute();
                            },
                            child: ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildTitleWithTrailing(
                                        title: "MY TRIPS",
                                        trailingWidget: PrimaryElevatedButton(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 25, vertical: 5),
                                          label: "Start",
                                          textColor: AppColors.white,
                                          buttonColor:
                                              AppColors.white.withOpacity(0.09),
                                          onPressed: _onStartTripPressed,
                                        ),
                                      ),
                                      const Divider(),
                                      10.height,

                                      // Route Dropdown Integration
                                      GetBuilder<TripController>(
                                        id: tripController.getAllRouteWidgetKey,
                                        builder: (controller) {
                                          if (controller.isLoading) {
                                            return Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 15),
                                              child: Row(
                                                children: [
                                                  SizedBox(
                                                    width: 20,
                                                    height: 20,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      valueColor:
                                                          AlwaysStoppedAnimation<
                                                                  Color>(
                                                              AppColors.white),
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
                                            return Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 15),
                                              child: Text(
                                                "No routes available",
                                                style: AppTextStyle.mediumHeader
                                                    .copyWith(
                                                  color: AppColors.white
                                                      .withOpacity(0.7),
                                                  fontSize: 14,
                                                ),
                                              ),
                                            );
                                          }

                                          // Create dropdown items from API response
                                          List<String> routeItems = controller
                                              .routeResponseModel!.data!
                                              .map((routeData) =>
                                                  _formatRouteDisplay(
                                                      routeData))
                                              .toList();

                                          return TitleDropdownWidget(
                                            title: "Select Route",
                                            isTitleRequired: true,
                                            items: routeItems,
                                            selectedValue:
                                                selectedRoute.toString(),
                                            hintText: "Choose a route",
                                            textStyle: AppTextStyle.mediumHeader
                                                .copyWith(
                                                    color: AppColors.white),
                                            // hintTextColor: AppColors.white.withOpacity(0.7),
                                            // backgroundColor: Colors.transparent,
                                            // borderColor: AppColors.white.withOpacity(0.3),
                                            // dropdownBackgroundColor: AppColors.white,
                                            // itemTextColor: AppColors.black,
                                            onChanged: (String? value) {
                                              setState(() {
                                                selectedRoute = value;
                                                // Find the corresponding route data
                                                if (value != null) {
                                                  int index =
                                                      routeItems.indexOf(value);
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

                                      // Display selected route details (optional)
                                      if (selectedRouteData != null)
                                        _buildSelectedRouteInfo(),

                                      10.height,

                                      _buildTitleWithTrailing(
                                        title: "RECENT TRIPS",
                                        trailingWidget: Container(
                                          padding: const EdgeInsets.all(5),
                                          decoration: BoxDecoration(
                                            color: AppColors.white
                                                .withOpacity(0.05),
                                            borderRadius:
                                                BorderRadius.circular(5),
                                          ),
                                          child: SvgPicture.asset(
                                              AppImages.calendarIcon),
                                        ),
                                      ),
                                      const Divider(),
                                      10.height,

                                      GetBuilder<TripController>(
                                        id: tripController.recentTripWidgetKey,
                                        builder: (controller) {
                                          if (controller.isLoading) {
                                            return const Center(
                                                child:
                                                    CircularProgressIndicator(color: AppColors.parentBgColor,));
                                          }
                                          if (controller.recentTripResponseModel
                                                      ?.data ==
                                                  null ||
                                              controller
                                                  .recentTripResponseModel!
                                                  .data!
                                                  .isEmpty) {
                                            return ListView.builder(
                                              shrinkWrap: true,
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              itemCount: 6,
                                              itemBuilder: (context, index) {
                                                return Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          bottom: 12.0),
                                                  child: TripHistoryCard(
                                                    route:
                                                        "Route ${index + 40} - Sangamner - Paregaon",
                                                    dateOfTrip:
                                                        "10/10/201${index + 1}",
                                                    endTime: "01:1${index} AM",
                                                    startTime:
                                                        "10:4${index} PM",
                                                    onBoardedCount:
                                                        "${10 + index}",
                                                  ),
                                                );
                                              },
                                            );
                                          }

                                          return ListView.builder(
                                            shrinkWrap: true,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            itemCount: controller
                                                .recentTripResponseModel!
                                                .data!
                                                .length,
                                            itemBuilder: (context, index) {
                                              final trip = controller
                                                  .recentTripResponseModel!
                                                  .data![index];
                                              return Padding(
                                                padding: const EdgeInsets.only(
                                                    bottom: 12.0),
                                                child: TripHistoryCard(
                                                  route:
                                                      "${trip.route?.routeNumber ?? 'N/A'} - ${trip.route?.boardingPoint ?? 'N/A'} - ${trip.route?.droppingPoint ?? 'N/A'}",
                                                  dateOfTrip: trip.startDate
                                                          .toString() ??
                                                      "N/A",
                                                  endTime:
                                                      trip.endTime ?? "N/A",
                                                  startTime:
                                                      trip.startTime ?? "N/A",
                                                  onBoardedCount:
                                                      "${trip.participantsCount ?? 0}",
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      ),
                                    ],
                                  ),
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
                  ),
                ),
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

  // Format route display string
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

  // Print selected route details
  void _printSelectedRouteDetails() {
    if (selectedRouteData != null) {
      print("=== SELECTED ROUTE DETAILS ===");
      print("Route ID: ${selectedRouteData!.route?.id}");
      print("Vehicle ID: ${selectedRouteData!.vehicleId}");
      print("Driver ID: ${selectedRouteData!.driverId}");
      print("Caretaker ID: ${selectedRouteData!.caretakerId}");
      print("Route Number: ${selectedRouteData!.route?.routeNumber}");
      print("Boarding Point: ${selectedRouteData!.route?.boardingPoint}");
      print("Dropping Point: ${selectedRouteData!.route?.droppingPoint}");
      print("Vehicle Number: ${selectedRouteData!.vehicle?.vehicleNumber}");
      print(
          "Driver Name: ${selectedRouteData!.driver?.firstName} ${selectedRouteData!.driver?.lastName}");
      print(
          "Caretaker Name: ${selectedRouteData!.caretaker?.firstName} ${selectedRouteData!.caretaker?.lastName}");
      print("===============================");
    }
  }

  // Handle start trip button press
  void _onStartTripPressed() {
    // Validate form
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

    // Check if route is selected
    if (selectedRouteData == null) {
      Get.snackbar(
        "Route Required",
        "Please select a route to start the trip",
        backgroundColor: Colors.orange.withOpacity(0.8),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    // Validate required IDs
    if (selectedRouteData!.vehicleId == null ||
        selectedRouteData!.driverId == null ||
        selectedRouteData!.caretakerId == null ||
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

    // Print the required IDs
    print("=== STARTING TRIP ===");
    print("Vehicle ID: ${selectedRouteData!.vehicleId}");
    print("Driver ID: ${selectedRouteData!.driverId}");
    print("Caretaker ID: ${selectedRouteData!.caretakerId}");
    print("Route ID: ${selectedRouteData!.route!.id}");
    print("====================");

    // Show confirmation dialog
    _showStartTripConfirmation();
  }

  // Show confirmation dialog before starting trip
 void _showStartTripConfirmation() {
  String? selectedPath;

  List<String> pathOptions = ['Pick-Up', 'Drop'];

  showDialog(
    context: LocalStorageKeyStrings.appNavKey.currentContext!,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: AppColors.white,
            title: Text("Start Trip", style: TextStyle(color: AppColors.black)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Select Trip Path:", style: TextStyle(color: AppColors.black)),
                const SizedBox(height: 10),
                DropdownButton<String>(
                  value: selectedPath,
                  hint: const Text("Select Path"),
                  isExpanded: true,
                  items: pathOptions.map((path) {
                    return DropdownMenuItem<String>(
                      value: path,
                      child: Text(path),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedPath = value;
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () {
                  if (selectedPath != null) {
                    Navigator.pop(context);
                    _callStartTripAPI(selectedPath!);
                  } else {
                    ToastServices.error("Error", "Please select a path.");
                  }
                },
                child: const Text("Start Trip"),
              ),
            ],
          );
        },
      );
    },
  );



  }

  // Call start trip API with selected route data
  void _callStartTripAPI(String selectedPath) {
    DateTime now = DateTime.now();
    String currentDate =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    String currentTime =
        "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:00";

    Map<String, dynamic> data = {
      "start_date": currentDate,
      "end_date": currentDate,
      "start_time": currentTime,
      "type": selectedPath,
      "end_time": "18:00:00",
      "route_id": selectedRouteData!.route!.id!,
      "driver_id": selectedRouteData!.driverId!,
      "vehicle_id": selectedRouteData!.vehicleId!,
      "caretaker_id": selectedRouteData!.caretakerId!,
    };

    tripController.StartTrip(data);
  }

  // Build selected route info widget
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
          Text(
            "Selected Route Details",
            style: AppTextStyle.mediumHeader.copyWith(
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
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
          Text(
            "$label: ",
            style: AppTextStyle.mediumHeader.copyWith(
              color: AppColors.white.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
          Text(
            value,
            style: AppTextStyle.mediumHeader.copyWith(
              color: AppColors.white,
              fontSize: 12,
            ),
          ),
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
        Text(
          title,
          style: AppTextStyle.mediumHeader.copyWith(
            color: AppColors.white,
            fontSize: 15,
            height: 1,
          ),
        ),
        const Spacer(),
        trailingWidget,
      ],
    );
  }
}

// Extension to TripController for handling start trip with route data
// extension TripControllerStartTripExtension on TripController {
//   Future<void> startTripWithRoute({
//     required String routeId,
//     required String vehicleId,
//     required String driverId,
//     required String caretakerId,
//   }) async {
//     try {
//       showLoadingDialog();
      
//       String clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      
//       // Get current date and time
//       DateTime now = DateTime.now();
//       String currentDate = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
//       String currentTime = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:00";
      
//       Map<String, dynamic> data = {
//         "start_date": currentDate,
//         "end_date": currentDate,
//         "start_time": currentTime,
//         "type": "Pick-up",
//         "end_time": "18:00:00",
//         "route_id": routeId,
//         "driver_id": driverId,
//         "vehicle_id": vehicleId,
//         "caretaker_id": caretakerId,
//       };
      
//       print("=== START TRIP API DATA ===");
//       print(data);
//       print("===========================");
      
//       await tripRepo.startTrip(data: data, clientId: clientId);
      
//       Get.snackbar(
//         "Success",
//         "Trip started successfully!",
//         backgroundColor: Colors.green.withOpacity(0.8),
//         colorText: Colors.white,
//         snackPosition: SnackPosition.TOP,
//       );
      
//       // Start location tracking
//       onTripStart();
      
//     } catch (e) {
//       print("Error starting trip: $e");
//       ToastServices.error("Error", "Something went wrong. Please try after some time!");
//     } finally {
//       hideLoadingDialog();
//     }
//   }
// }