import 'package:office_book_app/features/payroll/model/payroll_model.dart';
import 'package:office_book_app/utils/dependency_locator.dart';
import 'package:office_book_app/utils/logger_service.dart';
import 'package:office_book_app/utils/networks/end_point.dart';
import 'package:office_book_app/utils/networks/network_service.dart';

abstract class IPayrollRepo {
  Future<PayrollModel?> getPayslips({
    required String clientId,
    int? page,
    int? pageSize,
  });
  
  Future<List<int>?> getPayslipPdf({
    required String clientId,
    required String admissionId,
  });
}

class PayrollRepo implements IPayrollRepo {
  PayrollRepo._();
  static final PayrollRepo _instance = PayrollRepo._();
  factory PayrollRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<PayrollModel?> getPayslips({
    required String clientId,
    int? page,
    int? pageSize,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (page != null) queryParams['page'] = page.toString();
      if (pageSize != null) queryParams['limit'] = pageSize.toString();

      final response = await _service.getRequest(
        "${EndPoint.payrollPayslipUrl}$clientId/myown-payslips",
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );
      return PayrollModel.fromJson(response);
    } catch (error) {
      LoggerService.error("PayrollRepo - getPayslips failed: $error");
      return null;
    }
  }

  @override
  Future<List<int>?> getPayslipPdf({
    required String clientId,
    required String admissionId,
  }) async {
    try {
      final queryParams = {
        'template_type': 'payslip',
        'client_id': clientId,
        'admission_id': admissionId,
        'type': 'payslip',
      };

      final pdfBytes = await _service.getPdfRequest(
        '/auth/api/pdf-templates/generate',
        queryParameters: queryParams,
      );

      return pdfBytes;
    } catch (error) {
      LoggerService.error("PayrollRepo - getPayslipPdf failed: $error");
      return null;
    }
  }
}


