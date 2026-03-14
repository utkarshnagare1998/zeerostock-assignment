// asset_card_widget.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/extension/sized_box_extension.dart';
import '../controller/asset_management_controller.dart';

class AssetCardWidget extends StatelessWidget {
  final String assetName;
  final String assetCode;
  final String status;
  final String? serialNumber;
  final String? notes;
  final String assignedDate;
  final String? returnDate;
  final String firstName;
  final String? middleName;
  final String? lastName;
  final String email;
  final String createdAt;

  const AssetCardWidget({
    super.key,
    required this.assetName,
    required this.assetCode,
    required this.status,
    this.serialNumber,
    this.notes,
    required this.assignedDate,
    this.returnDate,
    required this.firstName,
    this.middleName,
    this.lastName,
    required this.email,
    required this.createdAt,
  });

  @override
  Widget build(BuildContext context) {
    final AssetController controller = Get.find<AssetController>();
    
    return InkWell(
      onTap: () {
        // Show details dialog similar to tabs, using available fields
        // We do not have request id here; this dialog will be informational without approvers fetch
        showDialog(
          context: context,
          builder: (_) {
            return Dialog(
              backgroundColor: AppColors.cardBackgroundColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Asset Details', style: AppTextStyle.largeHeader.copyWith(color: AppColors.white, fontSize: 18)),
                    const SizedBox(height: 12),
                    _kv('Asset Type', assetName),
                    _kvColored('Status', controller.getFormattedAssetStatus(status), controller.getAssetStatusColor(status)),
                    _kv('Requested Type', '-'),
                    _kv('Description', notes ?? '-'),
                    _kv('Allocated Date', _formatDate(assignedDate)),
                    _kv('Created Date', _formatDateTime(createdAt)),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Close', style: TextStyle(color: AppColors.white)),
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
      child: Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Asset Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assetName,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textGreyColor,
                        ),
                      ),
                      4.height,
                      Text(
                        'Code: $assetCode',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 14,
                          color: AppColors.textGreyColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: controller.getAssetStatusColor(status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: controller.getAssetStatusColor(status),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    controller.getFormattedAssetStatus(status),
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: controller.getAssetStatusColor(status),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            16.height,
            // User Information
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.backgroundColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.person,
                        size: 16,
                        color: AppColors.textGreyColor,
                      ),
                      8.width,
                      Text(
                        'Assigned To:',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 12,
                          color: AppColors.textGreyColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  4.height,
                  Text(
                    [firstName, middleName ?? '', lastName ?? ''].where((e) => e.isNotEmpty).join(' '),
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 14,
                      color: AppColors.textGreyColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  2.height,
                  Text(
                    email,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 12,
                      color: AppColors.textGreyColor,
                    ),
                  ),
                ],
              ),
            ),
            12.height,
            
            // Date Information
            Row(
              children: [
                Expanded(
                  child: _buildDateInfo(
                    'Assigned Date',
                    _formatDate(assignedDate),
                    Icons.calendar_today,
                    Colors.blue,
                  ),
                ),
                12.width,
                Expanded(
                  child: _buildDateInfo(
                    'Return Date',
                    returnDate != null ? _formatDate(returnDate!) : 'Not set',
                    Icons.event_available,
                    returnDate != null ? Colors.orange : Colors.grey,
                  ),
                ),
              ],
            ),
            
            if (serialNumber != null && serialNumber!.isNotEmpty) ...[
              12.height,
              _buildInfoRow('Serial Number', serialNumber!, Icons.confirmation_number),
            ],
            
            if (notes != null && notes!.isNotEmpty) ...[
              12.height,
              _buildInfoRow('Notes', notes!, Icons.note),
            ],
            
            12.height,
            
            // Created Date
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Created: ${_formatDateTime(createdAt)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textGreyColor,
                  ),
                ),
                Icon(
                  status.toLowerCase() == 'available' ? Icons.check_circle : Icons.assignment,
                  size: 16,
                  color: controller.getAssetStatusColor(status),
                ),
              ],
            ),
          ],
        ),
      ),
    ));
  }

  Widget _buildDateInfo(String label, String date, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              4.width,
              Text(
                label,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 10,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          4.height,
          Text(
            date,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 12,
              color: AppColors.textGreyColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.textGreyColor,
        ),
        8.width,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$label:',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 12,
                  color: AppColors.textGreyColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              2.height,
              Text(
                value,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 13,
                  color: AppColors.textGreyColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateTimeConversion.formatBackendDateWithIST(date.toString());
    } catch (e) {
      return dateString;
    }
  }

  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      // Convert to IST
      final istDateTime = dateTime.toUtc().add(const Duration(hours: 5, minutes: 30));
      return DateFormat('dd MMM yyyy, HH:mm').format(istDateTime);
    } catch (e) {
      return dateTimeString;
    }
  }
}

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text('$k:', style: AppTextStyle.hintStyle.copyWith(color: AppColors.white))),
          Expanded(
            child: Text(v, style: AppTextStyle.largeNormalText.copyWith(color: AppColors.textGreyColor)),
          )
        ],
      ),
    );
  }

  Widget _kvColored(String k, String v, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text('$k:', style: AppTextStyle.hintStyle.copyWith(color: AppColors.white))),
          Expanded(
            child: Text(v, style: AppTextStyle.largeNormalText.copyWith(color: color, fontWeight: FontWeight.w600)),
          )
        ],
      ),
    );
}