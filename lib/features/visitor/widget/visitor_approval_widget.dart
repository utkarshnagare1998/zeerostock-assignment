import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class InformationContainerWidget extends StatelessWidget {
  final String phonenumbervalue;
  final String reasonvalue;
  final String emailvalue;
  final String withmeetNamevalue;
  final String arrivalDatevalue;
  final String requestNamevalue;
  final String arrivalTimevalue;
  final Function() successOntap;
  final Function() rejctOntap;
  final String status;

  const InformationContainerWidget({
    super.key,
    required this.phonenumbervalue,
    required this.reasonvalue,
    required this.emailvalue,
    required this.withmeetNamevalue,
    required this.requestNamevalue,
    required this.arrivalTimevalue,
    required this.arrivalDatevalue,
    required this.successOntap,
    required this.rejctOntap,
    required this.status,
  });

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppTextStyle.veryLargeHeader
                .copyWith(color: AppColors.textGreyColor, fontSize: 13)),
        Text(value,
            style: AppTextStyle.veryLargeHeader.copyWith(
              color: AppColors.white,
              fontSize: 14,
            )),
      ],
    );
  }

  Widget _buildContainer(
      {required String title, required Widget child, Widget? trailing}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title,
                    style: AppTextStyle.veryLargeHeader
                        .copyWith(color: AppColors.white, fontSize: 15)),
                if (trailing != null) trailing,
              ],
            ),
          ),
          10.height,
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildContainer(
          title: "PERSONAL DETAILS",
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoRow("Phone No", phonenumbervalue),
                  _buildInfoRow("Email", emailvalue),
                  const SizedBox(),
                ],
              ),
              10.height,
              _buildInfoRow("Reason", reasonvalue),
            ],
          ),
        ),
        15.height,
        _buildContainer(
          title: "OTHER DETAILS",
          //
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow("Arrival Date", arrivalDatevalue),
                      10.height,
                      _buildInfoRow("Arrival Time", arrivalTimevalue),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow("Request By", requestNamevalue),
                      10.height,
                      _buildInfoRow("Meeting With", withmeetNamevalue),
                    ],
                  ),
                  30.width,
                ],
              ),
            ],
          ),
        ),
        10.height,
        ..._buildMenuItemsBasedOnStatus(),
      ],
    );
  }

  Widget _buildMenuItem(String title, Color bgColor, Function() ontap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: InkWell(
        onTap: ontap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: AppTextStyle.veryLargeHeader
                      .copyWith(color: AppColors.white, fontSize: 16)),
              const Icon(Icons.arrow_forward, color: AppColors.white, size: 15),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItemForLable(String title, Color bgColor, Function() ontap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: InkWell(
        onTap: ontap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title,
                  style: AppTextStyle.veryLargeHeader
                      .copyWith(color: AppColors.white, fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMenuItemsBasedOnStatus() {
    switch (status.toLowerCase()) {
      case "pending":
        return [
          _buildMenuItem("APPROVE", AppColors.parentBgColor, successOntap),
          _buildMenuItem("REJECT", AppColors.orangeColor, rejctOntap),
        ];
      case "approved":
        return [
          _buildMenuItemForLable("APPROVED", AppColors.parentBgColor, () {}),
        ];
      case "rejected":
        return [
          _buildMenuItemForLable("REJECTED", AppColors.orangeColor, () {}),
        ];
      default:
        return [];
    }
  }
}
