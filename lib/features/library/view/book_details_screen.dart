import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../controller/library_controller.dart';

class BookDetailsScreen extends StatelessWidget {
  final String? bookTitle;
  final String? author;
  final String? bookImageUrl;
  final String? isbn;
  final String? description;
  final int? availableCount;
  final int? totalCopies;
  final bool isReserved;
  final bool isAvailable;
  final String? publisherName;
  final String? shelfName;
  final String? rackName;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final VoidCallback? onReserveAction;
  final String? customButtonText;
  final Color? customButtonColor;

  const BookDetailsScreen({
    super.key,
    this.availableCount,
    this.totalCopies,
    this.bookTitle,
    this.author,
    this.bookImageUrl,
    this.isbn,
    this.description,
    this.publisherName,
    this.shelfName,
    this.rackName,
    this.createdAt,
    this.updatedAt,
    this.isReserved = false,
    this.isAvailable = true,
    this.onReserveAction,
    this.customButtonText,
    this.customButtonColor,
  });

  factory BookDetailsScreen.fromBook({
    required dynamic book,
    VoidCallback? onReserveAction,
    String? customButtonText,
    Color? customButtonColor,
  }) {
    return BookDetailsScreen(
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
      rackName: book.racks?.rackName?.name,
      createdAt: book.createdAt,
      updatedAt: book.updatedAt,
      onReserveAction: onReserveAction,
      customButtonText: customButtonText,
      customButtonColor: customButtonColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    final BottomNavBarController bottomNavController = Get.find<BottomNavBarController>();
    
    // Check permissions for book actions
    final bool canReserveBooks = bottomNavController.hasPermissionAction('RB', 'reserve') ||
                                bottomNavController.hasPermissionAction('BK', 'create');

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HcNormalAppbarWidget(
              title: "Book Details",
              textColor: AppColors.white,
            ),
            20.height,
            _buildBookHeaderCard(),
            20.height,
            _buildBookDetailsCard(),
            20.height,
            if (description != null && description!.isNotEmpty)
              _buildDescriptionCard(),
            if (description != null && description!.isNotEmpty) 20.height,
            30.height,
            _buildActionButtons(canReserveBooks),
            20.height,
          ],
        ),
      ),
    );
  }

  Widget _buildBookHeaderCard() {
    return Card(
      color: AppColors.bottomBarBackColor,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBookImage(),
            20.width,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBookTitle(),
                  8.height,
                  _buildAuthor(),
                  16.height,
                  _buildAvailabilityBadge(),
                  12.height,
                  if (isReserved) _buildReservedBadge(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookImage() {
    return Container(
      width: 120,
      height: 160,
      decoration: BoxDecoration(
        color: AppColors.parentBgColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.parentBgColor.withOpacity(0.3),
        ),
      ),
      child: bookImageUrl != null && bookImageUrl!.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                bookImageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.book,
                    size: 60,
                    color: AppColors.parentBgColor,
                  );
                },
              ),
            )
          : const Icon(
              Icons.book,
              size: 60,
              color: AppColors.parentBgColor,
            ),
    );
  }

  Widget _buildBookTitle() {
    return Text(
      bookTitle ?? 'Unknown Title',
      style: AppTextStyle.mediumNormalText.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: AppColors.white,
      ),
    );
  }

  Widget _buildAuthor() {
    return Text(
      'By ${author ?? 'Unknown Author'}',
      style: AppTextStyle.mediumNormalText.copyWith(
        fontSize: 18,
        color: Colors.grey[600],
        fontStyle: FontStyle.italic,
      ),
    );
  }

  Widget _buildAvailabilityBadge() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: isAvailable
                ? Colors.green.withOpacity(0.1)
                : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$availableCount/$totalCopies Available',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isAvailable ? Colors.green[700] : Colors.red[700],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReservedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Reserved by You',
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.blue[700],
        ),
      ),
    );
  }

  Widget _buildBookDetailsCard() {
    return Card(
      color: AppColors.bottomBarBackColor,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Book Information',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
            16.height,
            _buildDetailRow('ISBN', isbn ?? 'N/A'),
            _buildDetailRow('Publisher', publisherName ?? 'N/A'),
            _buildDetailRow('Total Copies', totalCopies.toString()),
            _buildDetailRow('Available Copies', availableCount.toString()),
            _buildDetailRow('Shelf', shelfName ?? 'N/A'),
            _buildDetailRow('Rack', rackName ?? 'N/A'),
            _buildDetailRow('Added On', DateTimeConversion.libraryformatDate(createdAt!)),
            _buildDetailRow('Last Updated', DateTimeConversion.libraryformatDate(updatedAt!)),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionCard() {
    return Card(
      color: AppColors.bottomBarBackColor,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Description',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
            12.height,
            Text(
              description!,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 16,
                color: AppColors.white,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(bool canReserveBooks) {
    // Determine button properties based on permissions
    Color buttonColor;
    String buttonText;
    VoidCallback? buttonAction;

    if (!canReserveBooks) {
      buttonColor = Colors.grey;
      buttonText = 'No Permission';
      buttonAction = () {
        Get.snackbar(
          'Permission Denied',
          'You don\'t have permission to reserve books',
          backgroundColor: Colors.red.withOpacity(0.8),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      };
    } else {
      // Use custom values if provided, otherwise determine based on state
      buttonColor = customButtonColor ?? 
          (isReserved 
              ? Colors.red 
              : (isAvailable ? AppColors.parentBgColor : Colors.grey));
      
      buttonText = customButtonText ?? 
          (isReserved 
              ? 'Unreserve Book' 
              : (isAvailable ? 'Reserve Book' : 'Not Available'));
              
      buttonAction = isAvailable || isReserved 
          ? (onReserveAction ?? _defaultReserveAction) 
          : null;
    }

    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: buttonAction,
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              buttonText,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$label:',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 16,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _defaultReserveAction() {
    try {
      final controller = Get.find<LibraryController>();
      LoggerService.log('Default reserve action - please provide onReserveAction callback');
    } catch (e) {
      LoggerService.log('LibraryController not found - please provide onReserveAction callback');
    }
  }
}