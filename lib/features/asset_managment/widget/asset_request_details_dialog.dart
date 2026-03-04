import 'package:flutter/material.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../model/assets_pending_requiest_model.dart' as pending;
import '../model/assets_approved_requiest_model.dart' as approved;
import '../model/get_all_requiest_model.dart' as allreq;
import '../repo/assets_requiest_repo.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/logger_service.dart';
import 'package:office_book_app/utils/date_conversion.dart';

class AssetRequestDetailsDialog {
  static void showFromRaw(
    BuildContext context, {
    required String assetName,
    required String priority,
    required String requestType,
    required String status,
    required String description,
    String? assetSubtype,
    String? requestId,
    DateTime? createdAt,
    DateTime? assignedAt,
  }) {
    showDialog(
      context: context,
      builder: (_) => _DetailsDialog(
        title: 'Asset Request Details',
        mode: _DetailsMode.all,
        assetName: assetName,
        assetSubtype: assetSubtype ?? '-',
        priority: priority,
        requestType: requestType,
        description: description,
        status: status,
        createdAt: DateTimeConversion.formatDateTimeWithIST(createdAt),
        updatedAt: '--',
        assignedAt: DateTimeConversion.formatDateTimeWithIST(assignedAt),
        approvers: const [],
        requestId: requestId,
      ),
    );
  }
  static void showForPending(BuildContext context, pending.Request req) {
    showDialog(
      context: context,
      builder: (_) => _DetailsDialog(
        title: 'Asset Request Details',
        mode: _DetailsMode.pending,
        assetName: req.assetCategory?.name ?? '-',
        assetSubtype: req.assetCategory?.subType?.toString() ?? '-',
        priority: req.priority ?? '-',
        requestType: req.requestType ?? '-',
        description: (req.description?.toString().isNotEmpty == true)
            ? req.description.toString()
            : '-',
        status: req.status ?? '-',
        createdAt: DateTimeConversion.formatDateTimeWithIST(req.createdAt),
        updatedAt: DateTimeConversion.formatDateTimeWithIST(req.updatedAt),
        approvers: const [],
        requestId: req.assetRequestId, assignedAt: '',
      ),
    );
  }

  static void showForApproved(BuildContext context, approved.Request req) {
    showDialog(
      context: context,
      builder: (_) => _DetailsDialog(
        title: 'Asset Request Details',
        mode: _DetailsMode.approved,
        assetName: req.assetCategory?.name ?? '-',
        assetSubtype: req.assetCategory?.subType ?? '-',
        priority: req.priority ?? '-',
        requestType: req.requestType ?? '-',
        description: (req.description?.toString().isNotEmpty == true)
            ? req.description.toString()
            : '-',
        status: req.status ?? '-',
        createdAt: DateTimeConversion.formatDateTimeWithIST(req.createdAt),
        updatedAt: DateTimeConversion.formatDateTimeWithIST(req.updatedAt),
        approvers: const [],
        requestId: req.assetRequestId, assignedAt: '',
      ),
    );
  }

  static void showForAll(BuildContext context, allreq.Request req) {
    showDialog(
      context: context,
      builder: (_) => _DetailsDialog(
        title: 'Asset Request Details',
        mode: _DetailsMode.all,
        assetName: req.items.first.assetCategory.name ?? '-',
        assetSubtype: req.items.first.assetCategory.subType ?? '-',
        priority: req.priority.toString() ?? '-',
        requestType: req.requestType.toString() ?? '-',
        description: (req.description?.toString().isNotEmpty == true)
            ? req.description.toString()
            : '-',
        status: req.status.toString() ?? '-',
        createdAt: DateTimeConversion.formatDateTimeWithIST(req.createdAt),
        updatedAt: DateTimeConversion.formatDateTimeWithIST(req.updatedAt),
        assignedAt: DateTimeConversion.formatDateTimeWithIST(req.createdAt),
        approvers: const [],
        requestId: req.assetRequestId,
      ),
    );
  }
}

class ApproverView {
  final String name;
  final String status;
  final String date;
  final String note;
  ApproverView({required this.name, required this.status, required this.date, required this.note});
}

enum _DetailsMode { pending, approved, all }

class _DetailsDialog extends StatelessWidget {
  final String title;
  final _DetailsMode mode;
  final String assetName;
  final String assetSubtype;
  final String priority;
  final String requestType;
  final String description;
  final String status;
  final String createdAt;
  final String updatedAt;
  final String assignedAt;
  final List<ApproverView> approvers;
  final String? requestId;

