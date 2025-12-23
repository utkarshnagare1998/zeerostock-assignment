// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/pagination/pagination_widget.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart'; // Add this import
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/certificate_controller.dart';
import '../widget/bottomsheet_widget.dart';
import '../../leave/widget/delete_confirmation_dialog.dart';

class CertificateScreen extends StatelessWidget with BackNavigationHandler {
  const CertificateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final CertificatesController controller =
        Get.find<CertificatesController>();
    final BottomNavBarController bottomNavController =
        Get.isRegistered<BottomNavBarController>()
            ? Get.find<BottomNavBarController>()
            : Get.put(BottomNavBarController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.getAllCertificates();
    });
    return PopScope(
      canPop: false, // Prevent default pop behavior
      onPopInvoked: (bool didPop) async {
        LoggerService.log(
            "=== CERTIFICATE SCREEN: PopScope onPopInvoked triggered, didPop: $didPop ===");
        if (didPop) {
          return; // Already popped, don't do anything
        }
        // Handle the back navigation
        bool shouldExit = await handleBackPress(context);
        LoggerService.log(
            "=== CERTIFICATE SCREEN: handleBackPress returned: $shouldExit ===");
        if (shouldExit && context.mounted) {
          // If we should exit, pop the current route
          Navigator.of(context).pop();
        }
      },
      child: SafeArea(
         bottom: true,
        top: false,
        child: Scaffold(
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
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Expanded(
                            child: RefreshIndicator.adaptive(
                              color: AppColors.parentBgColor,
                              backgroundColor: AppColors.cardBackgroundColor,
                              onRefresh: () async {
                                await controller.refreshData();
                              },
                              child: GetBuilder<CertificatesController>(
                                id: controller.certificatesListKey,
                                builder: (_) {
                                  final certificates =
                                      controller.allCertificateRequests;
                                  if (certificates == null ||
                                      certificates.isEmpty) {
                                    return ListView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      children: const [
                                        Center(
                                          child: SingleChildScrollView(
                                            child: DataNotFoundButtonWidget(
                                                title: "No certificates found",
                                                buttonActive: false),
                                          ),
                                        ),
                                      ],
                                    );
                                  }
                                  return PaginationWidget(
                                    totalRecords: controller.totalRequests,
                                    fetchData: (page, pageSize) =>
                                        controller.getAllCertificates(
                                            page: page, pageSize: pageSize),
                                    itemCount: controller
                                        .allCertificateRequests.length,
                                    noResultFound:
                                        const DataNotFoundButtonWidget(),
                                    shimmer: const Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.parentBgColor,
                                      ),
                                    ),
                                    itemBuilder: (context, index) {
                                      final certificate = certificates[index];
                                      final status =
                                          certificate.status?.toUpperCase() ??
                                              'N/A';
                                      return Card(
                                        color: AppColors.bottomBarBackColor,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        margin:
                                            const EdgeInsets.only(bottom: 12),
                                        child: Padding(
                                          padding: const EdgeInsets.all(12.0),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      certificate
                                                              .certificate?.name
                                                              .toString() ??
                                                          'Certificate Request',
                                                      style: AppTextStyle
                                                          .smallNormalText
                                                          .copyWith(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: AppColors.white,
                                                        fontSize: 16,
                                                      ),
                                                    ),
                                                  ),
                                                  if (certificate.status
                                                              ?.toLowerCase() ==
                                                          'pending' ||
                                                      certificate.status
                                                              ?.toLowerCase() ==
                                                          'rejected')
                                                    IconButton(
                                                      icon: const Icon(
                                                        Icons.delete_outline,
                                                        color:
                                                            AppColors.redColor,
                                                        size: 20,
                                                      ),
                                                      onPressed: () {
                                                        DeleteConfirmationDialog
                                                            .show(
                                                          context: context,
                                                          title:
                                                              "Delete Certificate",
                                                          message:
                                                              "Are you sure you want to delete this certificate request?",
                                                          onCancel: () {},
                                                          onConfirm: () {
                                                            controller
                                                                .deleteCertificate(
                                                              certificate.id ??
                                                                  '',
                                                            );
                                                          },
                                                        );
                                                      },
                                                      padding: EdgeInsets.zero,
                                                      constraints:
                                                          const BoxConstraints(),
                                                    ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Row(
                                                children: [
                                                  Text(
                                                    'Date Requested: ',
                                                    style: AppTextStyle
                                                        .smallNormalText
                                                        .copyWith(
                                                      color: AppColors.white
                                                          .withOpacity(0.7),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      DateTimeConversion
                                                          .formatDateTime(
                                                              certificate
                                                                  .requestedOn),
                                                      style: AppTextStyle
                                                          .smallNormalText
                                                          .copyWith(
                                                        color: AppColors.white,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Text(
                                                    'Status: ',
                                                    style: AppTextStyle
                                                        .smallNormalText
                                                        .copyWith(
                                                      color: AppColors.white
                                                          .withOpacity(0.7),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      status,
                                                      style: AppTextStyle
                                                          .smallNormalText
                                                          .copyWith(
                                                        color: getStatusColor(
                                                            status),
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              // Show payment status if available
                                              if (certificate
                                                          .certificatePayment !=
                                                      null &&
                                                  certificate.certificatePayment
                                                          ?.paymentStatus !=
                                                      null)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 4.0),
                                                  child: Row(
                                                    children: [
                                                      Text(
                                                        'Payment Status: ',
                                                        style: AppTextStyle
                                                            .smallNormalText
                                                            .copyWith(
                                                          color: AppColors.white
                                                              .withOpacity(0.7),
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Text(
                                                          certificate
                                                                  .certificatePayment
                                                                  ?.paymentStatus
                                                                  ?.toUpperCase() ??
                                                              'N/A',
                                                          style: AppTextStyle
                                                              .smallNormalText
                                                              .copyWith(
                                                            color: getPaymentStatusColor(
                                                                certificate
                                                                        .certificatePayment
                                                                        ?.paymentStatus ??
                                                                    ''),
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              if (certificate.actionTakenBy !=
                                                      null &&
                                                  (certificate.actionTakenBy
                                                              ?.username ??
                                                          '')
                                                      .trim()
                                                      .isNotEmpty)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 4.0),
                                                  child: Row(
                                                    children: [
                                                      Text(
                                                        'Approved By: ',
                                                        style: AppTextStyle
                                                            .smallNormalText
                                                            .copyWith(
                                                          color: AppColors.white
                                                              .withOpacity(0.7),
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Text(
                                                          certificate
                                                              .actionTakenBy!
                                                              .username!,
                                                          style: AppTextStyle
                                                              .smallNormalText
                                                              .copyWith(
                                                            color:
                                                                AppColors.white,
                                                          ),
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),

                                              if (certificate.status
                                                          ?.toLowerCase() ==
                                                      'approved' &&
                                                  certificate.validTill != null)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 4.0),
                                                  child: Row(
                                                    children: [
                                                      Text(
                                                        'Available Till: ',
                                                        style: AppTextStyle
                                                            .smallNormalText
                                                            .copyWith(
                                                          color: AppColors.white
                                                              .withOpacity(0.7),
                                                        ),
                                                      ),
                                                      Expanded(
                                                        child: Text(
                                                          DateTimeConversion
                                                              .formatDateTime(
                                                                  certificate
                                                                      .validTill),
                                                          style: AppTextStyle
                                                              .smallNormalText
                                                              .copyWith(
                                                            color:
                                                                AppColors.white,
                                                          ),
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              12.height,
                                              // Download buttons row
                                              // Updated download buttons row in CertificateScreen
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  // Certificate download button
                                                  GetBuilder<
                                                      CertificatesController>(
                                                    id: controller
                                                        .certificatesListKey,
                                                    builder: (_) {
                                                      if (certificate.status ==
                                                              "approved" &&
                                                          bottomNavController
                                                              .hasPermissionAction(
                                                                  'C',
                                                                  'download_certificate')) {
                                                        return controller
                                                                .isDownloading
                                                            ? Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  const SizedBox(
                                                                    width: 16,
                                                                    height: 16,
                                                                    child:
                                                                        CircularProgressIndicator(
                                                                      strokeWidth:
                                                                          2,
                                                                      color: AppColors
                                                                          .parentBgColor,
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                      width: 8),
                                                                  Text(
                                                                    'Downloading...',
                                                                    style: AppTextStyle
                                                                        .smallNormalText
                                                                        .copyWith(
                                                                      fontSize:
                                                                          14,
                                                                      color: AppColors
                                                                          .parentBgColor,
                                                                    ),
                                                                  ),
                                                                ],
                                                              )
                                                            : TextButton.icon(
                                                                onPressed: () {
                                                                  String
                                                                      clientId =
                                                                      GetStorage().read(LocalStorageKeyStrings
                                                                          .clientId
                                                                          .toString());
                                                                  LoggerService.log(
                                                                      "Download certificate button pressed for ID: ${certificate.id}");
                                                                  controller.downloadCertificate(
                                                                      certificate
                                                                              .id ??
                                                                          '',
                                                                      clientId);
                                                                },
                                                                icon:
                                                                    const Icon(
                                                                  Icons
                                                                      .download,
                                                                  color: AppColors
                                                                      .parentBgColor,
                                                                  size: 18,
                                                                ),
                                                                label: Text(
                                                                  'Download Certificate',
                                                                  style: AppTextStyle
                                                                      .smallNormalText
                                                                      .copyWith(
                                                                    fontSize:
                                                                        14,
                                                                    color: AppColors
                                                                        .parentBgColor,
                                                                  ),
                                                                ),
                                                              );
                                                      } else if (certificate
                                                              .status ==
                                                          "approved") {
                                                        // Show disabled certificate download button if no permission
                                                        return TextButton.icon(
                                                          onPressed: null,
                                                          icon: const Icon(
                                                            Icons.download,
                                                            color: AppColors
                                                                .textGreyColor,
                                                            size: 18,
                                                          ),
                                                          label: Text(
                                                            'Download Certificate',
                                                            style: AppTextStyle
                                                                .smallNormalText
                                                                .copyWith(
                                                              fontSize: 14,
                                                              color: AppColors
                                                                  .textGreyColor,
                                                            ),
                                                          ),
                                                        );
                                                      }
                                                      return const SizedBox
                                                          .shrink();
                                                    },
                                                  ),
                                                  // Payment receipt download button
                                                  if (certificate
                                                              .certificatePayment !=
                                                          null &&
                                                      certificate
                                                              .certificatePayment
                                                              ?.paymentStatus
                                                              ?.toLowerCase() ==
                                                          'paid')
                                                    GetBuilder<
                                                        CertificatesController>(
                                                      id: controller
                                                          .certificatesListKey,
                                                      builder: (_) {
                                                        return controller
                                                                .isDownloading
                                                            ? Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  const SizedBox(
                                                                    width: 16,
                                                                    height: 16,
                                                                    child:
                                                                        CircularProgressIndicator(
                                                                      strokeWidth:
                                                                          2,
                                                                      color: AppColors
                                                                          .parentBgColor,
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                      width: 8),
                                                                  Text(
                                                                    'Downloading...',
                                                                    style: AppTextStyle
                                                                        .smallNormalText
                                                                        .copyWith(
                                                                      fontSize:
                                                                          14,
                                                                      color: AppColors
                                                                          .parentBgColor,
                                                                    ),
                                                                  ),
                                                                ],
                                                              )
                                                            : TextButton.icon(
                                                                onPressed: () {
                                                                  LoggerService.log(
                                                                      "Download receipt button pressed - Certificate ID: ${certificate.id}, Payment ID: ${certificate.certificatePayment?.id}");
                                                                  controller
                                                                      .downloadPaymentReceipt(
                                                                    certificate
                                                                            .id ??
                                                                        '',
                                                                    certificate
                                                                            .certificatePayment
                                                                            ?.id ??
                                                                        '',
                                                                  );
                                                                },
                                                                icon:
                                                                    const Icon(
                                                                  Icons
                                                                      .download,
                                                                  color: AppColors
                                                                      .parentBgColor,
                                                                  size: 18,
                                                                ),
                                                                label: Text(
                                                                  'Receipt',
                                                                  style: AppTextStyle
                                                                      .smallNormalText
                                                                      .copyWith(
                                                                    fontSize:
                                                                        14,
                                                                    color: AppColors
                                                                        .parentBgColor,
                                                                  ),
                                                                ),
                                                              );
                                                      },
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
                    ),
                  ),
                ],
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: SingleChildScrollView(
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
                          GetBuilder<CertificatesController>(
                            id: controller.requestButtonKey,
                            builder: (_) {
                              if (bottomNavController.hasPermissionAction(
                                  'C', 'Request_Certificate')) {
                                return PrimaryElevatedButton(
                                  label: "Request",
                                  onPressed: () => {
                                    controller.getAllRequestCertificates(),
                                    CommonBottomSheet.show(
                                      body: const BottomsheetWidget(),
                                      constraints: BoxConstraints(
                                          maxWidth:
                                              MediaQuery.of(context).size.width,
                                          maxHeight: MediaQuery.of(context)
                                              .size
                                              .height),
                                    ),
                                  },
                                  buttonColor: AppColors.backgroundColor,
                                  borderRadius: 10,
                                );
                              } else {
                                return const PrimaryElevatedButton(
                                  label: "Request",
                                  onPressed: null,
                                  buttonColor: AppColors.textGreyColor,
                                  borderRadius: 10,
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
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

  // Helper method to get payment status color
  Color getPaymentStatusColor(String paymentStatus) {
    switch (paymentStatus.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      case 'refunded':
        return Colors.blue;
      default:
        return AppColors.white;
    }
  }
}
