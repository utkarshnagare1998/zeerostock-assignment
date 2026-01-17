import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_navigation_handler.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import 'package:office_book_app/utils/widgets/footer_widget.dart';
import 'package:office_book_app/utils/widgets/loader/app_lottie_loader.dart';
import 'package:office_book_app/utils/widgets/user_header_widget.dart';

import '../../../utils/pagination/pagination_widget.dart';
import '../controller/trip_details_controller.dart';
import '../widgets/trip_detail_card.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';

class TripDetailsScreen extends StatelessWidget with BackNavigationHandler {
  TripDetailsScreen({super.key});

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final TripDetailsController _controller = Get.put(TripDetailsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawer: const CustomDrawer(),
      body: SafeArea(
        top: false,
        bottom: true,
        child: Stack(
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
                    child: GetBuilder<TripDetailsController>(
                      id: _controller.tripDetailsWidgetKey,
                      init: _controller,
                      builder: (controller) {
                        if (controller.isLoading) {
                          return const Center(child: AppLottieLoader());
                        }

                        return RefreshIndicator(
                          onRefresh: controller.loadTrips,
                          child: PaginationWidget(
                            totalRecords: controller.totalRecords,
                            itemCount: controller.trips.length,
                            pageSize: controller.pageSize,
                            fetchData: controller.fetchTripsPaginated,
                            shimmer: const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.parentBgColor,
                              ),
                            ),
                            noResultFound: const DataNotFoundButtonWidget(
                              title: "No Trip Details Available",
                              des: "",
                              buttonActive: false,
                            ),
                            itemBuilder: (context, index) {
                              final trip = controller.trips[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    // Show "Payment History" button only once (above the first card)
                                    // if (index == 0)
                                    //   TextButton(
                                    //     onPressed: () => controller
                                    //         .openPaymentHistory(trip, context),
                                    //     child: const Text('Payment History'),
                                    //   ),
                                    if (index == 0)
                                      InkWell(
                                        onTap: () {
                                          controller.openPaymentHistory(
                                              trip, context);
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(7.0),
                                          child:  Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                              const Icon(
                                                Icons.history,
                                                color: AppColors.parentBgColor,
                                                size: 16,
                                              ),
                                              4.width,
                                               Text(
                                                "Payment History",
                                                style:  AppTextStyle.mediumNormalText.copyWith(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColors.parentBgColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    TripDetailCard(
                                      trip: trip,
                                      onTap: () => controller.openTripDetail(
                                        trip,
                                        context,
                                      ),
                                      onViewPressed: () => controller
                                          .openTripDetail(trip, context),
                                      onLiveTrackingPressed: () =>
                                          controller.openLiveTracking(
                                        trip,
                                        context,
                                      ),
                                      margin: EdgeInsets.zero,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ),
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
}