  const _DetailsDialog({
    required this.title,
    required this.mode,
    required this.assetName,
    required this.assetSubtype,
    required this.priority,
    required this.requestType,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.assignedAt,
    required this.approvers,
    this.requestId,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.cardBackgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 520,
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyle.largeHeader.copyWith(color: AppColors.white, fontSize: 18)),
              const SizedBox(height: 12),
              ..._buildPrimaryFields(),
              const SizedBox(height: 12),
              Text('Approvers', style: AppTextStyle.largeHeader.copyWith(color: AppColors.white, fontSize: 16)),
              const SizedBox(height: 8),
              FutureBuilder<List<ApproverView>>(
                future: _fetchApprovers(),
                builder: (context, snapshot) {
                  final items = snapshot.data ?? approvers;
                  if (items.isEmpty) {
                    return Text('No approvers', style: AppTextStyle.hintStyle.copyWith(color: AppColors.textGreyColor));
                  }
                  return Column(children: items.map((a) => _approverRow(a)).toList());
                },
              ),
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
      ),
    );
  }

  List<Widget> _buildPrimaryFields() {
    switch (mode) {
      case _DetailsMode.pending:
        return [
          _kv('Asset Name', assetName),
          _kv('Asset Subtype', assetSubtype),
          _kvColored('Priority', _capitalizeFirst(priority), _getPriorityColor(priority)),
          _kv('Request Type', _capitalizeFirst(requestType)),
          _kvColored('Status', _capitalizeFirst(status), _getStatusColor(status)),
          _kv('Description', description),
        ];
      case _DetailsMode.approved:
        return [
          _kv('Asset Name', assetName),
          _kv('Asset Subtype', assetSubtype),
          _kvColored('Priority', _capitalizeFirst(priority), _getPriorityColor(priority)),
          _kv('Request Type', _capitalizeFirst(requestType)),
          _kvColored('Status', _capitalizeFirst(status), _getStatusColor(status)),
          _kv('Description', description),
        ];
      case _DetailsMode.all:
        return [
          _kvColored('Status', _capitalizeFirst(status), _getStatusColor(status)),
          _kv('Requested Type', _capitalizeFirst(requestType)),
          _kv('Asset Category', assetName),
          _kv('Asset Subtype', assetSubtype),
          _kv('Created Date', createdAt),
          _kv('Allocated Date', assignedAt.isNotEmpty ? assignedAt : '-'),
          _kv('Description', description),
        ];
    }
  }

  Future<List<ApproverView>> _fetchApprovers() async {
    if (requestId == null || requestId!.isEmpty) return approvers;
    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId) ?? '';
      final repo = AssetRequestRepo();
      final raw = await repo.getRequestApprovers(clientId: clientId, requestId: requestId!);
      return raw.map((m) {
        final firstName = (m['user']?['first_name'] ?? m['approver']?['first_name'] ?? m['first_name'] ?? m['approver_id'] ?? '-').toString();
        final middleName = (m['user']?['middle_name'] ?? m['approver']?['middle_name'] ?? m['middle_name'] ?? '').toString();
        final lastName = (m['user']?['last_name'] ?? m['approver']?['last_name'] ?? m['last_name'] ?? '').toString();
        final name = [firstName, middleName, lastName].where((e) => e.isNotEmpty && e != '-').join(' ');
        final status = (m['status'] ?? '-').toString();
        final note = (m['remarks'] ?? m['note'] ?? '').toString();
        final date = (m['updated_at'] ?? m['created_at'] ?? '').toString();
        final formattedDate = date.isNotEmpty 
            ? DateTimeConversion.formatBackendDateWithIST(date)
            : '-';
        return ApproverView(name: name.trim(), status: status, date: formattedDate, note: note);
      }).toList();
    } catch (e) {
      LoggerService.log('Approver fetch error: $e');
      return approvers;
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      case 'in_progress':
        return Colors.blue;
      case 'completed':
        return Colors.green.shade600;
      default:
        return AppColors.textGreyColor;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      case 'urgent':
        return Colors.purple;
      default:
        return AppColors.textGreyColor;
    }
  }

  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  Widget _approverRow(ApproverView a) {
    final statusColor = _getStatusColor(a.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(a.name, style: AppTextStyle.largeNormalText.copyWith(color: AppColors.white, fontWeight: FontWeight.w600))),
              Text(_capitalizeFirst(a.status), style: AppTextStyle.hintStyle.copyWith(color: statusColor, fontWeight: FontWeight.w600))
            ],
          ),
          const SizedBox(height: 6),
          if (mode == _DetailsMode.all)
            Text('Date: ${a.date.isEmpty ? '-': a.date}', style: AppTextStyle.hintStyle.copyWith(color: AppColors.textGreyColor)),
          if (a.status.toLowerCase() == 'rejected' && a.note.isNotEmpty)
            Text('Note: ${a.note}', style: AppTextStyle.hintStyle.copyWith(color: AppColors.textGreyColor)),
        ],
      ),
    );
  }
}



