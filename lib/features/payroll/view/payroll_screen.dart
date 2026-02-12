import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/bottom_nav_bar/bottom_navigation_handler.dart';
import 'package:office_book_app/features/payroll/controller/payroll_controller.dart';
import 'package:office_book_app/features/payroll/widgets/payroll_card_widget.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/pagination/pagination_widget.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/custom_drawer_widget.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import 'package:office_book_app/utils/widgets/footer_widget.dart';
import 'package:office_book_app/utils/widgets/user_header_widget.dart';

class PayRollScreen extends StatelessWidget with BackNavigationHandler {
  const PayRollScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.find<PayrollController>();

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final shouldExit = await handleBackPress(context);
        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: AppColors.backgroundColor,
        drawer: const CustomDrawer(),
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
                  child: GetBuilder<PayrollController>(
                    id: PayrollController.payrollListKey,
                    builder: (_) => _buildContent(controller),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 20, bottom: 20),
                  child: FooterWidget(getStart: false),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  UserHeaderWidget(
                    scaffoldKey: scaffoldKey,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(PayrollController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          20.height,
          Text(
            'Payroll',
            style: AppTextStyle.largeHeader.copyWith(
              color: AppColors.white,
              fontSize: 18,
            ),
          ),
          6.height,
          Text(
            'Access your monthly payslips, view details, and download them for your records.',
            style: AppTextStyle.smallNormalText.copyWith(
              color: AppColors.textGreyColor,
            ),
          ),
          16.height,
          Expanded(
            child: controller.isLoading && controller.payslips.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.parentBgColor,
                    ),
                  )
                : controller.payslips.isEmpty
                    ? const Center(
                        child: SingleChildScrollView(
                          child: DataNotFoundButtonWidget(
                            title: 'No payslips found',
                            buttonActive: false,
                          ),
                        ),
                      )
                    : RefreshIndicator.adaptive(
                        color: AppColors.parentBgColor,
                        onRefresh: () => controller.fetchPayslips(page: 1),
                        child: PaginationWidget(
                          totalRecords: controller.totalRecords,
                          itemCount: controller.payslips.length,
                          fetchData: (page, pageSize) =>
                              controller.fetchPayslips(
                            page: page,
                            pageSize: pageSize,
                          ),
                          pageSize: controller.pageSize,
                          shimmer: const PayrollCardShimmer(),
                          noResultFound: const DataNotFoundButtonWidget(
                            title: 'No payslips found',
                            buttonActive: false,
                          ),
                          separatorBuilder: (_, __) => 16.toHeight(),
                          itemBuilder: (context, index) {
                            final payslip = controller.payslips[index];
                            final identifier =
                                controller.identifierFor(payslip);
                            return PayrollCardWidget(
                              key: ValueKey(identifier),
                              details: [
                                PayrollDetailItem(
                                  title: 'Month',
                                  value: controller.formatMonth(payslip),
                                ),
                                PayrollDetailItem(
                                  title: 'Payslip Number',
                                  value: payslip.payslipNumber ?? '-',
                                ),
                                PayrollDetailItem(
                                    title: 'Payment Date',
                                    value: DateTimeConversion.formatDateString(
                                        payslip.paymentDate.toString())),
                                PayrollDetailItem(
                                  title: 'Gross Pay',
                                  value: controller
                                      .formatCurrency(payslip.grossEarnings),
                                  valueColor: AppColors.blueColor,
                                ),
                                PayrollDetailItem(
                                  title: 'Deduction',
                                  value: controller.formatCurrency(
                                    payslip.totalDeductions,
                                  ),
                                  valueColor: AppColors.redColor,
                                ),
                                PayrollDetailItem(
                                  title: 'Net Pay',
                                  value: controller.formatCurrency(
                                    payslip.netPay,
                                  ),
                                  valueColor: AppColors.greenColor,
                                ),
                              ],
                              statusLabel:
                                  controller.formatStatus(payslip.status),
                              statusColor:
                                  controller.getStatusColor(payslip.status),
                              isViewing: controller.isViewing(identifier),
                              isDownloading:
                                  controller.isDownloading(identifier),
                              onView: () => controller.viewPayslip(payslip),
                              onDownload: () =>
                                  controller.downloadPayslip(payslip),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
