import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/mic/dailog_box_helper.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../controller/library_controller.dart';
import '../../model/issued_book_model.dart';
import '../../widget/issued_book_card_widget.dart';
import '../../widget/library_shimmer_loader.dart';
import '../../../payement_gateway/widget/payment_bottom_sheet.dart';

class IssuedBooksTabWidget extends StatelessWidget {
  final LibraryController controller;

  const IssuedBooksTabWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();

    // Check permissions for book actions
    final bool canReturnBooks =
        bottomNavController.hasPermissionAction('IB', 'issue_book') ||
        bottomNavController.hasPermissionAction('BK', 'issue_book') ||
        bottomNavController.hasPermissionAction('BK', 'update');
    // final bool canProcessPayments =
    //     bottomNavController.hasPermissionAction('FDS', 'Add Payment') ||
    bottomNavController.hasPermissionAction('FDS', 'Get Payment');

    return GetBuilder<LibraryController>(
      id: LibraryController.libraryShimmerKey,
      builder: (_) {
        return RefreshIndicator.adaptive(
          color: AppColors.parentBgColor,
          backgroundColor: AppColors.cardBackgroundColor,
          onRefresh: () async {
            if (controller.searchQuery.isNotEmpty) {
              await controller.searchIssuedBooks(controller.searchQuery);
            } else {
              await controller.getAllIshuBooks();
            }
          },
          child: controller.isLoading
              ? const LibraryShimmerLoader()
              : (controller.issuedBooks.isEmpty
                  ? LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: const Center(
                              child: DataNotFoundButtonWidget(
                                title: "No Issued Books found",
                                buttonActive: false,
                              ),
                            ),
                          ),
                        );
                      },
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: controller.issuedBooks.length,
                      itemBuilder: (context, index) {
                        final allotment = controller.issuedBooks[index];
                        final isOverdue = controller.isBookOverdue(allotment);
              // final fineAmount = controller.calculateFine(allotment);
                        final isPaid =
                            allotment.payment?.paymentStatus?.toLowerCase() == 'paid';
                        final isReturned = allotment.returnedDate != null;

// Only show Pay Fine if returnedDate is not null
                        final showPayFineButton = isReturned;

                        return IssuedBookCard(
                          onDownload: () {
                  controller.downloadPaymentRecipt(controller.issuedBooks[index].payment!.id.toString(), controller?.issuedBooks[index].allotmentId.toString() ?? "");
                          },
                          allotmentId: allotment.allotmentId ?? '',
                fineCancelReason:allotment.fineCancelReason,
                          bookId: allotment.bookId ?? '',
                          userId: allotment.userId ?? '',
                          bookName: allotment.books?.bookName ?? 'Unknown Book',
                          isbn: allotment.books?.isbn ?? 'N/A',
                          userName: allotment.user?.name ?? 'Unknown User',
                          issuedDate: allotment.issuedDate,
                          returnDate: allotment.returnDate,
                          returnedDate: allotment.returnedDate,
                          isReturned: allotment.isReturned ?? false,
                          fineAmount: allotment.fineAmount ?? 0,
                          isOverdue: isOverdue,
                          paidStatus: isPaid,
                payButtonText: showPayFineButton
                    ? (isPaid ? 'Paid Fine' : 'Pay Fine')
                    : null,
                          isPayButtonDisabled: isPaid,
                          payButtonColor: isPaid ? Colors.grey : AppColors.redColorDark,
                          onTap: () {
                  _showIssuedBookDetailsDialog(
                      context, allotment, canReturnBooks);
                },
                onPayFine: showPayFineButton && !isPaid
                    ? () {
                        _showLibraryPaymentBottomSheet(context, allotment);
                      }
                    : null, // Hides Pay Fine button in UI if null
                        );
                      },
                    )),
        );
      },
    );
  }

  void _showIssuedBookDetailsDialog(
      BuildContext context, book allotment, bool canReturnBooks) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.bottomBarBackColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.parentBgColor.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.parentBgColor,
                      width: 1,
                    ),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.book,
                          color: AppColors.parentBgColor, size: 28),
                      15.width,
                      Expanded(
                        child: Text(
                          overflow: TextOverflow.ellipsis,
                          allotment.books?.bookName ?? 'Issued Book Details',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                20.height,
                Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.parentBgColor,
                        width: 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        children: [
                          _buildDetailRow(
                              'ISBN', allotment.books?.isbn ?? '---'),
                          _buildDetailRow(
                            'User',
                            allotment.user?.name ?? 'Unknown User',
                          ),
                          _buildDetailRow(
                              'Issued Date', DateTimeConversion.formatDateTime(allotment.issuedDate)),
                          _buildDetailRow(
                              'Return Date',DateTimeConversion.formatDateTime(allotment.returnDate)),
                          if (allotment.returnedDate != null)
                            _buildDetailRow('Returned Date',
                                DateTimeConversion.formatDateTime(allotment.returnedDate)),
                          _buildDetailRow(
                            'Status',
                            allotment.isReturned == true
                                ? 'Returned'
                                : 'Issued',
                            valueColor: allotment.isReturned == true
                                ? Colors.greenAccent
                                : Colors.orangeAccent,
                          ),
                          if ((allotment.fineAmount ?? 0) > 0)
                            _buildDetailRow(
                              'Fine',
                              '₹${allotment.fineAmount}',
                              valueColor: Colors.redAccent,
                            ),
                        ],
                      ),
                    )),
                20.height,
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.bottomBarBackColor,
                      side: const BorderSide(
                        color: AppColors.whiteLight,
                        width: 1,
                      ),
                      padding: const EdgeInsets.all(10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Close',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 16,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textGreyColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              overflow: TextOverflow.ellipsis,
              value,
              maxLines: 2,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 13,
                color: valueColor ?? AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLibraryPaymentBottomSheet(BuildContext context, book allotment) {
    PaymentBottomSheet.show(
      context: context,
      clientId: allotment.clientId ?? '',
      templateId: '', // not used for library
      feesDetailsId: '', // not used for library
      installmentId: '', // not used for library
      academicSessionId: '', // not used for library
      amount: (allotment.fineAmount ?? 0).toDouble(),
      referenceId: allotment.allotmentId ?? '',
      userId: allotment.userId ?? '',
      receivedBy: allotment.userId ?? '',
      returnUrl: '',
      installment: null,
      template: null,
      type: 'library',
      requestedBy: allotment.userId ?? '',
      paymentMode: 'upi',
    ).then((_) {
   
     controller.getAllIshuBooks();
    });
  }

  String _formatDate(DateTime? date) {
    return date?.toString().split(' ')[0] ?? 'N/A';
  }
}
