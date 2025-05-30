import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/library/widget/empty_state_widget.dart';

import '../../../../utils/constants/app_colors.dart';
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
    return RefreshIndicator.adaptive(
      color: AppColors.parentBgColor,
      onRefresh: () async {
        if (controller.searchQuery.isNotEmpty) {
          await controller.searchAllBooks(controller.searchQuery);
        } else {
          await controller.getAllBooksData();
        }
      },
      child: GetBuilder<LibraryController>(
        id: LibraryController.libraryShimmerKey,
        builder: (_) {
          if (controller.isLoading) {
            return const LibraryShimmerLoader();
          } else if (controller.allBooks.isEmpty) {
            return EmptyStateWidget(
              title: controller.searchQuery.isNotEmpty
                  ? 'No Books Found'
                  : 'No Books Available',
              subtitle: controller.searchQuery.isNotEmpty
                  ? 'Try searching with different keywords'
                  : null,
            );
          }

          return ListView.builder(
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
                availableCount: book.availableCount ?? 0,
                totalCopies: book.totalCopies ?? 0,
                isReserved: book.isReserved == true,
                isAvailable: (book.availableCount ?? 0) > 0,
                publisherName: book.publisher?.publisherName.toString(),
                shelfName: book.bookShelf?.shelfName,
                rackName: book.racks?.rackName.toString(),
                onReserve: () => controller.reserveBook(book),
                onTap: () => _navigateToBookDetails(context, book),
              );
            },
          );
        },
      ),
    );
  }

  void _navigateToBookDetails(BuildContext context, Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailsScreen(
          bookTitle: book.bookName,
          author: book.author,
          bookImageUrl: book.bookImg,
          isbn: book.isbn,
          description: book.description?.toString(),
          availableCount: book.availableCount ?? 0,
          totalCopies: book.totalCopies ?? 0,
          isReserved: book.isReserved == true,
          isAvailable: (book.availableCount ?? 0) > 0,
          publisherName: book.publisher?.publisherName.toString(),
          shelfName: book.bookShelf?.shelfName,
          rackName: book.racks?.rackName?.toString(),
          createdAt: book.createdAt,
          updatedAt: book.updatedAt,
          onReserveAction: () {
            final controller = Get.find<LibraryController>();
            if (book.isReserved == true) {
              // controller.unreserveBook(book); // Optional
            } else {
              controller.reserveBook(book);
            }
            Navigator.pop(context);
          },
          customButtonText:
              book.isReserved == true ? 'Cancel Reservation' : 'Reserve Now',
        ),
      ),
    );
  }
}
