// ignore_for_file: deprecated_member_use


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/extension/sized_box_extension.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/constants/app_strings.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/date_conversion.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/custom_drawer_widget.dart';
import '../../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../../utils/widgets/footer_widget.dart';
import '../../../../utils/widgets/user_header_widget.dart';
import '../../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../../../payement_gateway/widget/payment_bottom_sheet.dart';
import '../controller/hostel_fee_controller.dart';

class HostelFeeDetailScreen extends StatefulWidget {
  const HostelFeeDetailScreen({super.key});

  @override
  State<HostelFeeDetailScreen> createState() => _HostelFeeDetailScreenState();
}

class _HostelFeeDetailScreenState extends State<HostelFeeDetailScreen>
    with WidgetsBindingObserver, BackNavigationHandler {
  final HostelFeeController controller = Get.find<HostelFeeController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    controller.refreshData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      controller.refreshData();
    }
  }

  @override
  Widget build(BuildContext context) {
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
        extendBody: true,
        drawer: const CustomDrawer(),
        backgroundColor: AppColors.backgroundColor,
        body: Stack(
          children: [
            Column(
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.hostelFees,
                        style: AppTextStyle.mediumHeader.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            InkWell(
                              onTap: () {
                              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                                  '${AppRoutes.feesPaymentScreen}?type=hostel',
                                );
                              },
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.history,
                                    color: AppColors.parentBgColor,
                                    size: 16,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    "Payment History",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.parentBgColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      GetBuilder<HostelFeeController>(
                          id: HostelFeeController.feeDetailsId,
                          builder: (controller) {
                            return _buildSummaryCard(controller);
                          }),
                      10.height,
                      GetBuilder<HostelFeeController>(
                        id: HostelFeeController.feeDetailsId,
                        builder: (controller) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppStrings.allFeesText,
                                style: AppTextStyle.largeHeader.copyWith(
                                  fontSize: 16,
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      10.height,
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: RefreshIndicator.adaptive(
                      color: AppColors.parentBgColor,
                      backgroundColor: AppColors.cardBackgroundColor,
                      onRefresh: () async{
                        controller.refreshData();
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: GetBuilder<HostelFeeController>(
                            id: HostelFeeController.feeDetailsId,
                            builder: (controller) {
                              if (controller.isLoading) {
                                return const Center(
                                    child: CircularProgressIndicator(
                                  color: AppColors.parentBgColor,
                                ));
                              }

                              if (controller.feesTemplates.isEmpty) {
                                return const Center(
                                    child: DataNotFoundButtonWidget(
                                  title: "No fees information available",
                                  buttonActive: false,
                                ));
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ListView.builder(
                                    shrinkWrap: true,
                                    scrollDirection: Axis.vertical,
                                    physics: const NeverScrollableScrollPhysics(),
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 8),
                                    itemCount: controller.feesTemplates.length,
                                    itemBuilder: (context, index) {
                                      return _buildExpandableFeeTemplateCard(
                                          context, controller, index);
                                    },
                                  ),
                                  30.height,
                                ],
                              );
                            }),
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 20.0, bottom: 20),
                  child: FooterWidget(
                    getStart: false,
                    isLast: true,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UserHeaderWidget(
                    scaffoldKey: scaffoldKey,
                  ),
                  // 30.height,
                  // GetBuilder<HostelFeeController>(
                  //   id: HostelFeeController.academicSessionId,
                  //   builder: (controller) {
                  //     if (controller.isLoadingAcademicSessions) {
                  //       return const Padding(
                  //         padding: EdgeInsets.symmetric(vertical: 8.0),
                  //         child: Center(
                  //           child: SizedBox(
                  //             height: 20,
                  //             width: 20,
                  //             child: CircularProgressIndicator(
                  //               strokeWidth: 2,
                  //               color: AppColors.parentBgColor,
                  //             ),
                  //           ),
                  //         ),
                  //       );
                  //     }

                  //     if (controller.academicSessions.isEmpty) {
                  //       return Padding(
                  //         padding: const EdgeInsets.symmetric(vertical: 8.0),
                  //         child: Text(
                  //           "No academic sessions available",
                  //           style: AppTextStyle.smallNormalText.copyWith(
                  //             color: AppColors.white,
                  //           ),
                  //         ),
                  //       );
                  //     }

                  //     return Padding(
                  //       padding: const EdgeInsets.symmetric(vertical: 8.0),
                  //       child: Row(
                  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //         children: [
                  //           Text(
                  //             "Academic Session:",
                  //             style: AppTextStyle.mediumNormalText.copyWith(
                  //               fontSize: 16,
                  //               color: AppColors.white,
                  //             ),
                  //           ),
                  //           Container(
                  //             decoration: BoxDecoration(
                  //               color: AppColors.bottomBarBackColor,
                  //               borderRadius: BorderRadius.circular(8),
                  //             ),
                  //             padding:
                  //                 const EdgeInsets.symmetric(horizontal: 12),
                  //             child: DropdownButton<SessionData>(
                  //               value: controller.selectedAcademicSession,
                  //               dropdownColor: AppColors.bottomBarBackColor,
                  //               underline: Container(),
                  //               icon: const Icon(
                  //                 Icons.keyboard_arrow_down,
                  //                 color: AppColors.white,
                  //               ),
                  //               style: AppTextStyle.mediumNormalText.copyWith(
                  //                 color: AppColors.white,
                  //               ),
                  //               borderRadius: BorderRadius.circular(12),
                  //               onChanged: (SessionData? newValue) {
                  //                 controller.changeAcademicSession(newValue);
                  //               },
                  //               items: controller.academicSessions
                  //                   .map<DropdownMenuItem<SessionData>>(
                  //                       (SessionData session) {
                  //                 return DropdownMenuItem<SessionData>(
                  //                   value: session,
                  //                   child: Row(
                  //                     children: [
                  //                       session.isCurrent == true
                  //                           ? Container(
                  //                               width: 8,
                  //                               height: 8,
                  //                               margin: const EdgeInsets.only(
                  //                                   right: 6),
                  //                               decoration: const BoxDecoration(
                  //                                 color:
                  //                                     AppColors.parentBgColor,
                  //                                 shape: BoxShape.circle,
                  //                               ),
                  //                             )
                  //                           : const SizedBox(width: 14),
                  //                       Text(
                  //                         session.session ?? "Unknown Session",
                  //                         style: AppTextStyle.mediumNormalText
                  //                             .copyWith(
                  //                           fontSize: 14,
                  //                           color: AppColors.white,
                  //                           fontWeight: session.id ==
                  //                                   controller
                  //                                       .selectedAcademicSession
                  //                                       ?.id
                  //                               ? FontWeight.bold
                  //                               : FontWeight.normal,
                  //                         ),
                  //                       ),
                  //                     ],
                  //                   ),
                  //                 );
                  //               }).toList(),
                  //             ),
                  //           ),
                  //         ],
                  //       ),
                  //     );
                  //   },
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Handle Pay Now button click - Show payment bottom sheet
  void _handlePayNowClick(dynamic installment, dynamic template) {
    LoggerService.log("=== PAY NOW BUTTON CLICKED ===");
    LoggerService.log("Template Name: ${template.templateName}");
    LoggerService.log("Template ID: ${template.id}");
    LoggerService.log("Template ID (alternate): ${template.templeteId}");
    LoggerService.log("Installment Number: ${installment.installmentNumber}");
    LoggerService.log("Installment ID: ${installment.id}");
    LoggerService.log("Amount to Pay: ₹${installment.amount}");
    LoggerService.log("Total Amount: ₹${installment.totalAmount}");
    LoggerService.log("Due Date: ${installment.dueDate}");
    LoggerService.log("Status: ${installment.status}");
    LoggerService.log("==============================");

    // Get required data from storage
    String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
    String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());
    String? admissionId = GetStorage().read(LocalStorageKeyStrings.hostelAddmissionId.toString());

    // Validate required data
    if (clientId == null || clientId.isEmpty) {
      ToastServices.error("Error", "Client ID not found. Please try again.");
      return;
    }

    if (userId == null || userId.isEmpty) {
      ToastServices.error("Error", "User ID not found. Please try again.");
      return;
    }

    if (admissionId == null || admissionId.isEmpty) {
      ToastServices.error("Error", "Admission ID not found. Please try again.");
      return;
    }

    // Convert amount to double
    double amount = double.tryParse(installment.amount.toString()) ?? 0.0;
    if (amount <= 0) {
      ToastServices.error("Error", "Invalid amount. Please try again.");
      return;
    }

    // Show payment bottom sheet
    PaymentBottomSheet.show(
      context: context,
      clientId: clientId,
      templateId: template.templeteId ?? template.id ?? "",
      feesDetailsId: template.id ?? "",
      installmentId: installment.id ?? "",
      academicSessionId: controller.academicSessionIds ?? "",
      amount: amount,
      referenceId: admissionId,
      userId: userId,
      receivedBy: userId, // Using userId as receivedBy for hostel fees
      returnUrl: "",
      installment: installment,
      template: template,
      type: 'hostel', // Specify this is for hostel fees
    ).then((_){
      controller.refreshData();
    });
  }

  Widget _buildSummaryCard(HostelFeeController controllers) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.totalDueText,
                style: AppTextStyle.largeNormalText.copyWith(
                  fontSize: 14,
                  color: AppColors.white,
                ),
              ),
              Text(
                "₹${controllers.hostelFeesTotalResponceModel?.summary?.totalRemainingAmount ?? 0}",
                style: AppTextStyle.largeNormalText.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.redColorDark,
                ),
              ),
            ],
          ),
          24.height,
          Row(
            children: [
              _buildSummaryItem(
                AppStrings.totalText,
                "₹${controllers.hostelFeesTotalResponceModel?.summary?.totalTemplateAmount ?? 0}",
                AppColors.white,
                flex: 1,
              ),
              Container(
                height: 40,
                width: 1,
                color: AppColors.white,
                margin: const EdgeInsets.symmetric(horizontal: 16),
              ),
              _buildSummaryItem(
                AppStrings.paidText,
                "₹${controllers.hostelFeesTotalResponceModel?.summary?.totalPaidAmount ?? 0}",
                AppColors.parentBgColor,
                align: CrossAxisAlignment.end,
                flex: 1,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String amount, Color color,
      {int flex = 1, CrossAxisAlignment align = CrossAxisAlignment.start}) {
    return Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: align,
        children: [
          Text(
            label,
            style: AppTextStyle.smallNormalText.copyWith(
              fontSize: 13,
              color: AppColors.white,
            ),
            textAlign: align == CrossAxisAlignment.end
                ? TextAlign.end
                : TextAlign.start,
          ),
          6.height,
          Text(
            amount,
            style: AppTextStyle.smallNormalText.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: color,
            ),
            textAlign: align == CrossAxisAlignment.end
                ? TextAlign.end
                : TextAlign.start,
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableFeeTemplateCard(
      BuildContext context, HostelFeeController controller, int index) {
    final template = controller.feesTemplates[index];
    final String builderId =
        "${HostelFeeController.templateExpansionId}_$index";

    return GetBuilder<HostelFeeController>(
      init: HostelFeeController(),
      id: builderId,
      builder: (_) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: () => controller.toggleTemplateExpansion(index),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              template.templateName,
                              style: AppTextStyle.largeNormalText.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                          Icon(
                            controller.expandedTemplates[index]
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: AppColors.white,
                          ),
                        ],
                      ),
                      16.height,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _buildTemplateDetailItem(
                              "Total Amount",
                              "₹${template.totalAmount}",
                              AppColors.white,
                            ),
                          ),
                          Expanded(
                            child: _buildTemplateDetailItem(
                              "Paid Amount",
                              "₹${template.paidAmount}",
                              AppColors.parentBgColor,
                            ),
                          ),
                          Expanded(
                            child: _buildTemplateDetailItem(
                              "Remaining",
                              "₹${template.remainingAmount}",
                              template.remainingAmount == "0"
                                  ? AppColors.parentBgColor
                                  : AppColors.orangeColor,
                            ),
                          ),
                        ],
                      ),
                      16.height,
                      InkWell(
                        onTap: () {
                          LocalStorageKeyStrings.appNavKey.currentContext
                              ?.push(
                            AppRoutes.feesDetailsComponentsScreen,
                            extra: {
                              'templateId': template.templeteId,
                              'templateName': template.templateName,
                            },
                          );
                                                },
                        child: Container(
                          width: double.infinity,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.bottomBarBackColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              const Icon(
                                Icons.list_alt,
                                color: AppColors.parentBgColor,
                                size: 16,
                              ),
                              8.width,
                              Text(
                                "View Fees Details",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 14,
                                  color: AppColors.parentBgColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (controller.expandedTemplates[index])
                Column(
                  children: [
                    const Divider(color: Colors.white24, height: 1),
                    Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          Text(
                            "Installments",
                            style: AppTextStyle.largeNormalText.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: template.installments.length,
                      itemBuilder: (context, installmentIndex) {
                      final installment = template.installments[installmentIndex];
                        Color statusColor;
                        String statusLabel;
                      final status = (installment.status ).toLowerCase().trim();
                      final remainingAmount = double.tryParse(installment.amount.toString()) ?? 0;
                      final totalAmount = double.tryParse(installment.totalAmount.toString()) ?? 0;
                        if (remainingAmount == 0) {
                          statusColor = AppColors.parentBgColor;
                          statusLabel = "Paid";
                      } else if (remainingAmount > 0 && remainingAmount < totalAmount) {
                          statusColor = AppColors.orangeColor;
                          statusLabel = "Partially Paid";
                        } else if (remainingAmount == totalAmount) {
                          if (status == "overdue") {
                            statusColor = AppColors.redColor;
                            statusLabel = "Overdue";
                          } else {
                            statusColor = AppColors.orangeColor;
                            statusLabel = "Pending";
                          }
                        } else {
                          if (status == "paid") {
                            statusColor = AppColors.parentBgColor;
                            statusLabel = "Paid";
                          } else if (status == "overdue") {
                            statusColor = AppColors.redColor;
                            statusLabel = "Overdue";
                          } else {
                            statusColor = AppColors.orangeColor;
                            statusLabel = "Pending";
                          }
                        }
                        final bool canPay = remainingAmount > 0;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 1),
                          decoration: BoxDecoration(
                          color: AppColors.bottomBarBackColor.withOpacity(0.5),
                            border: Border(
                              bottom: BorderSide(
                              color: installmentIndex < template.installments.length - 1
                                    ? Colors.white12
                                    : Colors.transparent,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Installment ${installment.installmentNumber}",
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.white,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        if (statusLabel == "Pending")
                                          GestureDetector(
                                            onTap: () {
                                              showDialog(
                                                context: context,
                                                builder: (context) => AlertDialog(
                                                  backgroundColor: AppColors.cardBackgroundColor,
                                                  title:  Text("Confirmation", style: AppTextStyle.hintStyle.copyWith(color: AppColors.white, fontWeight: FontWeight.bold)),
                                                  content:  Text("Are you sure you want to delete this installment?", style: AppTextStyle.hintStyle.copyWith(color: AppColors.white)),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () => LocalStorageKeyStrings.appNavKey.currentContext!.pop(),
                                                      child:  Text("Cancel", style: AppTextStyle.hintStyle.copyWith(color: AppColors.white)),
                                                    ),
                                                    TextButton(
                                                      onPressed: () {
                                                       LocalStorageKeyStrings.appNavKey.currentContext!.pop();
                                                        controller.deleteInstallment(installmentId: installment.id);
                                                      },
                                                      child:  Text("Delete", style: AppTextStyle.hintStyle.copyWith(color: AppColors.redColor, fontWeight: FontWeight.bold)),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                            behavior: HitTestBehavior.opaque,
                                            child: Container(
                                              margin: const EdgeInsets.only(right: 8.0),
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: AppColors.redColor.withOpacity(0.15),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Icon(Icons.delete_outline, color: AppColors.redColor, size: 20),
                                            ),
                                          ),
                                        Container( 
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: statusColor.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            statusLabel, // Use the processed statusLabel instead of raw status
                                          style: AppTextStyle.smallNormalText.copyWith(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: statusColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                12.height,
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Total Amount",
                                          style: AppTextStyle.largeNormalText.copyWith(
                                              fontSize: 14,
                                            color: AppColors.white.withOpacity(0.7),
                                            ),
                                          ),
                                          4.height,
                                          Text(
                                            "₹${installment.totalAmount}",
                                          style: AppTextStyle.mediumNormalText.copyWith(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Remaining",
                                          style: AppTextStyle.largeNormalText.copyWith(
                                              fontSize: 14,
                                            color: AppColors.white.withOpacity(0.7),
                                            ),
                                          ),
                                          4.height,
                                          Text(
                                            "₹${installment.amount}",
                                          style: AppTextStyle.mediumNormalText.copyWith(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: remainingAmount == 0
                                                  ? AppColors.parentBgColor
                                                  : AppColors.orangeColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Due Date",
                                          style: AppTextStyle.largeNormalText.copyWith(
                                              fontSize: 14,
                                            color: AppColors.white.withOpacity(0.7),
                                            ),
                                          ),
                                          4.height,
                                          Text(
                                            DateTimeConversion
                                                .formatDateStringsWithIST(
                                                    installment.dueDate),
                                            style: AppTextStyle.mediumNormalText
                                                .copyWith(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: status == "overdue"
                                                  ? AppColors.redColor
                                                  : AppColors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                // FIXED: Show payment date for paid installments (when remaining = 0)
                                if (remainingAmount == 0 &&
                                    installment.paymentDate.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: Row(
                                      children: [
                                        Text(
                                          "Payment Date: ",
                                        style: AppTextStyle.largeNormalText.copyWith(
                                            fontSize: 14,
                                          color: AppColors.white.withOpacity(0.7),
                                          ),
                                        ),
                                        Text(
                                        DateTimeConversion.formatDateStringsWithIST(installment.paymentDate),
                                        style: AppTextStyle.largeNormalText.copyWith(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                // FIXED: Pay Now Button shows for all non-fully-paid installments (including partially paid)
                                if (canPay)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 16),
                                    child: InkWell(
                                      onTap: () {
                                      _handlePayNowClick(installment, template);
                                      },
                                      child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                        width: double.infinity,
                                        alignment: Alignment.center,
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              AppColors.parentBgColor,
                                              AppColors.parentBgColor
                                            ],
                                          ),
                                        borderRadius: BorderRadius.all(Radius.circular(10)),
                                        ),
                                        child: Text(
                                        status == "partially_paid" || status == "partially paid" || status == "partial" || 
                                        (remainingAmount > 0 && remainingAmount < totalAmount)
                                              ? "Pay Remaining"
                                              : "Pay Now",
                                        style: AppTextStyle.largeNormalText.copyWith(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
  Widget _buildTemplateDetailItem(
      String label, String amount, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.smallNormalText.copyWith(
            fontSize: 13,
            color: AppColors.white.withOpacity(0.7),
          ),
        ),
        4.height,
        Text(
          amount,
          style: AppTextStyle.smallNormalText.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
