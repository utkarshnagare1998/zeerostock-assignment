import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../controller/library_controller.dart';
import '../model/book_model.dart';
import '../model/issued_book_model.dart';
import '../widget/book_card_widget.dart';
import '../widget/issued_book_card_widget.dart';
import '../widget/library_shimmer_loader.dart';
import '../widget/reserve_book_card_widget.dart';
import 'book_details_screen.dart';


class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.find<LibraryController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.refreshData();
    });

    return Scaffold(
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
                child: Column(
                  children: [
                    // Main Tab Bar
                    Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundColor,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            spreadRadius: 1,
                            blurRadius: 5,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: TabBar(
                        controller: controller.tabController,
                        indicator: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          color: AppColors.parentBgColor,
                        ),
                        labelColor: AppColors.white,
                        unselectedLabelColor: AppColors.parentBgColor,
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        tabs: [
                          Tab(
                            child: Text(
                              'All Books',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.white),
                            ),
                          ),
                          Tab(
                            child: Text(
                              'Reserved',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.white),
                            ),
                          ),
                          Tab(
                            child: Text(
                              'Issued Books',
                              style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Main Tab Bar View
                    Expanded(
                      child: TabBarView(
                        controller: controller.tabController,
                        children: [
                          // All Books Tab
                          _buildAllBooksTab(controller),
                          // Reserved Books Tab
                          _buildReservedBooksTab(controller),
                          // Issued Books Tab (directly showing issued books)
                          _buildIssuedBooksTab(controller),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(left: 20, bottom: 20),
                      child: FooterWidget(getStart: false),
                    ),
                  ],
                ),
              )
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UserHeaderWidget(
                  scaffoldKey: scaffoldKey,
                ),
                30.height,
                _buildSearchBox(controller),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBox(LibraryController controller) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        border: Border.all(color: AppColors.bottomBarBackColor),
        borderRadius: BorderRadius.circular(15),
      ),
      child: GetBuilder<LibraryController>(
        builder: (controller) {
          return TextField(
            controller: controller.searchController,
            decoration: InputDecoration(
              hintText: controller.searchPlaceholder,
              hintStyle: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 14,
              ),
              prefixIcon: Icon(
                Icons.search,
                color: AppColors.parentBgColor,
                size: 22,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  Icons.clear,
                  color: AppColors.white,
                  size: 20,
                ),
                onPressed: () => controller.clearSearch(),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            cursorColor: AppColors.parentBgColor,
            onChanged: (value) {
              // Search is handled by the listener in controller
            },
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.white,
            ),
          );
        },
      ),
    );
  }

  Widget _buildAllBooksTab(LibraryController controller) {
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
        builder: (controller) {
          return controller.isLoading
              ? const LibraryShimmerLoader()
              : controller.allBooks.isEmpty
                  ? _buildEmptyState(
                      controller.searchQuery.isNotEmpty 
                        ? 'No Books Found' 
                        : 'No Books Available',
                      subtitle: controller.searchQuery.isNotEmpty 
                        ? 'Try searching with different keywords'
                        : null,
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

  Widget _buildReservedBooksTab(LibraryController controller) {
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
        builder: (controller) {
          return controller.isLoading
              ? const LibraryShimmerLoader()
              : controller.reservedBooks.isEmpty
                  ? _buildEmptyState(
                      controller.searchQuery.isNotEmpty 
                        ? 'No Reserved Books Found' 
                        : 'No Reserved Books',
                      subtitle: controller.searchQuery.isNotEmpty 
                        ? 'Try searching with different keywords'
                        : 'Reserve books from the All Books tab',
                    )
                  : ListView.builder(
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
                          createdAt:
                              reservationData.createdAt ?? DateTime.now(),
                          updatedAt:
                              reservationData.updatedAt ?? DateTime.now(),
                          bookName:
                              reservationData.books?.bookName ?? 'Unknown Book',
                          isbn: reservationData.books?.isbn ?? 'N/A',
                          userName: reservationData.users?.name.toString() ??
                              'Unknown User',
                          bookImageUrl: null,
                          onUnreserve: () {
                            // Handle unreserve action
                          },
                          onTap: () {
                            // Navigate to book details for reserved book
                          },
                          onAllocate: reservationData.isAllocated == false
                              ? () {
                                  // Handle allocate action
                                }
                              : null,
                        );
                      },
                    );
        },
      ),
    );
  }

  Widget _buildIssuedBooksTab(LibraryController controller) {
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
        builder: (controller) {
          return controller.isLoading
              ? const LibraryShimmerLoader()
              : controller.issuedBooks.isEmpty
                  ? _buildEmptyState(
                      controller.searchQuery.isNotEmpty 
                        ? 'No Issued Books Found' 
                        : 'No Issued Books',
                      subtitle: controller.searchQuery.isNotEmpty 
                        ? 'Try searching with different keywords'
                        : 'No books have been issued yet',
                    )
                  : ListView.builder(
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
                          canReturn: !(allotment.isReturned ?? false),
                          onReturn: () => controller.returnBook(allotment),
                          onTap: () {
                            _navigateToIssuedBookDetails(context, allotment);
                          },
                        );
                      },
                    );
        },
      ),
    );
  }

  void _navigateToIssuedBookDetails(BuildContext context, Allotment allotment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(allotment.books?.bookName ?? 'Issued Book Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ISBN: ${allotment.books?.isbn ?? 'N/A'}'),
            Text(
                'User: ${allotment.user?.firstName ?? ''} ${allotment.user?.lastName ?? ''}'),
            Text(
                'Issued Date: ${allotment.issuedDate?.toString().split(' ')[0] ?? 'N/A'}'),
            Text(
                'Return Date: ${allotment.returnDate?.toString().split(' ')[0] ?? 'N/A'}'),
            if (allotment.returnedDate != null)
              Text(
                  'Returned Date: ${allotment.returnedDate?.toString().split(' ')[0]}'),
            Text(
                'Status: ${allotment.isReturned == true ? 'Returned' : 'Issued'}'),
            if (allotment.fineAmount != null && allotment.fineAmount! > 0)
              Text('Fine: ₹${allotment.fineAmount}',
                  style: const TextStyle(color: Colors.red)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (allotment.isReturned != true)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                final controller = Get.find<LibraryController>();
                controller.returnBook(allotment);
              },
              child: const Text('Return Book'),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, {String? subtitle}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.book_outlined,
            size: 100,
            color: Colors.grey,
          ),
          16.height,
          Text(
            title,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          if (subtitle != null) ...[
            8.height,
            Text(
              subtitle,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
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
              controller.unreserveBook(book);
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

  void _navigateToReservedBookDetails(BuildContext context, dynamic book) {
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
          isReserved: true,
          isAvailable: (book.availableCount ?? 0) > 0,
          publisherName: book.publisher?.publisherName,
          shelfName: book.bookShelf?.shelfName,
          rackName: book.racks?.rackName?.toString(),
          createdAt: book.createdAt,
          updatedAt: book.updatedAt,
          onReserveAction: () {
            final controller = Get.find<LibraryController>();
            controller.unreserveBook(book);
            Navigator.pop(context);
          },
          customButtonText: 'Cancel Reservation',
        ),
      ),
    );
  }
}