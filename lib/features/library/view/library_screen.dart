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
import '../model/issue_book_model.dart';
import '../model/issued_book_model.dart';
import '../widget/book_card_widget.dart';
import '../widget/issue_book_card_widget.dart';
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
                              'Issue Books',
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
                          // Issue Books Tab with nested tabs
                          _buildIssueBooksTab(controller),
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllBooksTab(LibraryController controller) {
    return RefreshIndicator.adaptive(
      color: AppColors.parentBgColor,
      onRefresh: () async {
        await controller.getAllBooksData();
      },
      child: GetBuilder<LibraryController>(
        id: LibraryController.libraryShimmerKey,
        builder: (controller) {
          return controller.isLoading
              ? const LibraryShimmerLoader()
              : controller.allBooks.isEmpty
                  ? _buildEmptyState('No Books Available')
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
                          publisherName: book.publisher?.publisherName,
                          shelfName: book.bookShelf?.shelfName,
                          rackName: book.racks?.rackName?.name,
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
        await controller.getAllReserveBooks();
      },
      child: GetBuilder<LibraryController>(
        id: LibraryController.libraryShimmerKey,
        builder: (controller) {
          return controller.isLoading
              ? const LibraryShimmerLoader()
              : controller.reservedBooks.isEmpty
                  ? _buildEmptyState(
                      'No Reserved Books',
                      subtitle: 'Reserve books from the All Books tab',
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
                          userName: reservationData.users?.name?.name ??
                              'Unknown User', // Note: accessing enum value
                          bookImageUrl:
                              null, // You might want to add book image URL to your model
                          onUnreserve: () {
                            // Handle unreserve action
                            // controller.unreserveBookByReservationId(reservationData.reservationId ?? '');
                          },
                          onTap: () {
                            // Navigate to book details for reserved book
                            // _navigateToReservedBookDetails(context, reservationData);
                          },
                          onAllocate: reservationData.isAllocated == false
                              ? () {
                                  // Handle allocate action
                                  // controller.allocateBook(reservationData.reservationId ?? '');
                                }
                              : null,
                        );
                      },
                    );
        },
      ),
    );
  }

  Widget _buildIssueBooksTab(LibraryController controller) {
    return Column(
      children: [
        // Issue Sub-Tab Bar
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.backgroundColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 1,
                blurRadius: 3,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TabBar(
            controller: controller.issueTabController,
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: AppColors.parentBgColor.withOpacity(0.8),
            ),
            labelColor: AppColors.white,
            unselectedLabelColor: AppColors.parentBgColor,
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            tabs: [
              Tab(
                child: Text(
                  'Issue',
                  style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white),
                ),
              ),
              Tab(
                child: Text(
                  'Issued',
                  style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white),
                ),
              ),
            ],
          ),
        ),
        // Issue Sub-Tab Bar View
        Expanded(
          child: TabBarView(
            controller: controller.issueTabController,
            children: [
              // Issue Tab (Available books for issuing)
              _buildIssueTab(controller),
              // Issued Tab (Currently issued books)
              _buildIssuedTab(controller),
            ],
          ),
        ),
      ],
    );
  }

// Updated _buildIssueTab and _buildIssuedTab methods for LibraryScreen

  Widget _buildIssueTab(LibraryController controller) {
    return RefreshIndicator.adaptive(
      color: AppColors.parentBgColor,
      onRefresh: () async {
        await controller.getIssueBooks();
      },
      child: GetBuilder<LibraryController>(
        id: LibraryController.libraryShimmerKey,
        builder: (controller) {
          return controller.isLoading
              ? const LibraryShimmerLoader()
              : controller.issueBooks.isEmpty
                  ? _buildEmptyState(
                      'No Books Available for Issue',
                      subtitle: 'No reserved books are ready for issuing',
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: controller.issueBooks.length,
                      itemBuilder: (context, index) {
                        final issueBook = controller.issueBooks[index];
                        return IssueBookCard(
                          reservationId: issueBook.reservationId ?? '',
                          bookId: issueBook.bookId ?? '',
                          userId: issueBook.userId ?? '',
                          isAllocated: issueBook.isAllocated ?? false,
                          bookName: issueBook.books?.bookName ?? 'Unknown Book',
                          isbn: issueBook.books?.isbn ?? 'N/A',
                          userName: issueBook.users?.name ?? 'Unknown User',
                          createdAt: issueBook.createdAt ?? DateTime.now(),
                          canIssue: true,
                          onIssue: () =>
                              controller.issueBookFromReservation(issueBook),
                          onTap: () {
                            // Navigate to issue book details
                            _navigateToIssueBookDetails(context, issueBook);
                          },
                        );
                      },
                    );
        },
      ),
    );
  }

  Widget _buildIssuedTab(LibraryController controller) {
    return RefreshIndicator.adaptive(
      color: AppColors.parentBgColor,
      onRefresh: () async {
        await controller.getIssuedBooks();
      },
      child: GetBuilder<LibraryController>(
        id: LibraryController.libraryShimmerKey,
        builder: (controller) {
          return controller.isLoading
              ? const LibraryShimmerLoader()
              : controller.issuedBooks.isEmpty
                  ? _buildEmptyState(
                      'No Issued Books',
                      subtitle: 'No books have been issued yet',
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
                            // Navigate to issued book details
                            _navigateToIssuedBookDetails(context, allotment);
                          },
                        );
                      },
                    );
        },
      ),
    );
  }

// Helper method to navigate to issue book details
  void _navigateToIssueBookDetails(BuildContext context, IssueBook issueBook) {
    // You can create a detailed screen for issue book or use existing BookDetailsScreen
    // For now, showing a simple dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(issueBook.books?.bookName ?? 'Book Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ISBN: ${issueBook.books?.isbn ?? 'N/A'}'),
            Text('User: ${issueBook.users?.name ?? 'Unknown'}'),
            Text(
                'Status: ${issueBook.isAllocated == true ? 'Allocated' : 'Pending'}'),
            Text(
                'Reserved Date: ${issueBook.createdAt?.toString().split(' ')[0] ?? 'N/A'}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (issueBook.isAllocated != true)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                final controller = Get.find<LibraryController>();
                controller.issueBookFromReservation(issueBook);
              },
              child: const Text('Issue Book'),
            ),
        ],
      ),
    );
  }

// Helper method to navigate to issued book details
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
          publisherName: book.publisher?.publisherName,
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
