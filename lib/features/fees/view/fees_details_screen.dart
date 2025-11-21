// ignore_for_file: deprecated_member_use

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../../payement_gateway/widget/payment_bottom_sheet.dart';
import '../controller/fees_details_controller.dart';
import '../model/admission_seation_model.dart';
import 'package:go_router/go_router.dart';

class FeesDetailsScreen extends StatefulWidget {
  const FeesDetailsScreen({super.key});

  @override
  State<FeesDetailsScreen> createState() => _FeesDetailsScreenState();
}

class _FeesDetailsScreenState extends State<FeesDetailsScreen>
    with WidgetsBindingObserver, BackNavigationHandler {
  final FeesDetailsController controller = Get.find<FeesDetailsController>();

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

  Future<void> _onRefresh() async {
    controller.refreshData();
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
                        "Total Fees",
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
                                LocalStorageKeyStrings.appNavKey.currentContext
                                    ?.push(
                                  '${AppRoutes.feesPaymentScreen}?type=receipt',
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
                      GetBuilder<FeesDetailsController>(
                          id: FeesDetailsController.feeDetailsId,
                          builder: (controller) {
                            return _buildSummaryCard(controller);
                          }),
                      10.height,
                      GetBuilder<FeesDetailsController>(
                        id: FeesDetailsController.feeDetailsId,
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
                    child: GetBuilder<FeesDetailsController>(
                        id: FeesDetailsController.feeDetailsId,
                        builder: (controller) {
                          if (controller.isLoading) {
                            return const Center(
                                child: CircularProgressIndicator(
                              color: AppColors.parentBgColor,
                            ));
                          }

                          if (controller.feesTemplates.isEmpty) {
                            return Center(
                                child: RefreshIndicator.adaptive(
                              onRefresh: _onRefresh,
                              color: AppColors.parentBgColor,
                              backgroundColor: AppColors.cardBackgroundColor,
                              child: const SingleChildScrollView(
                                physics: AlwaysScrollableScrollPhysics(),
                                child: DataNotFoundButtonWidget(
                                  title: "No fees information available",
                                  buttonActive: false,
                                ),
                              ),
                            ));
                          }

                          return RefreshIndicator.adaptive(
                            onRefresh: _onRefresh,
                            color: AppColors.parentBgColor,
                            backgroundColor: AppColors.cardBackgroundColor,
                            child: SingleChildScrollView(
                              // physics: const AlwaysScrollableScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ListView.builder(
                                    shrinkWrap: true,
                                    scrollDirection: Axis.vertical,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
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
                              ),
                            ),
                          );
                        }),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 20.0, bottom: 20),
                  child: FooterWidget(
                    getStart: false,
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
                  30.height,
                  GetBuilder<FeesDetailsController>(
                    id: FeesDetailsController.academicSessionId,
                    builder: (controller) {
                      if (controller.isLoadingAcademicSessions) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Center(
                            child: SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.parentBgColor,
                              ),
                            ),
                          ),
                        );
                      }

                   
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Academic Session:",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                fontSize: 16,
                                color: AppColors.white,
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.bottomBarBackColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 5),
                              child: DropdownButton2<SessionData>(
                                value: controller.selectedAcademicSession,
                                underline: Container(),
                                hint: SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.38,
                                  child: Text(
                                    controller.academicSessions.isNotEmpty
                                        ? (controller.selectedAcademicSession
                                                ?.session ??
                                            "Unknown Session")
                                        : "No sessions available",
                                    style: AppTextStyle.mediumHeader.copyWith(
                                      fontSize: 14,
                                      color: AppColors.white,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    softWrap: false,
                                  ),
                                ),
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.white,
                                ),
                                dropdownStyleData: DropdownStyleData(
                                  direction: DropdownDirection.left,
                                  maxHeight: 200,
                                  width:
                                      MediaQuery.of(context).size.width * 0.45,
                                  decoration: const BoxDecoration(
                                    color: AppColors.bottomBarBackColor,
                                    borderRadius: BorderRadius.only(
                                      bottomLeft: Radius.circular(12),
                                      bottomRight: Radius.circular(12),
                                    ),
                                  ),
                                  scrollbarTheme: ScrollbarThemeData(
                                    thumbVisibility:
                                        MaterialStateProperty.all(true),
                                    radius: const Radius.circular(4),
                                    thickness: MaterialStateProperty.all(4),
                                  ),
                                ),
                                onChanged: controller.academicSessions.length > 1 
                                    ? (SessionData? newValue) {
                                        controller.changeAcademicSession(newValue);
                                      }
                                    : null,
                                items: controller.academicSessions.length > 1
                                    ? controller.academicSessions
                                        .map((session) {
                                        return DropdownMenuItem<SessionData>(
                                          value: session,
                                          child: SizedBox(
                                            width: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.35,
                                            child: SingleChildScrollView(
                                              scrollDirection: Axis.horizontal,
                                              child: Row(
                                                children: [
                                                  if (session.isCurrent == true)
                                                    Container(
                                                      width: 3,
                                                      height: 8,
                                                      margin:
                                                          const EdgeInsets.only(
                                                              right: 6),
                                                      decoration:
                                                          const BoxDecoration(
                                                        color: AppColors
                                                            .parentBgColor,
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                  Text(
                                                    session.session ??
                                                        "Unknown Session",
                                                    style: AppTextStyle
                                                        .mediumHeader
                                                        .copyWith(
                                                      fontSize: 14,
                                                      color: AppColors.white,
                                                      fontWeight: session.id ==
                                                              controller
                                                                  .selectedAcademicSession
                                                                  ?.id
                                                          ? FontWeight.bold
                                                          : FontWeight.normal,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList()
                                    : controller.academicSessions.isNotEmpty
                                        ? [
                                            DropdownMenuItem<SessionData>(
                                              value: controller.academicSessions.first,
                                              child: SizedBox(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.35,
                                                child: SingleChildScrollView(
                                                  scrollDirection: Axis.horizontal,
                                                  child: Row(
                                                    children: [
                                                      if (controller.academicSessions.first.isCurrent == true)
                                                        Container(
                                                          width: 3,
                                                          height: 8,
                                                          margin:
                                                              const EdgeInsets.only(
                                                                  right: 6),
                                                          decoration:
                                                              const BoxDecoration(
                                                            color: AppColors
                                                                .parentBgColor,
                                                            shape: BoxShape.circle,
                                                          ),
                                                        ),
                                                      Text(
                                                        controller.academicSessions.first.session ??
                                                            "Unknown Session",
                                                        style: AppTextStyle
                                                            .mediumHeader
                                                            .copyWith(
                                                          fontSize: 14,
                                                          color: AppColors.white,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                        overflow:
                                                            TextOverflow.ellipsis,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ]
                                        : [
                                            const DropdownMenuItem<SessionData>(
                                              enabled: false,
                                              child: Text(
                                                "No sessions available",
                                                style:
                                                    TextStyle(color: Colors.grey),
                                              ),
                                            ),
                                          ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Handle Pay Now button click - Only LoggerService.logs the details

// Updated _handlePayNowClick method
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
    LoggerService.log("Fees Details ID: ${installment.feesDetailsId}");
    LoggerService.log("==============================");

    PaymentBottomSheet.show(
      context: context,
      clientId: GetStorage().read(LocalStorageKeyStrings.clientId),
      templateId: template.templeteId,
      feesDetailsId: installment.feesDetailsId ?? "",
      installmentId: installment.id,
      academicSessionId: controller.selectedAcademicSession!.id.toString(),
      amount: double.tryParse(installment.amount.toString()) ?? 0.0,
      referenceId: GetStorage().read(LocalStorageKeyStrings.admissionId),
      userId: GetStorage().read(LocalStorageKeyStrings.loggedInUserId),
      receivedBy: GetStorage().read(LocalStorageKeyStrings.loggedInUserId),
      returnUrl: "",
      installment: installment,
      template: template,
      type: 'academic', 
    ).then((_) {
      controller.refreshData();
    });
  }

  Widget _buildSummaryCard(FeesDetailsController controller) {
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
                "₹${controller.feesDetailsTotalResponceModel?.summary?.totalRemainingAmount ?? 0}",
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
                "₹${controller.feesDetailsTotalResponceModel?.summary?.totalComponentAmount ?? 0}",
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
                "₹${controller.feesDetailsTotalResponceModel?.summary?.totalPaidAmount ?? 0}",
                AppColors.parentBgColor,
                flex: 1,
              ),
              Container(
                height: 40,
                width: 1,
                color: AppColors.white,
                margin: const EdgeInsets.symmetric(horizontal: 16),
              ),
              _buildSummaryItem(
                "Discount",
                "₹${controller.feesDetailsTotalResponceModel?.summary?.totalDiscountAmount ?? 0}",
                AppColors.parentBgColor,
                flex: 1,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String amount, Color color,
      {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyle.smallNormalText.copyWith(
              fontSize: 13,
              color: AppColors.white,
            ),
          ),
          6.height,
          Text(
            amount,
            style: AppTextStyle.smallNormalText.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableFeeTemplateCard(
      BuildContext context, FeesDetailsController controller, int index) {
    final template = controller.feesTemplates[index];
    final String builderId =
        "${FeesDetailsController.templateExpansionId}_$index";
    return GetBuilder<FeesDetailsController>(
      init: FeesDetailsController(),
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
                          if (template.id != null) {
                            LocalStorageKeyStrings.appNavKey.currentContext
                                ?.push(
                              AppRoutes.feesDetailsComponentsScreen,
                              extra: {
                                'templateId': template.templeteId,
                                'templateName': template.templateName,
                              },
                            );
                          } else {
                            ToastServices.error(
                                "Error", "Template ID is not found!");
                          }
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
                              Expanded(
                                child: _buildTemplateDetailItem(
                                  "Discount",
                                  "₹${template.totalDiscount ?? "0"}", // <-- Use totalDiscount here
                                  AppColors.parentBgColor,
                                ),
                              ),
                              const Icon(
                                Icons.list_alt,
                                color: AppColors.parentBgColor,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "View Fee Components",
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
                    const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          Text(
                            "Installments",
                            style: TextStyle(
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
                        final installment =
                            template.installments[installmentIndex];
                        Color statusColor;
                        String statusLabel;
                        final status = installment.status?.toLowerCase() ?? "";

                        switch (status) {
                          case "paid":
                            statusColor = AppColors.parentBgColor;
                            statusLabel = "Paid";
                            break;
                          case "pending":
                            statusColor = AppColors.orangeColor;
                            statusLabel = "Pending";
                            break;
                          case "overdue":
                            statusColor = AppColors.redColor;
                            statusLabel = "Overdue";
                            break;
                          case "partially_paid":
                            statusColor = AppColors.orangeColor;
                            statusLabel = "Partially Paid";
                            break;
                          default:
                            statusColor = AppColors.orangeColor;
                            statusLabel = installment.status ?? "";
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 1),
                          decoration: BoxDecoration(
                            color:
                                AppColors.bottomBarBackColor.withOpacity(0.5),
                            border: Border(
                              bottom: BorderSide(
                                color: installmentIndex <
                                        template.installments.length - 1
                                    ? Colors.white12
                                    : Colors.transparent,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Installment ${installment.installmentNumber}",
                                      style: AppTextStyle.mediumNormalText
                                          .copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.white,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: statusColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        statusLabel,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: statusColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                12.height,
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Total Amount",
                                            style: AppTextStyle.largeNormalText
                                                .copyWith(
                                              fontSize: 14,
                                              color: AppColors.white
                                                  .withOpacity(0.7),
                                            ),
                                          ),
                                          4.height,
                                          Text(
                                            "₹${installment.totalAmount}",
                                            style: AppTextStyle.mediumNormalText
                                                .copyWith(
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Remaining",
                                            style: AppTextStyle.largeNormalText
                                                .copyWith(
                                              fontSize: 14,
                                              color: AppColors.white
                                                  .withOpacity(0.7),
                                            ),
                                          ),
                                          4.height,
                                          Text(
                                            "₹${installment.amount}",
                                            style: AppTextStyle.mediumNormalText
                                                .copyWith(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: (status == "paid" ||
                                                      status ==
                                                          "partially_paid")
                                                  ? AppColors.parentBgColor
                                                  : AppColors.orangeColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Due Date",
                                            style: AppTextStyle.largeNormalText
                                                .copyWith(
                                              fontSize: 14,
                                              color: AppColors.white
                                                  .withOpacity(0.7),
                                            ),
                                          ),
                                          4.height,
                                          Text(
                                            DateTimeConversion
                                                .formatDateStringsWithIST(
                                                    installment.dueDate),
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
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
                                if (status == "paid" &&
                                    installment.paymentDate.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: Row(
                                      children: [
                                        Text(
                                          "Payment Date: ",
                                          style: AppTextStyle.largeNormalText
                                              .copyWith(
                                            fontSize: 14,
                                            color: AppColors.white
                                                .withOpacity(0.7),
                                          ),
                                        ),
                                        Text(
                                          DateTimeConversion
                                              .formatDateStringsWithIST(
                                                  installment.paymentDate),
                                          style: AppTextStyle.largeNormalText
                                              .copyWith(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                // Pay Now Button for unpaid installments
                                if (status != "paid")
                                  Padding(
                                    padding: const EdgeInsets.only(top: 16),
                                    child: InkWell(
                                      onTap: () {
                                        _handlePayNowClick(
                                            installment, template);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12),
                                        width: double.infinity,
                                        alignment: Alignment.center,
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              AppColors.parentBgColor,
                                              AppColors.parentBgColor
                                            ],
                                          ),
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(10)),
                                        ),
                                        child: Text(
                                          "Pay Now",
                                          style: AppTextStyle.largeNormalText
                                              .copyWith(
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
// ...existing code...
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
