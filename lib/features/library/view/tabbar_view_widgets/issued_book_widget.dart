import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
                paidStatus: allotment.paidStatus ?? false,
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
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackgroundColor,
        title: Text(
          allotment.books?.bookName ?? 'Issued Book Details',
          style: AppTextStyle.largeHeader
              .copyWith(color: AppColors.white, fontSize: 25),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ISBN: ${allotment.books?.isbn ?? 'N/A'}',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
              ),
            ),
            Text(
              'User: ${allotment.user?.firstName ?? ''} ${allotment.user?.lastName ?? ''}',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
              ),
            ),
            Text(
              'Issued Date: ${_formatDate(allotment.issuedDate)}',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
              ),
            ),
            Text(
              'Return Date: ${_formatDate(allotment.returnDate)}',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
              ),
            ),
            if (allotment.returnedDate != null)
              Text(
                'Returned Date: ${_formatDate(allotment.returnedDate)}',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                ),
              ),
            Text(
              'Status: ${allotment.isReturned == true ? 'Returned' : 'Issued'}',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
              ),
            ),
            if ((allotment.fineAmount ?? 0) > 0)
              Text(
                'Fine: ₹${allotment.fineAmount}',
                style:
                    AppTextStyle.mediumNormalText.copyWith(color: Colors.red),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close',
                style: AppTextStyle.mediumNormalText
                    .copyWith(color: AppColors.parentBgColor)),
          ),
          if (allotment.isReturned != true && canReturnBooks)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                final controller = Get.find<LibraryController>();
                controller.returnBook(allotment.allotmentId.toString());
              },
              child: const Text('Return Book'),
            )
          else if (allotment.isReturned != true && !canReturnBooks)
            ElevatedButton(
              onPressed: () {
                Get.snackbar(
                  'Permission Denied',
                  'You don\'t have permission to return books',
                  backgroundColor: Colors.red.withOpacity(0.8),
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey,
              ),
              child: const Text('No Permission'),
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
