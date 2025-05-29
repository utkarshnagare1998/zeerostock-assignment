import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../../../utils/constants/app_colors.dart';

class ReserveBookCard extends StatelessWidget {
  // Reservation info
  final String reservationId;
  final String bookId;
  final String userId;
  final bool isAllocated;
  final bool isDeleted;
  final String clientId;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Book info
  final String bookName;
  final String isbn;
  final String? bookImageUrl;
  
  // User info
  final String userName;
  
  // Action callbacks
  final VoidCallback? onUnreserve;
  final VoidCallback? onTap;
  final VoidCallback? onAllocate;
  
  // Custom styling
  final Color? customButtonColor;
  final String? customButtonText;
  
  const ReserveBookCard({
    super.key,
    required this.reservationId,
    required this.bookId,
    required this.userId,
    required this.isAllocated,
    required this.isDeleted,
    required this.clientId,
    required this.createdAt,
    required this.updatedAt,
    required this.bookName,
    required this.isbn,
    required this.userName,
    this.bookImageUrl,
    this.onUnreserve,
    this.onTap,
    this.onAllocate,
    this.customButtonColor,
    this.customButtonText,
  });

  // Factory constructor from API response
  factory ReserveBookCard.fromApiResponse({
    required Map<String, dynamic> reservationData,
    VoidCallback? onUnreserve,
    VoidCallback? onTap,
    VoidCallback? onAllocate,
    String? bookImageUrl,
    Color? customButtonColor,
    String? customButtonText,
  }) {
    return ReserveBookCard(
      reservationId: reservationData['reservation_id'] ?? '',
      bookId: reservationData['book_id'] ?? '',
      userId: reservationData['user_id'] ?? '',
      isAllocated: reservationData['is_allocated'] ?? false,
      isDeleted: reservationData['is_deleted'] ?? false,
      clientId: reservationData['client_id'] ?? '',
      createdAt: DateTime.parse(reservationData['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(reservationData['updated_at'] ?? DateTime.now().toIso8601String()),
      bookName: reservationData['books']?['book_name'] ?? 'Unknown Book',
      isbn: reservationData['books']?['ISBN'] ?? 'N/A',
      userName: reservationData['users']?['name'] ?? 'Unknown User',
      bookImageUrl: bookImageUrl,
      onUnreserve: onUnreserve,
      onTap: onTap,
      onAllocate: onAllocate,
      customButtonColor: customButtonColor,
      customButtonText: customButtonText,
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
                          _buildUserName(),
                          8.height,
                          _buildReservationStatus(),
                        ],
                      ),
                    ),
                  ],
                ),
                12.height,
                // Reservation Details
                _buildReservationInfo(),
                16.height,
                // Action Buttons
                _buildActionButtons(),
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
      bookName,
      style: AppTextStyle.mediumNormalText.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.white,
      ),
    );
  }

  Widget _buildUserName() {
    return Text(
      'Reserved by: $userName',
      style: AppTextStyle.mediumNormalText.copyWith(
        fontSize: 14,
        color: Colors.grey[600],
        fontStyle: FontStyle.italic,
      ),
    );
  }

  Widget _buildReservationStatus() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: isAllocated
                ? Colors.green.withOpacity(0.1)
                : Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            isAllocated ? 'Allocated' : 'Reserved',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isAllocated ? Colors.green[700] : Colors.orange[700],
            ),
          ),
        ),
        8.width,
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
            'Active',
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

  Widget _buildReservationInfo() {
    return Column(
      children: [
        _buildInfoRow(Icons.qr_code, 'ISBN', isbn),
        const SizedBox(height: 4),
        _buildInfoRow(Icons.calendar_today, 'Reserved On', _formatDate(createdAt)),
        const SizedBox(height: 4),
        _buildInfoRow(Icons.update, 'Last Updated', _formatDate(updatedAt)),
        const SizedBox(height: 4),
        _buildInfoRow(Icons.confirmation_number, 'Reservation ID', _truncateId(reservationId)),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        if (!isAllocated && onAllocate != null)
          Expanded(
            child: ElevatedButton(
              onPressed: onAllocate,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Allocate Book',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        if (!isAllocated && onAllocate != null && onUnreserve != null)
          12.width,
        if (onUnreserve != null)
          Expanded(
            child: ElevatedButton(
              onPressed: onUnreserve,
              style: ElevatedButton.styleFrom(
                backgroundColor: customButtonColor ?? Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                customButtonText ?? (isAllocated ? 'Return Book' : 'Cancel Reservation'),
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _truncateId(String id) {
    return id.length > 8 ? '${id.substring(0, 8)}...' : id;
  }
}