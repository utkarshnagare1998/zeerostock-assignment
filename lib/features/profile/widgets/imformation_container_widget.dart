import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/themes/app_text_style.dart';
import 'package:go_router/go_router.dart';
 
class InformationContainerWidget extends StatelessWidget {
  final String statusLabel;
  final String phonenumbervalue;
  final String datebirthvalue;
  final String emailvalue;
  final String locationvalue;
  final String deptvalue;
  final String empIdvalue;
  final String managervalue;
  final String joiningDatevalue;

  const InformationContainerWidget({
    super.key,
    required this.phonenumbervalue,
    required this.datebirthvalue,
    required this.emailvalue,
    required this.locationvalue,
    required this.deptvalue,
    required this.managervalue,
    required this.joiningDatevalue,
    required this.empIdvalue,
    required this.statusLabel,
  });

  Widget _buildInfoRow(String label, String value, {double? maxWidth}) {
    return Container(
      width: maxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyle.veryLargeHeader
                .copyWith(color: AppColors.textGreyColor, fontSize: 13),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          Text(
            value,
            style: AppTextStyle.veryLargeHeader
                .copyWith(color: AppColors.white, fontSize: 14),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ],
      ),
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
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyle.veryLargeHeader
                        .copyWith(color: AppColors.white, fontSize: 15),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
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
              LayoutBuilder(
                builder: (context, constraints) {
                  double availableWidth = constraints.maxWidth;
                  double itemWidth = (availableWidth - 20) / 2; 
                  
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoRow("Phone No", phonenumbervalue, maxWidth: itemWidth),
                      _buildInfoRow("Email", emailvalue, maxWidth: itemWidth),
                    ],
                  );
                },
              ),
              10.height,
              _buildInfoRow("Date of Birth", datebirthvalue),
            ],
          ),
        ),
        15.height,
        _buildContainer(
          title: "OFFICIAL INFORMATION",
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.parentBgColor,
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              '${statusLabel[0].toUpperCase()}${statusLabel.substring(1)}',
              style: AppTextStyle.veryLargeHeader.copyWith(
                color: AppColors.white,
                fontSize: 14,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          child: Column(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  double availableWidth = constraints.maxWidth;
                  double itemWidth = (availableWidth - 40) / 3; 
                  
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow("Employee ID", empIdvalue, maxWidth: itemWidth),
                          10.height,
                          _buildInfoRow("Manager", managervalue, maxWidth: itemWidth),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow("Joining Date", joiningDatevalue, maxWidth: itemWidth),
                          10.height,
                          _buildInfoRow("Dept", deptvalue, maxWidth: itemWidth),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          50.height,
                          _buildInfoRow("Location", locationvalue, maxWidth: itemWidth),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        10.height,
        // _buildMenuItem("Banking Information", () {}),
        // _buildMenuItem("Preferences", () {}),
        _buildMenuItem("Delete User Permanently", () {
          LocalStorageKeyStrings.appNavKey.currentContext?.push(AppRouter.accountDeleteScreen);
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(
          //     builder: (context) => const DeleteAccountScreen(),
          //   ),
          // );
        }),
        _buildMenuItem("Log Out", () async {
          _exitAppDialog(context);
        }),
      ],
    );
  }

  Widget _buildMenuItem(String title, Function() onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppColors.bottomBarBackColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyle.veryLargeHeader
                      .copyWith(color: AppColors.white, fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              const Icon(Icons.arrow_forward, color: AppColors.white, size: 15),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _exitAppDialog(BuildContext context) async {
    return await showDialog(
          barrierDismissible: false,
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.backgroundColor,
            title: Row(
              children: [
                const Icon(Icons.exit_to_app, color: AppColors.parentBgColor),
                5.width,
                Expanded(
                  child: Text(
                    "Exit",
                    style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            content: Text(
              "Are you sure you want to log out?",
              style: AppTextStyle.mediumNormalText
                  .copyWith(fontSize: 18, color: Colors.white),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text("No",
                    style: AppTextStyle.mediumNormalText
                        .copyWith(color: Colors.white, fontSize: 14)),
              ),
              TextButton(
                onPressed: () async {
                  await GetStorage().erase();
                  await Get.deleteAll(force: true);
                  // ignore: use_build_context_synchronously
                  Navigator.pop(context);
                  LocalStorageKeyStrings.appNavKey.currentContext
                      ?.go(AppRouter.splash);
                },
                child: Text("Yes",
                    style: AppTextStyle.mediumNormalText
                        .copyWith(color: AppColors.redColorDark, fontSize: 16)),
              ),
            ],
          ),
        ) ??
        false;
  }
}