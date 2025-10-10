import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import 'package:go_router/go_router.dart';

import '../controller/profile_controller.dart';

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

  final String name;
  final String relationship;
  final String phoneNo;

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
    required this.name,
    required this.relationship,
    required this.phoneNo,
  });

  Widget _buildInfoRow(String label, String value, {double? maxWidth}) {
    final controller = Get.find<ProfileController>();
    final key = GlobalKey();
    final LayerLink localLink = LayerLink();

    return GetBuilder<ProfileController>(
      id: controller.topTooltip,
      builder: (_) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            if (controller.activeTooltipValue != null) {
              controller.hidetooltip();
            }
          },
          // ignore: sized_box_for_whitespace
          child: Container(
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
                LayoutBuilder(builder: (context, constraints) {
                  final textPainter = TextPainter(
                    text: TextSpan(
                      text: value,
                      style: AppTextStyle.veryLargeHeader.copyWith(
                        color: AppColors.white,
                        fontSize: 14,
                      ),
                    ),
                    maxLines: 1,
                    textDirection: TextDirection.ltr,
                  );

                  textPainter.layout(maxWidth: constraints.maxWidth);

                  final isOverflowing = textPainter.didExceedMaxLines;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CompositedTransformTarget(
                        link: localLink,
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onTap: () {
                            if (isOverflowing) {
                              final RenderBox box = key.currentContext!
                                  .findRenderObject() as RenderBox;
                              final Offset position =
                                  box.localToGlobal(Offset.zero);

                              controller.toggleTooltip(
                                  context: context,
                                  value: value,
                                  maxWidth: constraints.maxWidth,
                                  layerLink: localLink);
                            }
                          },
                          child: Container(
                            key: key,
                            width: maxWidth,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              value,
                              style: AppTextStyle.veryLargeHeader.copyWith(
                                color: AppColors.white,
                                fontSize: 14,
                              ),
                              overflow: isOverflowing
                                  ? TextOverflow.ellipsis
                                  : TextOverflow.visible,
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ),
                      ),
                      if (isOverflowing &&
                          controller.activeTooltipValue == value)
                        Positioned(
                          top: 21,
                          left: 0,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: maxWidth ??
                                  MediaQuery.of(Get.context!).size.width * 0.8,
                            ),
                            child: Material(
                              color: AppColors.textGreyColor.withOpacity(0.7),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 7),
                                decoration: const BoxDecoration(
                                  color: AppColors.backgroundColor,
                                ),
                                child: Text(
                                  value,
                                  style: AppTextStyle.veryLargeHeader.copyWith(
                                    color: AppColors.white,
                                    fontSize: 13,
                                  ),
                                  softWrap: true,
                                  maxLines: 10,
                                  overflow: TextOverflow.visible,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }),
              ],
            ),
          ),
        );
      },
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
    return Stack(
      children: [
        SingleChildScrollView(
          child: Column(
            children: [
              _buildContainer(
                title: "Personal Details",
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
                            _buildInfoRow("Phone No", phonenumbervalue,
                                maxWidth: itemWidth),
                            _buildInfoRow("Email", emailvalue,
                                maxWidth: itemWidth),
                          ],
                        );
                      },
                    ),
                    10.height,
                  (datebirthvalue == null ||
 datebirthvalue.isEmpty ||
 datebirthvalue == "--")
    ? const SizedBox.shrink()
    : _buildInfoRow("Date of Birth", datebirthvalue),


                  ],
                ),
              ),
              5.height,
              _buildContainer(
                title: "Official Information",
                // trailing: Container(
                //   padding:
                //       const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                //   decoration: BoxDecoration(
                //     color: AppColors.parentBgColor,
                //     borderRadius: BorderRadius.circular(5),
                //   ),
                //   child: Text(
                //     '${statusLabel[0].toUpperCase()}${statusLabel.substring(1)}',
                //     style: AppTextStyle.veryLargeHeader.copyWith(
                //       color: AppColors.white,
                //       fontSize: 14,
                //     ),
                //     overflow: TextOverflow.ellipsis,
                //     maxLines: 1,
                //   ),
                // ),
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
                                // _buildInfoRow("Employee ID", empIdvalue,
                                //     maxWidth: itemWidth),
                                // 10.height,
                                _buildInfoRow("Manager", managervalue,
                                    maxWidth: itemWidth),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // _buildInfoRow("Joining Date", joiningDatevalue,
                                //     maxWidth: itemWidth),
                                // 10.height,
                                _buildInfoRow("Department", deptvalue,
                                    maxWidth: itemWidth),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // 50.height,
                                _buildInfoRow("Location", locationvalue,
                                    maxWidth: itemWidth),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              5.height,
              GetBuilder<ProfileController>(
                id: ProfileController.userGroupKey,
                builder: (controller) {
                  final groupName = GetStorage()
                      .read(LocalStorageKeyStrings.clientName)
                      .toString();
                  final roleName = GetStorage()
                      .read(LocalStorageKeyStrings.roleName)
                      .toString();

                  return Column(
                    children: [
                      _buildMenuItem(
                        "Organization Information",
                        () => controller.groupContact(),
                        isExpanded: controller.isGroupContact,
                      ),
                      if (controller.isGroupContact)
                        Container(
                          decoration: const BoxDecoration(
                            color: AppColors.bottomBarBackColor,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(10),
                              bottomRight: Radius.circular(10),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildInfoRow("Organization Name", groupName),
                                5.height,
                                _buildInfoRow("Role Name", roleName),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              5.height,
              GetBuilder<ProfileController>(
                  id: ProfileController.userEmergencyKey,
                  builder: (controller) {
                    final data =
                        name != '--' || relationship != '--' || phoneNo != '--';
                        if(!data) return const SizedBox.shrink();
                    return Column(
                      children: [
                        _buildMenuItem(
                          "Emergency Contact",
                          () => controller.emergencyContact(),
                          isExpanded: controller.isEmergencyContact,
                        ),
                        if (controller.isEmergencyContact && data)
                          Container(
                            decoration: const BoxDecoration(
                              color: AppColors.bottomBarBackColor,
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(8),
                                bottomRight: Radius.circular(8),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  double availableWidth = constraints.maxWidth;
                                  double itemWidth = (availableWidth - 40) / 3;

                                  return Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _buildInfoRow("Name", name,
                                              maxWidth: itemWidth),
                                          10.height,
                                          _buildInfoRow(
                                              "Relationship", relationship,
                                              maxWidth: itemWidth),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _buildInfoRow("Phone No.", phoneNo,
                                              maxWidth: itemWidth),
                                        ],
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                      ],
                    );
                  }),
              // 5.height,
              // _buildMenuItem("Preferences", () {}),
              5.height,
              _buildMenuItem("Delete Account Permanently", () {
                LocalStorageKeyStrings.appNavKey.currentContext
                    ?.push(AppRoutes.accountDeleteScreen);
                // Navigator.push(
                //   context,
                //   MaterialPageRoute(
                //     builder: (context) => const DeleteAccountScreen(),
                //   ),
                // );
              }),
              5.height,
              _buildMenuItem("Log Out", () async {
                if (GetStorage().read(LocalStorageKeyStrings.tripsId) == null) {
                  _exitAppDialog(context);
                } else {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        backgroundColor: AppColors.backgroundColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        title: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.parentBgColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.directions_car,
                                color: Colors.white,
                                size: 20,
                              ),
                              8.width,
                              Text(
                                "Trip in Progress",
                                style: AppTextStyle.largeHeader.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        content: Text(
                          "Your trip is not ended. Please end the trip then logout.",
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 16,
                            color: AppColors.white,
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: AppColors.parentBgColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              "OK",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                }
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem(String title, Function() onTap,
      {bool isExpanded = false}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.bottomBarBackColor,
          borderRadius: isExpanded
              ? const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                )
              : BorderRadius.circular(10),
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
            if (title == "Emergency Contact" || title == "Organization Information")
              Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up_outlined
                    : Icons.keyboard_arrow_down_outlined,
                color: AppColors.white,
                size: 20,
              )
            else
              const Icon(Icons.arrow_forward, color: AppColors.white, size: 15),
          ],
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
                      ?.go(AppRoutes.splash);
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
