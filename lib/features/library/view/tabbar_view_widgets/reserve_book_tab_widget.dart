import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/library/widget/empty_state_widget.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../controller/library_controller.dart';
import '../../widget/library_shimmer_loader.dart';
import '../../widget/reserve_book_card_widget.dart';

class ReservedBooksTabWidget extends StatelessWidget {
  final LibraryController controller;

  const ReservedBooksTabWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator.adaptive(
      color: AppColors.parentBgColor,
      onRefresh: () async {
        if (controller.searchQuery.isNotEmpty) {
          await controller.searchReservedBooks(controller.searchQuery);
        } else {
          await controller.getAllReserveBooks();
        }
      },
      child: GetBuilder<LibraryController>(
        id: LibraryController.libraryShimmerKey,
        builder: (_) {
          if (controller.isLoading) {
            return const LibraryShimmerLoader();
          } else if (controller.reservedBooks.isEmpty) {
            return EmptyStateWidget(
            title: controller.searchQuery.isNotEmpty
                  ? 'No Reserved Books Found'
                  : 'No Reserved Books',
              subtitle: controller.searchQuery.isNotEmpty
                  ? 'Try searching with different keywords'
                  : 'Reserve books from the All Books tab',
            );
          }

          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: controller.reservedBooks.length,
            itemBuilder: (context, index) {
              final reservationData = controller.reservedBooks[index];

              return ReserveBookCard(
                reservationId: reservationData.reservationId ?? '',
                bookId: reservationData.bookId ?? '',
                userId: reservationData.userId ?? '',
                isAllocated: reservationData.isAllocated ?? false,
                isDeleted: reservationData.isDeleted ?? false,
                clientId: reservationData.clientId ?? '',
                createdAt: reservationData.createdAt ?? DateTime.now(),
                updatedAt: reservationData.updatedAt ?? DateTime.now(),
                bookName:
                    reservationData.books?.bookName ?? 'Unknown Book',
                isbn: reservationData.books?.isbn ?? 'N/A',
                userName:
                    reservationData.users?.name.toString() ?? 'Unknown User',
                bookImageUrl: null, 
                onUnreserve: () {
                  controller.unreserveBook(
                      reservationData.reservationId.toString());
                },
                onTap: () {
                },
                onAllocate: reservationData.isAllocated == false
                    ? () {
                        // Allocation logic if needed
                      }
                    : null,
              );
            },
          );
        },
      ),
    );
  }
}
