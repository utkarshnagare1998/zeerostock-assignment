import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../controller/library_controller.dart';
import '../../model/book_model.dart';
import '../../widget/book_card_widget.dart';
import '../../widget/library_shimmer_loader.dart';
import '../book_details_screen.dart';

class AllBooksTabWidget extends StatelessWidget {
  final LibraryController controller;

  const AllBooksTabWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final BottomNavBarController bottomNavController = Get.find<BottomNavBarController>();
    // Check permissions for book actions
    final bool canReserveBooks = bottomNavController.hasPermissionAction('RB', 'reserve') ||
        bottomNavController.hasPermissionAction('BK', 'create');

    return GetBuilder<LibraryController>(
      id: LibraryController.libraryShimmerKey,
      builder: (controller) {
        return RefreshIndicator.adaptive(
          color: AppColors.parentBgColor,
          backgroundColor: AppColors.cardBackgroundColor,
          onRefresh: () async {
            if (controller.searchQuery.isNotEmpty) {
              await controller.searchAllBooks(controller.searchQuery);
            } else {
              await controller.getAllBooksData();
            }
          },
          child: controller.isLoading
              ? const LibraryShimmerLoader()
              : (controller.allBooks.isEmpty
                  ? LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          // This is important to make RefreshIndicator work even with no data
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: const Center(
                              child: DataNotFoundButtonWidget(
                                title: "No Book found",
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
                      itemCount: controller.allBooks.length,
                      itemBuilder: (context, index) {
                        final book = controller.allBooks[index];
                        return BookCard(
                          bookTitle: book.bookName,
                          author: book.author,
                          bookImageUrl: book.bookImg,
                          isbn: book.isbn,
                          isReserved: book.isReserved == true,
                          isAvailable: (book.availableCount ?? 0) > 0,
                          publisherName: book.publisher?.publisherName?.toString(),
                          shelfName: book.bookShelf?.shelfName,
                          rackName: book.racks?.rackName?.toString(),
                          onReserve: canReserveBooks
                              ? () => controller.reserveBook(book)
                              : () {
                                  Get.snackbar(
                                    'Permission Denied',
                                    'You don\'t have permission to reserve books',
                                    backgroundColor: Colors.red.withOpacity(0.8),
                                    colorText: Colors.white,
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                },
                          onTap: () => _navigateToBookDetails(context, book, canReserveBooks),
                        );
                      },
                    )),
        );
      },
    );
  }

  void _navigateToBookDetails(BuildContext context, Book book, bool canReserveBooks) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailsScreen(
          bookTitle: book.bookName,
          author: book.author,
          bookImageUrl: book.bookImg,
          isbn: book.isbn,
          description: book.description?.toString(),
          isReserved: book.isReserved == true,
          isAvailable: (book.availableCount ?? 0) > 0,
          publisherName: book.publisher?.publisherName.toString(),
          shelfName: book.bookShelf?.shelfName,
          rackName: book.racks?.rackName?.toString(),
          createdAt: book.createdAt,
          onReserveAction: canReserveBooks
              ? () {
                  final controller = Get.find<LibraryController>();
                  if (book.isReserved == true) {
                    // controller.unreserveBook(book); // Optional
                  } else {
                    controller.reserveBook(book);
                  }
                  Navigator.pop(context);
                }
              : () {
                  // Show permission denied message
                  Get.snackbar(
                    'Permission Denied',
                    'You don\'t have permission to reserve books',
                    backgroundColor: Colors.red.withOpacity(0.8),
                    colorText: Colors.white,
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
          customButtonText: !canReserveBooks
              ? 'No Permission'
              : (book.isReserved == true ? 'Cancel Reservation' : 'Reserve Now'),
          customButtonColor: !canReserveBooks ? Colors.grey : null,
        ),
      ),
    );
  }
}