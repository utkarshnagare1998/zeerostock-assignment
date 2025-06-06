import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_navigation_handler.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/navigation/route_manager.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/widgets/bottomSheet/common_bottom_sheet.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/mic/payment_provider_utility.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../certificates/model/payment_provider_model.dart';
import '../controller/fees_details_controller.dart';
import 'package:go_router/go_router.dart';

import '../model/admission_seation_model.dart';
import '../model/fees_details_model.dart';

class FeesDetailsScreen extends StatefulWidget{
  const FeesDetailsScreen({super.key});

  @override
  State<FeesDetailsScreen> createState() => _FeesDetailsScreenState();
}

class _FeesDetailsScreenState extends State<FeesDetailsScreen>
    with WidgetsBindingObserver,  BackNavigationHandler {
  final FeesDetailsController controller = Get.find();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
                        "Total Fees",
                        style: AppTextStyle.mediumHeader.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                        ),
                      ),
                      Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            InkWell(
                              onTap: () {
                                LocalStorageKeyStrings.appNavKey.currentContext
                                    ?.push(
                                  AppRouter.feesPaymentScreen,
                                );
                              },
                              child: Row(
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
                          final template = controller.feesTemplates.isNotEmpty
                              ? controller.feesTemplates.first
                              : null;
      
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
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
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
                const Padding(
                  padding: EdgeInsets.only(left: 20.0, bottom: 20),
                  child: FooterWidget(
                    getStart: false,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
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
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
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
      
                      if (controller.academicSessions.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            "No academic sessions available",
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: AppColors.white,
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
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: DropdownButton<SessionData>(
                                value: controller.selectedAcademicSession,
                                dropdownColor: AppColors.bottomBarBackColor,
                                underline: Container(),
                                icon: const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: AppColors.white,
                                ),
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.white,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                onChanged: (SessionData? newValue) {
                                  controller.changeAcademicSession(newValue);
                                },
                                items: controller.academicSessions
                                    .map<DropdownMenuItem<SessionData>>(
                                        (SessionData session) {
                                  return DropdownMenuItem<SessionData>(
                                    value: session,
                                    child: Row(
                                      children: [
                                        session.isCurrent == true
                                            ? Container(
                                                width: 8,
                                                height: 8,
                                                margin: const EdgeInsets.only(
                                                    right: 6),
                                                decoration: const BoxDecoration(
                                                  color: AppColors.parentBgColor,
                                                  shape: BoxShape.circle,
                                                ),
                                              )
                                            : const SizedBox(width: 14),
                                        Text(
                                          session.session ?? "Unknown Session",
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColors.white,
                                            fontWeight: session.id ==
                                                    controller
                                                        .selectedAcademicSession
                                                        ?.id
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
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
              "₹${controller.feesDetailsResponse?.totalRemainingAmount ?? 0}",
              style: AppTextStyle.largeNormalText.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.parentBgColor,
              ),
            ),
          ],
        ),
        24.height,
        Row(
          children: [
            _buildSummaryItem(
              AppStrings.totalText,
              "₹${controller.feesDetailsResponse?.totalInstallmentAmount ?? 0}",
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
              "₹${controller.feesDetailsResponse?.totalPaidAmount ?? 0}",
              AppColors.parentBgColor,
              flex: 1,
            ),
          ],
        ),
      ],
    ),
  );
}

// Helper method to build summary items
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

// Expandable Fee Template Card
// Updated Expandable Fee Template Card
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
                    if (template != null)
                      InkWell(
                        onTap: () {
                          if (template.id != null) {
                            LocalStorageKeyStrings.appNavKey.currentContext
                                ?.push(
                              AppRouter.feesDetailsComponentsScreen,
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
                          alignment: Alignment.center,
                          padding: EdgeInsets.only(top: 10),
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
                                "View Fee Components",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 16,
                                  color: AppColors.parentBgColor,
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
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                      switch (installment.status) {
                        case "Paid":
                          statusColor = AppColors.parentBgColor;
                          break;
                        case "Pending":
                          statusColor = AppColors.orangeColor;
                          break;
                        case "Overdue":
                          statusColor = AppColors.redColor;
                          break;
                        default:
                          statusColor = AppColors.greyTextColor;
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 1),
                        decoration: BoxDecoration(
                          color: AppColors.bottomBarBackColor.withOpacity(0.5),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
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
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          installment.status,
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
                                  Row(children: [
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
                                              color:
                                                  installment.status == "Paid"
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
                                            installment.dueDate,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: installment.status ==
                                                      "Overdue"
                                                  ? AppColors.redColor
                                                  : AppColors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ]),
                                  if (installment.status == "Paid" &&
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
                                            installment.paymentDate,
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
                                ],
                              ),
                            ),
                            if (installment.status != "Paid")
                              Padding(
                                padding: const EdgeInsets.only(
                                    bottom: 12, left: 16, right: 16),
                                child: InkWell(
                                  onTap: () {
                                    // CommonBottomSheet.show(
                                    //   body: PaymentProviderBottomSheet(
                                    //     controller: controller,
                                    //       onPayTap: (selectedProvider) {
                                    //     final admissionId = GetStorage().read(
                                    //             LocalStorageKeyStrings
                                    //                 .admissionId) ??
                                    //         "";
                                    //     final clientId = controller
                                    //             .feesDetailsResponse
                                    //             ?.feesDetails
                                    //             ?.firstWhere(
                                    //                 (detail) =>
                                    //                     detail.id ==
                                    //                     template.id,
                                    //                 orElse: () => FeesDetail())
                                    //             .clientId ??
                                    //         "";
                                    //     final academicSessionId = controller
                                    //             .selectedAcademicSession?.id
                                    //             .toString() ??
                                    //         "";
                                    //     final userId = GetStorage().read(
                                    //         LocalStorageKeyStrings
                                    //             .loggedInUserId);
                                    //     final amount = int.parse(
                                    //         installment.amount.split('.')[0]);
                                    //     final providerId =
                                    //         selectedProvider.id?.toString() ??
                                    //             "";
                                    //             final providerName =
                                    //         selectedProvider.providerName?.toString() ??
                                    //             "";

                                    //     // 🔍 PRINT ALL VALUES
                                    //     print(
                                    //         '📦 installmentId: ${installment.id}');
                                    //     print(
                                    //         '📦 feesDetailsId: ${template.id}');
                                    //     print(
                                    //         '📦 templateId: ${template.templeteId}');
                                    //     print('📦 admissionId: $admissionId');
                                    //     print('📦 clientId: $clientId');
                                    //     print(
                                    //         '📦 academicSessionId: $academicSessionId');
                                    //     print('📦 userId: $userId');
                                    //     print('📦 amount: $amount');
                                    //     print('📦 providerId: $providerId');

                                    //     // controller.payInstallment(
                                    //     //   installment.id,
                                    //     //   template.id,
                                    //     //   template.templeteId,
                                    //     //   admissionId,
                                    //     //   clientId,
                                    //     //   academicSessionId,
                                    //     //   userId,
                                    //     //   amount,
                                    //     //   providerId,
                                    //     // );
                                    //     controller.payInstallment(
                                    //       installment.id,
                                    //       template.id,
                                    //       admissionId,
                                    //       template.templeteId,
                                    //       clientId,
                                    //       academicSessionId,
                                    //       userId,
                                    //       amount,
                                    //       providerId,
                                    //       providerName
                                    //     );
                                    //   }),
                                    // );
                                    // if (installment.status != "Paid")
                                    //   Padding(
                                    //     padding: const EdgeInsets.only(
                                    //         bottom: 12, left: 16, right: 16),
                                    //     child: InkWell(
                                    //       onTap: () async {
                                    //         final PaymentProviderResult?
                                    //             result =
                                    //             await PaymentProviderUtils
                                    //                 .selectProvider(
                                    //           context: context,
                                    //           title: "Choose Payment Method",
                                    //           buttonText: "Continue Payment",
                                    //           hintText:
                                    //               "Select your preferred payment provider",
                                    //         );

                                    //         // Handle the result
                                    //         if (result != null) {
                                    //           final String providerId =
                                    //               result.providerId;
                                    //           final String providerName =
                                    //               result.providerName;
                                    //           final Datum providerData =
                                    //               result.providerData;

                                    //           final admissionId = GetStorage()
                                    //                   .read(
                                    //                       LocalStorageKeyStrings
                                    //                           .admissionId) ??
                                    //               "";
                                    //           final clientId = controller
                                    //                   .feesDetailsResponse
                                    //                   ?.feesDetails
                                    //                   ?.firstWhere(
                                    //                       (detail) =>
                                    //                           detail.id ==
                                    //                           template.id,
                                    //                       orElse: () =>
                                    //                           FeesDetail())
                                    //                   .clientId ??
                                    //               "";
                                    //           final academicSessionId = controller
                                    //                   .selectedAcademicSession
                                    //                   ?.id
                                    //                   .toString() ??
                                    //               "";
                                    //           final userId = GetStorage().read(
                                    //               LocalStorageKeyStrings
                                    //                   .loggedInUserId);
                                    //           final amount = int.parse(
                                    //               installment.amount
                                    //                   .split('.')[0]);

                                    //           // Now use these values for payment
                                    //           controller.payInstallment(
                                    //             installment.id,
                                    //             template.id,
                                    //             admissionId,
                                    //             template.templeteId,
                                    //             clientId,
                                    //             academicSessionId,
                                    //             userId,
                                    //             amount,
                                    //             providerId, // ✅ Clean provider ID
                                    //             providerName, // ✅ Clean provider name
                                    //           );
                                    //         }
                                    //       },
                                    //       child: Container(
                                    //         padding: const EdgeInsets.symmetric(
                                    //             vertical: 12),
                                    //         width: double.infinity,
                                    //         alignment: Alignment.center,
                                    //         decoration: const BoxDecoration(
                                    //             gradient: LinearGradient(
                                    //               colors: [
                                    //                 AppColors.parentBgColor,
                                    //                 AppColors.parentBgColor
                                    //               ],
                                    //             ),
                                    //             borderRadius: BorderRadius.all(
                                    //                 Radius.circular(10))),
                                    //         child: Text(
                                    //           "Pay Now",
                                    //           style: AppTextStyle
                                    //               .largeNormalText
                                    //               .copyWith(
                                    //             fontSize: 14,
                                    //             fontWeight: FontWeight.w600,
                                    //             color: AppColors.white,
                                    //           ),
                                    //         ),
                                    //       ),
                                    //     ),
                                    //   );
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
                                            Radius.circular(10))),
                                    child: Text(
                                      "Pay Now",
                                      style:
                                          AppTextStyle.largeNormalText.copyWith(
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

Widget _buildTemplateDetailItem(String label, String amount, Color valueColor) {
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

class PaymentProviderBottomSheet extends StatelessWidget {
  final Function(Datum selectedProvider) onPayTap;
  final FeesDetailsController controller; // Pass the controller

  const PaymentProviderBottomSheet({
    Key? key,
    required this.onPayTap,
    required this.controller, // Accept controller
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: GetBuilder<FeesDetailsController>(
        id: controller.paymentProvidersKey,
        builder: (_) {
          return Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                10.height,
                Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                  Text(
                    'Select Payment Provider',
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ]),
                20.height,
                controller.isLoadingPaymentProviders
                    ? const CircularProgressIndicator()
                    : Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.parentBgColor),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<Datum>(
                            isExpanded: true,
                            hint: Text(
                              'Select payment provider',
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            value: controller.selectedPaymentProvider,
                            dropdownColor: AppColors.backgroundColor,
                            icon: const Icon(Icons.arrow_drop_down,
                                color: AppColors.white),
                            items: controller.paymentProviders
                                .map<DropdownMenuItem<Datum>>((Datum provider) {
                              return DropdownMenuItem<Datum>(
                                value: provider,
                                child: Text(
                                  provider.providerName ?? 'Unknown Provider',
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: AppColors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (Datum? newValue) {
                              controller.setSelectedPaymentProvider(newValue);
                            },
                          ),
                        ),
                      ),
                20.height,
                ElevatedButton(
                  onPressed: () {
                    if (controller.selectedPaymentProvider != null) {
                      Navigator.pop(context); // Close BottomSheet
                      onPayTap(controller
                          .selectedPaymentProvider!); // Send the selected provider
                    } else {
                      ToastServices.error(
                        "Error",
                        "Please select a payment provider",
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.parentBgColor,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 12),
                  ),
                  child: Text(
                    "Proceed to Pay",
                    style: AppTextStyle.largeNormalText.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                20.height,
              ],
            ),
          );
        },
      ),
    );
  }
}
