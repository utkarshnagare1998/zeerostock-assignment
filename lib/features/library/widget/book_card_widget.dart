  import 'package:flutter/material.dart';
  import 'package:office_book_app/utils/extension/sized_box_extension.dart';
  import 'package:office_book_app/utils/themes/app_text_style.dart';
  import '../../../utils/constants/app_colors.dart';

  class BookCard extends StatelessWidget {
    // Book basic info
    final String? bookTitle;
    final String? author;
    final String? bookImageUrl;
    final String? isbn;
    
    // Availability info
    final int availableCount;
    final int totalCopies;
    final bool isReserved;
    final bool isAvailable;
    
    // Publisher and location info
    final String? publisherName;
    final String? shelfName;
    final String? rackName;
    
    // Action callbacks
    final VoidCallback onReserve;
    final VoidCallback onTap;
    
    // Custom button text (optional)
    final String? customButtonText;
    final Color? customButtonColor;
    
    const BookCard({
      super.key,
      // Required parameters
      required this.onReserve,
      required this.onTap,
      required this.availableCount,
      required this.totalCopies,
      
      // Optional parameters with defaults
      this.bookTitle,
      this.author,
      this.bookImageUrl,
      this.isbn,
      this.publisherName,
      this.shelfName,
      this.rackName,
      this.isReserved = false,
      this.isAvailable = true,
      this.customButtonText,
      this.customButtonColor,
    });

    // Constructor from Book model (for backward compatibility)
    factory BookCard.fromBook({
      required dynamic book,
      required VoidCallback onReserve,
      required VoidCallback onTap,
      bool isReserved = false,
      String? customButtonText,
      Color? customButtonColor,
    }) {
      return BookCard(
        bookTitle: book.bookName,
        author: book.author,
        bookImageUrl: book.bookImg,
        isbn: book.isbn,
        availableCount: book.availableCount ?? 0,
        totalCopies: book.totalCopies ?? 0,
        isReserved: book.isReserved == true || isReserved,
        isAvailable: (book.availableCount ?? 0) > 0,
        publisherName: book.publisher?.publisherName,
        shelfName: book.bookShelf?.shelfName,
        rackName: book.racks?.rackName?.name,
        onReserve: onReserve,
        onTap: onTap,
        customButtonText: customButtonText,
        customButtonColor: customButtonColor,
      );
    }

    @override
    Widget build(BuildContext context) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Card(
          color: AppColors.bottomBarBackColor,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Book Image
                      _buildBookImage(),
                      16.width,
                      // Book Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildBookTitle(),
                            4.height,
                            _buildAuthor(),
                            8.height,
                            _buildAvailabilityStatus(),
                          ],
                        ),
                      ),
                    ],
                  ),
                  12.height,
                  // Book Additional Info
                  _buildAdditionalInfo(),
                  16.height,
                  // Action Button
                  _buildActionButton(),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget _buildBookImage() {
      return Container(
        width: 80,
        height: 100,
        decoration: BoxDecoration(
          color: AppColors.parentBgColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.parentBgColor.withOpacity(0.3),
          ),
        ),
        child: bookImageUrl != null && bookImageUrl!.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  bookImageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.book,
                      size: 40,
                      color: AppColors.parentBgColor,
                    );
                  },
                ),
              )
            : const Icon(
                Icons.book,
                size: 40,
                color: AppColors.parentBgColor,
              ),
      );
    }

    Widget _buildBookTitle() {
      return Text(
        bookTitle ?? 'Unknown Title',
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.white,
        ),
      );
    }

    Widget _buildAuthor() {
      return Text(
        'By ${author ?? 'Unknown Author'}',
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 14,
          color: Colors.grey[600],
          fontStyle: FontStyle.italic,
        ),
      );
    }

    Widget _buildAvailabilityStatus() {
      return Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: isAvailable
                  ? Colors.green.withOpacity(0.1)
                  : Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$availableCount/$totalCopies Available',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isAvailable ? Colors.green[700] : Colors.red[700],
              ),
            ),
          ),
          8.width,
          if (isReserved)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Reserved',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue[700],
                ),
              ),
            ),
        ],
      );
    }

    Widget _buildAdditionalInfo() {
      return Column(
        children: [
          if (publisherName != null)
            _buildInfoRow(Icons.business, 'Publisher', publisherName!),
          if (publisherName != null) const SizedBox(height: 4),
          if (shelfName != null)
            _buildInfoRow(Icons.shield, 'Shelf', shelfName!),
          if (shelfName != null) const SizedBox(height: 4),
          if (rackName != null)
            _buildInfoRow(Icons.inventory_2_outlined, 'Rack', rackName!),
          if (rackName != null) const SizedBox(height: 4),
          if (isbn != null)
            _buildInfoRow(Icons.qr_code, 'ISBN', isbn!),
        ],
      );
    }

    Widget _buildActionButton() {
      Color buttonColor = customButtonColor ?? 
          (isReserved 
              ? Colors.red 
              : (isAvailable ? AppColors.parentBgColor : Colors.grey));
      
      String buttonText = customButtonText ?? 
          (isReserved 
              ? 'Unreserve Book' 
              : (isAvailable ? 'Reserve Book' : 'Not Available'));

      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onReserve,
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            buttonText,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    Widget _buildInfoRow(IconData icon, String label, String value) {
      return Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Colors.grey[600],
          ),
          6.width,
          Text(
            label,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              ': $value',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 12,
                color: AppColors.white,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    } 
  }