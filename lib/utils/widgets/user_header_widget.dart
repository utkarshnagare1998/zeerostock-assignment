import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../constants/app_colors.dart';
import '../constants/app_images.dart';
import '../themes/app_text_style.dart';

class UserHeaderWidget extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const UserHeaderWidget({super.key, required this.scaffoldKey});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            30.height,
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text("Raosaheb Ghuge",
                    style: AppTextStyle.largeHeader.copyWith(
                        color: AppColors.black,
                        fontSize: 34,
                        fontWeight: FontWeight.bold)),
              ],
            ),
            Text(
              "Team Leader",
              style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.whiteColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold),
            ),
            3.height,
            Text(
              "Bhanudas Dere English Medium School",
              style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const Spacer(),
        Column(
          children: [
            Row(
              children: [
                _buildIcon(
                  context,
                  AppImages.bellIcon,
                ),
                10.width,
                InkWell(
                  onTap: () {
                    scaffoldKey.currentState?.openDrawer();
                  },
                  child: _buildProfileImage(),
                ),
              ],
            ),
          ],
        )
      ],
    );
  }

  /// Builds an action icon with navigation
  Widget _buildIcon(BuildContext context, String asset) {
    return InkWell(
      onTap: () {},
      child: SvgPicture.asset(
        asset,
        height: 28,
        width: 28,
      ),
    );
  }

  /// Creates a circular profile image
  Widget _buildProfileImage() {
    return Container(
      height: 28,
      width: 28,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        image: DecorationImage(
          image: NetworkImage(
              "https://img.freepik.com/free-photo/attractive-caucasian-businesswoman_144627-247.jpg"),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
