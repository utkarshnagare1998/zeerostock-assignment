import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:office_book_app/features/trip/widgets/trip_history_card.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';

class TripHistoryScreen extends StatelessWidget {
  const TripHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTitleWithTrailing(
          title: "MY TRIPS",
          trailingWidget: PrimaryElevatedButton(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
            label: "Start",
            textColor: AppColors.white,
            buttonColor: AppColors.white.withOpacity(0.09),
            onPressed: () {},
          ),
        ),
        const Divider(),
        10.height,
        Text("DropDown",
            style: AppTextStyle.mediumHeader.copyWith(color: AppColors.white)),
        10.height,
        _buildTitleWithTrailing(
          title: "RECENT TRIPS",
          trailingWidget: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(5),
            ),
            child: SvgPicture.asset(AppImages.calendarIcon),
          ),
        ),
        const Divider(),
        10.height,
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 6,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: TripHistoryCard(
                route: "Route ${index + 40} - Sangamner - Paregaon",
                dateOfTrip: "10/10/201${index + 1}",
                endTime: "01:1${index} AM",
                startTime: "10:4${index} PM",
                onBoardedCount: "${10 + index}",
              ),
            );
          },
        ),
      ],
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
