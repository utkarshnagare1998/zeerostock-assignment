import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/mic/dailog_box_helper.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../controller/library_controller.dart';
import '../../model/issued_book_model.dart';
import '../../widget/empty_state_widget.dart';
import '../../widget/issued_book_card_widget.dart';
import '../../widget/library_shimmer_loader.dart';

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
    final bool canProcessPayments =
        bottomNavController.hasPermissionAction('FDS', 'Add Payment') ||
            bottomNavController.hasPermissionAction('FDS', 'Get Payment');

    return RefreshIndicator.adaptive(
      color: AppColors.parentBgColor,
      onRefresh: () async {
        if (controller.searchQuery.isNotEmpty) {
          await controller.searchIssuedBooks(controller.searchQuery);
        } else {
          await controller.getIssuedBooks();
        }
      },
      child: GetBuilder<LibraryController>(
        id: LibraryController.libraryShimmerKey,
        builder: (_) {
          if (controller.isLoading) {
            return const LibraryShimmerLoader();
          } else if (controller.issuedBooks.isEmpty) {
            return EmptyStateWidget(
              title: controller.searchQuery.isNotEmpty
                  ? 'No Issued Books Found'
                  : 'No Issued Books',
              subtitle: controller.searchQuery.isNotEmpty
                  ? 'Try searching with different keywords'
                  : 'No books have been issued yet',
            );
          }

          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: controller.issuedBooks.length,
            itemBuilder: (context, index) {
              final allotment = controller.issuedBooks[index];
              final isOverdue = controller.isBookOverdue(allotment);
              final fineAmount = controller.calculateFine(allotment);

              return IssuedBookCard(
                allotmentId: allotment.allotmentId ?? '',
                bookId: allotment.bookId ?? '',
                userId: allotment.userId ?? '',
                bookName: allotment.books?.bookName ?? 'Unknown Book',
                isbn: allotment.books?.isbn ?? 'N/A',
                userName:
                    '${allotment.user?.firstName ?? ''} ${allotment.user?.lastName ?? ''}',
                issuedDate: allotment.issuedDate,
                returnDate: allotment.returnDate,
                returnedDate: allotment.returnedDate,
                isReturned: allotment.isReturned ?? false,
                fineAmount: fineAmount,
                isOverdue: isOverdue,
                paidStatus: (allotment.paidStatus is bool)
                    ? allotment.paidStatus as bool
                    : false,
                canReturn: !(allotment.isReturned ?? false) && canReturnBooks,

                // Return book action with permission check
                onReturn: canReturnBooks
                    ? () {
                        controller.returnBook(allotment.allotmentId.toString());
                      }
                    : () {
                        Get.snackbar(
                          'Permission Denied',
                          'You don\'t have permission to return books',
                          backgroundColor: Colors.red.withOpacity(0.8),
                          colorText: Colors.white,
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },

                onTap: () {
                  _showIssuedBookDetailsDialog(
                      context, allotment, canReturnBooks);
                },

                // Fine payment action with permission check
                onPayFine: canProcessPayments
                    ? () async {
                        _showPaymentNotAvailableDialog(context);
                        // Payment logic is commented out in original code
                        // if (!Get.isRegistered<FeesRepo>()) {
                        //   Get.put(FeesRepo());
                        // }
                        // Get.put(
                        //     PaymentProviderSelectorController(feesRepo: FeesRepo()));
                        // final PaymentProviderResult? result =
                        //     await PaymentProviderUtils.selectProvider(
                        //   context: context,
                        //   title: "Choose Payment Method",
                        //   buttonText: "Continue Payment",
                        //   hintText: "Select your preferred payment provider",
                        // );
                        // if (result != null) {
                        //   controller.payFine(
                        //     allotment.allotmentId.toString(),
                        //     result.providerId,
                        //     result.providerName,
                        //   );
                        // }
                      }
                    : () {
                        Get.snackbar(
                          'Permission Denied',
                          'You don\'t have permission to process payments',
                          backgroundColor: Colors.red.withOpacity(0.8),
                          colorText: Colors.white,
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
              );
            },
          );
        },
      ),
    );
  }

  void _showIssuedBookDetailsDialog(
      BuildContext context, Allotment allotment, bool canReturnBooks) {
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
                            '${allotment.user?.firstName ?? ''} ${allotment.user?.lastName ?? ''}',
                          ),
                          _buildDetailRow(
                              'Issued Date', _formatDate(allotment.issuedDate)),
                          _buildDetailRow(
                              'Return Date', _formatDate(allotment.returnDate)),
                          if (allotment.returnedDate != null)
                            _buildDetailRow('Returned Date',
                                _formatDate(allotment.returnedDate)),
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

  void _showPaymentNotAvailableDialog(BuildContext context) {
    DialogHelper.showCustomDialog(
      context: context,
      title: 'Payment Under Development',
      subtitle:
          'The Payment processing feature is currently under development.',
      icon: Icons.construction,
      iconColor: AppColors.parentBgColor,
      buttonText: 'OK',
      showInfoBox: true,
      infoText: 'Please try again later or contact support for assistance.',
    );
  }

  String _formatDate(DateTime? date) {
    return date?.toString().split(' ')[0] ?? 'N/A';
  }
}
