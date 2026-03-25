// ignore_for_file: deprecated_member_use

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/extension/sized_box_extension.dart';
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
import 'package:go_router/go_router.dart';
import '../model/get_academic_session_model.dart';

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
    if (!controller.hasLoadedData) {
      controller.refreshData();
    } else {
      controller.fetchPendingFees();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _onRefresh() async {
    controller.refreshData();
    controller.fetchPendingFees();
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
                            if (controller.academicSessionsData.isNotEmpty && controller.academicSessionsData.length > 1)
                              DropdownButtonHideUnderline(
                                child: DropdownButton2<Datum>(
                                  isExpanded: false,
                                  items: controller.academicSessionsData
                                      .map((Datum item) =>
                                          DropdownMenuItem<Datum>(
                                            value: item,
                                            child: Text(
                                              item.academicSessions.session,
                                              style: AppTextStyle.mediumHeader
                                                  .copyWith(
                                                fontSize: 14,
                                                color: AppColors.white,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ))
                                      .toList(),
                                  value: controller.selectedSessionDatum,
                                  onChanged: (Datum? value) {
                                    if (value != null) {
                                      final session =
                                          controller.academicSessions
                                              .firstWhereOrNull((e) =>
                                                  e.id ==
                                                  value.academicSessions.id);
                                      controller.changeAcademicSession(session);
                                    }
                                  },
                                  buttonStyleData: ButtonStyleData(
                                    height: 40,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: AppColors.bottomBarBackColor,
                                    ),
                                  ),
                                  iconStyleData: const IconStyleData(
                                    icon: Icon(
                                      Icons.keyboard_arrow_down,
                                      color: AppColors.white,
                                    ),
                                    iconSize: 20,
                                  ),
                                  dropdownStyleData: DropdownStyleData(
                                    maxHeight: 200,
                                    offset: const Offset(0, -5),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: AppColors.cardBackgroundColor,
                                    ),
                                    elevation: 8,
                                    scrollbarTheme: ScrollbarThemeData(
                                      radius: const Radius.circular(40),
                                      thickness: MaterialStateProperty.all(6),
                                      thumbVisibility:
                                          MaterialStateProperty.all(true),
                                    ),
                                  ),
                                  menuItemStyleData: const MenuItemStyleData(
                                    height: 40,
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 12),
                                  ),
                                ),
                              )
                            else if (controller.academicSessionsData.isEmpty)
                              Text(
                                "No session available",
                                style: AppTextStyle.mediumHeader.copyWith(
                                  fontSize: 14,
                                  color: AppColors.white,
                                ),
                              )
                            else
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColors.bottomBarBackColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                child: Text(
                                  controller.selectedSessionDatum
                                          ?.academicSessions.session ??
                                      "",
                                  style: AppTextStyle.mediumHeader.copyWith(
                                    fontSize: 14,
                                    color: AppColors.white,
                                  ),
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
                align: CrossAxisAlignment.end,
                flex: 1,
              ),
            ],
          ),
          20.height,
          GetBuilder<FeesDetailsController>(
            id: FeesDetailsController.pendingFeesId,
            builder: (controller) {
              final pendingFees =
                  controller.admissionPendingFeesModel?.pendingFees ?? [];
              if (pendingFees.isEmpty && !controller.isLoadingPendingFees) {
                return const SizedBox.shrink();
              }
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Due Amount',
                    style: AppTextStyle.largeNormalText.copyWith(
                      fontSize: 14,
                      color: AppColors.white,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _showPendingFeesDialog(context),
                    child: Text(
                      "View",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.parentBgColor,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _showPendingFeesDialog(BuildContext context) {
    controller.fetchPendingFees();

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: AppColors.backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Pending Fees",
                      style: AppTextStyle.largeHeader.copyWith(
                        fontSize: 18,
                        color: AppColors.white,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                16.height,
                GetBuilder<FeesDetailsController>(
                  id: FeesDetailsController.pendingFeesId,
                  builder: (controller) {
                    if (controller.isLoadingPendingFees) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: CircularProgressIndicator(
                            color: AppColors.parentBgColor,
                          ),
                        ),
                      );
                    }

                    final pendingFees =
                        controller.admissionPendingFeesModel?.pendingFees ?? [];

                    if (pendingFees.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Text(
                            "No pending fees found",
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.white.withOpacity(0.7),
                            ),
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      itemCount: pendingFees.length,
                      itemBuilder: (context, index) {
                        final fee = pendingFees[index];
                        return InkWell(
                          onTap: () {
                            context.push(
                              AppRoutes.pendingFeesScreen,
                              extra: {
                                'sessionId': fee.academicSessionId,
                                'sessionName': fee.academicSession,
                              },
                            ).then((value) {
                              controller.refreshData();
                            });
                            LocalStorageKeyStrings.appNavKey.currentContext!
                                .pop();
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackgroundColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.white.withOpacity(0.1),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Session",
                                      style:
                                          AppTextStyle.smallNormalText.copyWith(
                                        color: AppColors.white.withOpacity(0.6),
                                      ),
                                    ),
                                    4.height,
                                    Text(
                                      fee.academicSession,
                                      style: AppTextStyle.mediumNormalText
                                          .copyWith(
                                        color: AppColors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      "Amount",
                                      style:
                                          AppTextStyle.smallNormalText.copyWith(
                                        color: AppColors.white.withOpacity(0.6),
                                      ),
                                    ),
                                    4.height,
                                    Text(
                                      "₹${fee.pendingAmount}",
                                      style: AppTextStyle.mediumNormalText
                                          .copyWith(
                                        color: AppColors.orangeColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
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
                              const SizedBox(width: 8),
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
                        final status = installment.status.toLowerCase() ;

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
                            statusLabel = installment.status ;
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
                                                .formatBackendDateWithIST(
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
