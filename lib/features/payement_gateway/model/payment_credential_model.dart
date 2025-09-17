// payment_credential_model.dart
class PaymentCredentialResponse {
  final List<PaymentCredentialData> data;
  final bool success;

  PaymentCredentialResponse({
    required this.data,
    required this.success,
  });

  factory PaymentCredentialResponse.fromJson(Map<String, dynamic> json) {
    return PaymentCredentialResponse(
      data: (json['data'] as List)
          .map((item) => PaymentCredentialData.fromJson(item))
          .toList(),
      success: json['success'] ?? false,
    );
  }
}

class PaymentCredentialData {
  final String feesTemplateId;
  final String clientId;
  final PaymentCredential paymentCredential;

  PaymentCredentialData({
    required this.feesTemplateId,
    required this.clientId,
    required this.paymentCredential,
  });

  factory PaymentCredentialData.fromJson(Map<String, dynamic> json) {
    return PaymentCredentialData(
      feesTemplateId: json['fees_template_id'] ?? '',
      clientId: json['client_id'] ?? '',
      paymentCredential: PaymentCredential.fromJson(json['payment_credential']),
    );
  }
}

class PaymentCredential {
  final String id;
  final String name;
  final PaymentProvider provider;

  PaymentCredential({
    required this.id,
    required this.name,
    required this.provider,
  });

  factory PaymentCredential.fromJson(Map<String, dynamic> json) {
    return PaymentCredential(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      provider: PaymentProvider.fromJson(json['provider']),
    );
  }
}

class PaymentProvider {
  final String id;
  final String providerName;
  final String description;
  final String createdBy;
  final String? updatedBy;
  final String createdAt;
  final String updatedAt;

  PaymentProvider({
    required this.id,
    required this.providerName,
    required this.description,
    required this.createdBy,
    this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PaymentProvider.fromJson(Map<String, dynamic> json) {
    return PaymentProvider(
      id: json['id'] ?? '',
      providerName: json['provider_name'] ?? '',
      description: json['description'] ?? '',
      createdBy: json['created_by'] ?? '',
      updatedBy: json['updated_by'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}

// payment_gateway_request_model.dart
class PaymentGatewayRequest {
  final String feesDetailsId;
  final String installmentId;
  final String academicSessionId;
  final String clientId;
  final double amount;
  final String remarks;
  final String date;
  final String returnUrl;
  final String gateway;
  final String providerId;
  final String paymentCredentialId;
  final String paymentCredentialName;
  final String referenceId;
  final String userId;
  final String receivedBy;
  final String type;
  final String? subtype; // e.g., 'gatepass'
  final String? paymentMode; // e.g., 'upi'
  final String? requestedBy; // for certificate payload compatibility

  PaymentGatewayRequest({
    required this.feesDetailsId,
    required this.installmentId,
    required this.academicSessionId,
    required this.clientId,
    required this.amount,
    required this.remarks,
    required this.date,
    required this.returnUrl,
    required this.gateway,
    required this.providerId,
    required this.paymentCredentialId,
    required this.paymentCredentialName,
    required this.referenceId,
    required this.userId,
    required this.receivedBy,
    required this.type,
    this.subtype,
    this.paymentMode,
    this.requestedBy,
  });

  Map<String, dynamic> toJson() {
    return {
      'fees_details_id': feesDetailsId,
      'installment_id': installmentId,
      'academic_session_id': academicSessionId,
      'client_id': clientId,
      'amount': amount,
      'remarks': remarks,
      'date': date,
      'return_url': returnUrl,
      'gateway': gateway,
      'provider_id': providerId,
      'payment_credential_id': paymentCredentialId,
      'payment_credential_name': paymentCredentialName,
      'reference_id': referenceId,
      'user_id': userId,
      'received_by': receivedBy,
      'type': type,
      if (subtype != null && subtype!.isNotEmpty) 'subtype': subtype,
      if (paymentMode != null && paymentMode!.isNotEmpty) 'payment_mode': paymentMode,
      if (requestedBy != null && requestedBy!.isNotEmpty) 'requested_by': requestedBy,
    };
  }
}

// payment_gateway_response_model.dart
class PaymentGatewayResponse {
  final bool success;
  final String message;
  final String paymentId;
  final String paymentUrl;
  final double fineAmount;
  final String referenceId;

  PaymentGatewayResponse({
    required this.success,
    required this.message,
    required this.paymentId,
    required this.paymentUrl,
    required this.fineAmount,
    required this.referenceId,
  });

  factory PaymentGatewayResponse.fromJson(Map<String, dynamic> json) {
    return PaymentGatewayResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      paymentId: json['payment_id'] ?? '',
      paymentUrl: json['payment_url'] ?? '',
      fineAmount: (json['fine_amount'] ?? 0).toDouble(),
      referenceId: json['reference_id'] ?? '',
    );
  }
}