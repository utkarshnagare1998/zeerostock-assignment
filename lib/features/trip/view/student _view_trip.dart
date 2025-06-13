import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/dropdown/title_dropdown_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';

class StudentViewTrip extends StatelessWidget {
  const StudentViewTrip({super.key});

  static const String _selectedRoute = "Rout 40 -snagamner to Paregon";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      drawer: const CustomDrawer(),
      body: Stack(
        children: [
          Column(
            children: [
              _buildHeader(),
              _buildBody(),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Vaibhav Bade",
                  style: AppTextStyle.largeHeader.copyWith(
                    color: AppColors.black,
                    fontSize: 30,
                  ),
                ),
                Text(
                  "Student",
                  style: AppTextStyle.largeNormalText
                      .copyWith(color: AppColors.white),
                ),
                Text(
                  "Bhanudas Dere English Medium School",
                  style: AppTextStyle.largeNormalText
                      .copyWith(color: AppColors.white),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return const BackgroundImageWidget(
      mobileHeightFactor: 0.25,
      webHeight: 0.2,
      imagePath: AppImages.dashboardScreenBgImage,
    );
  }

  Widget _buildBody() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            _buildTitle(),
            Divider(
              color: AppColors.divideColor,
              thickness: 1.5,
            ),
            _buildTripContent(),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.only(left: 20, bottom: 20),
              child: FooterWidget(getStart: false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "MT TRIPS",
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildTripContent() {
    return Column(
      children: [
        _buildRouteDropdown(),
        20.height,
        _buildMapContainer(),
        20.height,
        _buildBusStatusCard(),
        10.height,
        _buildTripStatusCard(),
        10.height,
        _buildTripTimings(),
      ],
    );
  }

  Widget _buildRouteDropdown() {
    return TitleDropdownWidget(
      isOptional: false,
      isSearchable: false,
      items: ["Rout 40 -snagamner to Paregon"],
      selectedValue: _selectedRoute,
      borderColor: AppColors.cardBackgroundColor,
      itemTextColor: AppColors.white,
      backgroundColor: AppColors.cardBackgroundColor,
      isDropdownOnly: true,
    );
  }

  Widget _buildMapContainer() {
    return Container(
      height: 170,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
      ),
     
      child: const Center(
        child: Text('Map View'),
      ),
    );
  }

  Widget _buildBusStatusCard() {
    return Container(
      height: 40,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.parentBgColor,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Bus Arriving in 10 min",
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripStatusCard() {
    return Container(
      height: 40,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.greyTextColor,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Trip not Active",
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripTimings() {
    return Row(
      children: [
        _buildTimingColumn("Onboarded", "10:20 AM"),
        15.width,
        _buildTimingColumn("Offboarded", "--"),
      ],
    );
  }

  Widget _buildTimingColumn(String label, String time) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.largeNormalText.copyWith(
            color: AppColors.greyTextColor,
            fontSize: 15,
          ),
        ),
        4.height,
        Text(
          time,
          style: AppTextStyle.largeNormalText.copyWith(
            color: AppColors.white,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
