import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../controller/library_controller.dart';
import '../../widget/library_shimmer_loader.dart';
import '../../widget/reserve_book_card_widget.dart';

class ReservedBooksTabWidget extends StatelessWidget {
  final LibraryController controller;

  const ReservedBooksTabWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    // Check permissions for book actions
    final bool canUnreserveBooks =
        bottomNavController.hasPermissionAction('RB', 'reserve') ||
        bottomNavController.hasPermissionAction('BK', 'update') ||
        bottomNavController.hasPermissionAction('BK', 'delete');
    final bool canAllocateBooks =
        bottomNavController.hasPermissionAction('IB', 'issue_book') ||
        bottomNavController.hasPermissionAction('BK', 'issue_book');

    return GetBuilder<LibraryController>(
      id: LibraryController.libraryShimmerKey,
      builder: (_) {
        return RefreshIndicator.adaptive(
          color: AppColors.parentBgColor,
          backgroundColor: AppColors.cardBackgroundColor,
          onRefresh: () async {
            if (controller.searchQuery.isNotEmpty) {
              await controller.searchReservedBooks(controller.searchQuery);
            } else {
              await controller.getAllReserveBooks();
            }
          },
          child: controller.isLoading
              ? const LibraryShimmerLoader()
              : (controller.reservedBooks.isEmpty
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
                                title: "No Reserve Book found",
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
                      itemCount: controller.reservedBooks.length,
                      itemBuilder: (context, index) {
                        final reservationData = controller.reservedBooks[index];

                        return ReserveBookCard(
                          auther: reservationData.books?.author ?? 'Unknown Author',
                          reservationId: reservationData.reservationId ?? '',
                          bookId: reservationData.bookId ?? '',
                          userId: reservationData.userId ?? '',
                          isAllocated: reservationData.isAllocated ?? false,
                          isDeleted: reservationData.isDeleted ?? false,
                          clientId: reservationData.clientId ?? '',
                createdAt:
                    reservationData.createdAt?.toLocal() ?? DateTime.now(),
                updatedAt:
                    reservationData.updatedAt?.toLocal() ?? DateTime.now(),

                          bookName: reservationData.books?.bookName ?? 'Unknown Book',
                          isbn: reservationData.books?.isbn ?? 'N/A',
                          bookImageUrl: null,
                // Unreserve action with permission check
                          onUnreserve: canUnreserveBooks
                              ? () {
                                  controller.unreserveBook(
                                      reservationData.reservationId.toString());
                                }
                              : () {
                                  Get.snackbar(
                                    'Permission Denied',
                                    'You don\'t have permission to unreserve books',
                                    backgroundColor: Colors.red.withOpacity(0.8),
                                    colorText: Colors.white,
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                },
                onTap: () {
                  // Handle tap action if needed
                },
                // Allocate action with permission check
                          onAllocate: (reservationData.isAllocated == false && canAllocateBooks)
                              ? () {
                            // Show confirmation dialog before allocation
                                  _showAllocationDialog(
                                    context,
                                    reservationData.reservationId.toString(),
                                    reservationData.books?.bookName ?? 'Unknown Book',
                                  );
                                }
                              : (reservationData.isAllocated == false && !canAllocateBooks)
                                  ? () {
                                      Get.snackbar(
                                        'Permission Denied',
                                        'You don\'t have permission to allocate books',
                                        backgroundColor: Colors.red.withOpacity(0.8),
                                        colorText: Colors.white,
                                        snackPosition: SnackPosition.BOTTOM,
                                      );
                                    }
                                  : null,
                        );
                      },
                    )),
        );
      },
    );
  }

  void _showAllocationDialog(BuildContext context, String reservationId, String bookName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Allocate Book'),
        content: Text('Are you sure you want to allocate "$bookName" to this user?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Call allocation logic here
              // controller.allocateBook(reservationId);
              Get.snackbar(
                'Success',
                'Book allocated successfully',
                backgroundColor: Colors.green.withOpacity(0.8),
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text('Allocate'),
          ),
        ],
      ),
    );
  }
}