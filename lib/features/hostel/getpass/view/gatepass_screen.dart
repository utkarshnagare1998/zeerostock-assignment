// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/networks/toast_services/toast_services.dart';
import '../../../../utils/pagination/pagination_widget.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../../utils/widgets/custom_drawer_widget.dart';
import '../../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../../utils/widgets/footer_widget.dart';
import '../../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../../../utils/widgets/user_header_widget.dart';
import '../../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/getpass_controller.dart';
import 'package:go_router/go_router.dart';

import '../widgets/getepass_card_widget.dart';
import '../../../payement_gateway/widget/payment_bottom_sheet.dart';
import 'gatepass_workflow_screen.dart';

class GatepassScreen extends StatelessWidget with BackNavigationHandler {
  String templeteType;

  GatepassScreen({super.key, required this.templeteType});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final GatepassController controller = Get.find<GatepassController>();
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getAllGatepasses();
    });

    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        LoggerService.log(
            "=== GATEPASS SCREEN: PopScope onPopInvoked triggered, didPop: $didPop ===");

        if (didPop) {
          return;
        }

        bool shouldExit = await handleBackPress(context);
        LoggerService.log(
            "=== GATEPASS SCREEN: handleBackPress returned: $shouldExit ===");

        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        key: scaffoldKey,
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
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.only(left: 20.0, right: 20.0, top: 5),
                    child: Column(
                      children: [
                        Expanded(
                          child: RefreshIndicator.adaptive(
                            color: AppColors.parentBgColor,
                            backgroundColor: AppColors.cardBackgroundColor,
                            onRefresh: () async {
                              await controller.refreshData();
                            },
                            child: GetBuilder<GatepassController>(
                              id: controller.gatepassListKey,
                              builder: (_) {
                                if (controller.isLoading) {
                                  return const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.parentBgColor,
                                    ),
                                  );
                                }

                                // ✅ IMPROVED: Better pagination handling
                                return PaginationWidget(
                                  totalRecords: controller.totalRecords,
                                  itemCount: controller.gatepassList.length,
                                  pageSize: controller.pageSize,
                                  fetchData: controller.fetchMoreGatepasses,
                                  noResultFound: const SingleChildScrollView(
                                    child: DataNotFoundButtonWidget(
                                      title: "No gatepasses found",
                                      buttonActive: false,
                                    ),
                                  ),
                                  shimmer: Center(
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      child: const CircularProgressIndicator(
                                        color: AppColors.parentBgColor,
                                      ),
                                    ),
                                  ),
                                  itemBuilder: (context, index) {
                                    final gatepass =
                                        controller.gatepassList[index];
                                    final paymentStatus = gatepass
                                            .hostelPayment?.paymentStatus
                                            ?.toString() ??
                                        '';
                                    final gatepassId = gatepass.gatepassId ?? '';
                                    final statusLower =
                                        gatepass.status?.toLowerCase() ?? '';
                                    final canModify = statusLower == 'pending' &&
                                        gatepass.returnedDate == null;

                                    return Container(
                                      key: ValueKey(
                                          'gatepass_${gatepass.gatepassId}_$index'),
                                      child: GetBuilder<GatepassController>(
                                       id: controller.gatepassListKey,
                                        builder: (controller) {
                                          final cachedApprovals = gatepassId.isNotEmpty 
                                            ? controller.getCachedApprovals(gatepassId) 
                                            : null;
                                          return GatepassCardWidget(
                                            onTap: () {
                                              if (gatepassId.isNotEmpty) {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        GatepassWorkflowScreen(
                                                          gatepassId: gatepassId,
                                                          userName: "${gatepass.gatepassUser?.firstName ?? ''} ${gatepass.gatepassUser?.lastName ?? ''}".trim(),
                                                          reason: gatepass.reason,
                                                        ),
                                                  ),
                                                );
                                              }
                                            },
                                              gatepassId: gatepass.gatepassId,
                                              reason: gatepass.reason,
                                              startDate:
                                                  gatepass.startDate.toString(),
                                              returnDate:
                                                  gatepass.returnDate.toString(),
                                              returnedDate:
                                                  gatepass.returnedDate.toString(),
                                              status: gatepass.status.toString(),
                                              fineAmount: gatepass.fineAmount,
                                              firstName: gatepass
                                                      .gatepassUser?.firstName
                                                      .toString() ??
                                                  '',
                                              lastName: gatepass
                                                  .gatepassUser?.lastName
                                                  .toString(),
                                              approvals: cachedApprovals,
                                              paidStatus: gatepass
                                                      .hostelPayment?.paymentStatus ??
                                                  '',
                                              fineCancelReason:
                                                  gatepass.fineCancelReason?.toString(),
                                              onEdit: canModify &&
                                                      gatepass.gatepassId != null
                                                  ? () {
                                                      LocalStorageKeyStrings
                                                          .appNavKey
                                                          .currentContext
                                                          ?.push(
                                                      AppRoutes.crateGatePassScreen,
                                                        extra: gatepass,
                                                      );
                                                    }
                                                  : null,
                                              onDelete: canModify &&
                                                      gatepass.gatepassId != null
                                                  ? () {
                                                      showDialog(
                                                        context: context,
                                                        builder: (dialogContext) {
                                                          return AlertDialog(
                                                          backgroundColor:
                                                              AppColors
                                                                .bottomBarBackColor,
                                                            shape:
                                                                RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                    .circular(16),
                                                            ),
                                                            title: Text(
                                                              'Delete Gatepass',
                                                              style: AppTextStyle
                                                                  .mediumHeader
                                                                  .copyWith(
                                                              color:
                                                                  AppColors.white,
                                                                fontSize: 18,
                                                              ),
                                                            ),
                                                            content: Text(
                                                              'Are you sure you want to delete this gatepass?',
                                                              style: AppTextStyle
                                                                  .smallNormalText
                                                                  .copyWith(
                                                                color: AppColors
                                                                    .white
                                                                    .withOpacity(
                                                                        0.8),
                                                                fontSize: 14,
                                                              ),
                                                            ),
                                                            actions: [
                                                              TextButton(
                                                                onPressed: () =>
                                                                    Navigator.of(
                                                                            dialogContext)
                                                                        .pop(),
                                                                child: const Text(
                                                                  'Cancel',
                                                                  style: TextStyle(
                                                                    color: AppColors
                                                                        .textGreyColor,
                                                                  ),
                                                                ),
                                                              ),
                                                              TextButton(
                                                                onPressed: () {
                                                                  Navigator.of(
                                                                          dialogContext)
                                                                      .pop();
                                                                  controller
                                                                      .deleteGatepass(
                                                                          gatepass
                                                                              .gatepassId!);
                                                                },
                                                                child: const Text(
                                                                  'Delete',
                                                                  style: TextStyle(
                                                                      color: AppColors
                                                                          .redColorDark),
                                                                ),
                                                              ),
                                                           
                                                            ],
                                                          );
                                                        },
                                                      );
                                                    }
                                                  : null,
                                              onDownload: () {
                                                final paymentId = gatepass
                                                        .hostelPayment?.id
                                                        ?.toString() ??
                                                    '';
                                              final gatepassId =
                                                  gatepass.gatepassId.toString();
                                              final clientId = GetStorage().read(
                                                  LocalStorageKeyStrings.clientId);
                                                controller.downloadReceipt(
                                                    paymentId: paymentId,
                                                    clientId: clientId,
                                                    gatepassId: gatepassId);
                                              },
                                              onPay: () {
                                                // Open payment bottom sheet for gatepass fine
                                                PaymentBottomSheet.show(
                                                  context: context,
                                                clientId: gatepass.clientId ?? '',
                                                templateId: '', // not used for gatepass
                                                feesDetailsId: '', // not used for gatepass
                                                installmentId: '', // not used for gatepass
                                                academicSessionId: '', // not used for gatepass
                                                amount: (gatepass.fineAmount ?? 0).toDouble(),
                                                referenceId: gatepass.gatepassId ?? '',
                                                userId: controller.gatepassResponse?.userId ?? '',
                                                receivedBy: controller.gatepassResponse?.userId ?? '',
                                                  returnUrl: '',
                                                  installment: null,
                                                  template: null,

                                                  type: 'hostel',
                                                requestedBy: controller.gatepassResponse?.userId ?? '',
                                                  subtype: 'gatepass',
                                                  paymentMode: 'upi',
                                                ).then((_) {
                                                  controller.refreshData();
                                                });
                                              },
                                          );
                                        },
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        )
                      ],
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
                  20.height,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GetBuilder<GatepassController>(
                        id: controller.createButtonKey,
                        builder: (_) {
                          // Check if user has permission to create gatepass
                          // Using GR (Gatepass Requests) permission code with create action
                          final bool canCreateGatepass = bottomNavController
                              .hasPermissionAction('GR', 'create');
                          return PrimaryElevatedButton(
                            label: "Create Gatepass",
                            onPressed: canCreateGatepass
                                ? () => {
                                      LocalStorageKeyStrings
                                          .appNavKey.currentContext
                                          ?.push(AppRoutes.crateGatePassScreen)
                                    }
                                : null, // Disabled if no permission
                            buttonColor: canCreateGatepass
                                ? AppColors.backgroundColor
                                : AppColors.textGreyColor.withOpacity(0.5),
                            fontSize: 16,
                            borderRadius: 20,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to get status color
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return AppColors.white;
    }
  }
}
