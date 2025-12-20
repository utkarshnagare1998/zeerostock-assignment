
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/payroll/model/payroll_model.dart';
import 'package:office_book_app/features/payroll/repo/payroll_repo.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/logger_service.dart';
import 'package:office_book_app/utils/mic/download_utility.dart';
import 'package:office_book_app/utils/networks/end_point.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

class PayrollController extends GetxController {
  static const String payrollListKey = 'payrollListKey';

  final IPayrollRepo payrollRepo = PayrollRepo();
  final List<Datum> payslips = [];
  final NumberFormat _currencyFormatter =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

  bool isLoading = true;
  int pageSize = 10;
  int totalRecords = 0;

  String? _clientId;

  final Map<String, bool> _downloadTracker = {};
  final Map<String, bool> _viewTracker = {};

  bool isDownloading(String key) => _downloadTracker[key] ?? false;
  bool isViewing(String key) => _viewTracker[key] ?? false;

  String identifierFor(Datum payslip) =>
      payslip.id ??
      payslip.payrollId ??
      payslip.payslipNumber ??
      '${payslip.salaryMonth ?? 'payslip'}_${payslip.paymentDate?.millisecondsSinceEpoch ?? 0}';

  @override
  void onInit() {
    super.onInit();
    final storage = GetStorage();
    _clientId = storage.read(LocalStorageKeyStrings.clientId.toString());
    fetchPayslips(page: 1);
  }

  Future<void> fetchPayslips({int page = 1, int? pageSize}) async {
    if (_clientId == null || _clientId!.isEmpty) {
      ToastServices.error('Missing Details', 'Client information not found.');
      return;
    }

    try {
      if (page == 1) {
        isLoading = true;
        if (pageSize != null) {
          this.pageSize = pageSize;
        }
        update([payrollListKey]);
      }

      final response = await payrollRepo.getPayslips(
        clientId: _clientId!,
        page: page,
        pageSize: pageSize ?? this.pageSize,
      );

      if (page == 1) {
        payslips.clear();
      }

      if (response?.data != null) {
        payslips.addAll(response!.data!);
        totalRecords =
            response.pagination?.total ?? response.data?.length ?? payslips.length;
      } else if (page == 1) {
        totalRecords = 0;
      }
    } catch (error) {
      LoggerService.error('PayrollController - fetchPayslips: $error');
      ToastServices.error('Payroll', 'Failed to load payslips. Please try again.');
    } finally {
      isLoading = false;
      update([payrollListKey]);
    }
  }

  Future<void> viewPayslip(Datum payslip) async {
    LoggerService.log("View Payslip ID: ${payslip.id}");
    if (!_hasDownloadPrerequisites()) return;

    final key = identifierFor(payslip);
    _viewTracker[key] = true;
    update([payrollListKey]);

    try {
      final pdfBytes = await payrollRepo.getPayslipPdf(
        clientId: _clientId!,
        admissionId: payslip.id ?? '',
      );

      if (pdfBytes != null && pdfBytes.isNotEmpty) {
        LoggerService.log("PDF bytes received: ${pdfBytes.length} bytes");
        
        final tempDir = await getTemporaryDirectory();
        final fileName = 'payslip_${payslip.id}_${DateTime.now().millisecondsSinceEpoch}.pdf';
        final file = File('${tempDir.path}/$fileName');
        await file.writeAsBytes(pdfBytes);
        
        LoggerService.log("PDF saved to: ${file.path}");
        
        final result = await OpenFile.open(file.path);
        
        if (result.type != ResultType.done) {
          LoggerService.error('Failed to open PDF: ${result.message}');
          ToastServices.error('Error', 'Unable to open payslip. ${result.message}');
        }
      } else {
        ToastServices.error('Error', 'Failed to load payslip. Please try again.');
      }
    } catch (error) {
      LoggerService.error('PayrollController - viewPayslip: $error');
      ToastServices.error('Payroll', 'Unable to open payslip. Please try again.');
    } finally {
      _viewTracker[key] = false;
      update([payrollListKey]);
    }
  }

  Future<void> downloadPayslip(Datum payslip) async {
    if (!_hasDownloadPrerequisites()) return;

    final key = identifierFor(payslip);
    _downloadTracker[key] = true;
    update([payrollListKey]);

    final formatter = DateFormat('dd-MM-yyyy_HHmmss');
    final fileName = 'payslip_${formatter.format(DateTime.now())}.pdf';
    final query = _buildPayslipQuery(payslip);

    try {
      await DownloadUtility.downloadFile(
        url: 'https://${EndPoint.appBaseUrl}/auth/api/pdf-templates/generate',
        filename: fileName,
        queryParams: query,
      );
    } catch (error) {
      LoggerService.error('PayrollController - downloadPayslip: $error');
      ToastServices.error('Payroll', 'Unable to download payslip.');
    } finally {
      _downloadTracker[key] = false;
      update([payrollListKey]);
    }
  }

  Map<String, String> _buildPayslipQuery(Datum payslip) {
    return {
      'template_type': 'payslip',
      'client_id': _clientId ?? '',
      'admission_id': payslip.id ?? '',
      'type': 'payslip',
     
    };
  }

  bool _hasDownloadPrerequisites() {
    if ((_clientId ?? '').isEmpty) {
      ToastServices.error('Missing Details',
          'Client or admission details are missing. Please login again.');
      return false;
    }
    return true;
  }

  String formatCurrency(String? amount) {
    if (amount == null || amount.isEmpty) return '₹0.00';
    final value = double.tryParse(amount);
    if (value == null) return '₹$amount';
    return _currencyFormatter.format(value);
  }

  String formatDate(DateTime? dateTime) {
    if (dateTime == null) return '-';
    return DateFormat('yyyy/MM/dd').format(dateTime.toLocal());
  }

  String formatMonth(Datum payslip) {
    if (payslip.salaryMonth != null && payslip.salaryMonth!.isNotEmpty) {
      try {
        final parsedDate = DateTime.parse('${payslip.salaryMonth!}-01');
        return DateFormat('MMMM-yyyy').format(parsedDate);
      } catch (e) {
        return payslip.salaryMonth!;
      }
    }
    final effectiveDate = payslip.paymentDate ?? payslip.payPeriodEnd;
    if (effectiveDate == null) return '-';
    return DateFormat('MMMM-yyyy').format(effectiveDate.toLocal());
  }

  String formatStatus(String? status) {
    if (status == null || status.isEmpty) return 'Pending';
    final lower = status.toLowerCase();
    return lower[0].toUpperCase() + lower.substring(1);
  }

  Color getStatusColor(String? status) {
    switch ((status ?? '').toLowerCase()) {
      case 'approved':
        return AppColors.greenColor;
      case 'pending':
        return AppColors.orangeColor;
      case 'rejected':
        return AppColors.redColor;
      default:
        return AppColors.greyTextColor;
    }
  }
}