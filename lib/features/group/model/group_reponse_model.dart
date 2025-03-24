class GroupReponseModel {
  final bool status;
  final String message;
  final List<ClientData> data;

  GroupReponseModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory GroupReponseModel.fromJson(Map<String, dynamic> json) {
    return GroupReponseModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List?)
              ?.map((e) => ClientData.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class ClientData {
  final int id;
  final String clientCode;
  final String clientName;
  final String shortName;
  final String address;
  final String contactPerson;
  final String contactEmail;
  final String contactPhone;
  final int isActive;

  ClientData({
    required this.id,
    required this.clientCode,
    required this.clientName,
    required this.shortName,
    required this.address,
    required this.contactPerson,
    required this.contactEmail,
    required this.contactPhone,
    required this.isActive,
  });

  factory ClientData.fromJson(Map<String, dynamic> json) {
    return ClientData(
      id: json['id'] ?? 0,
      clientCode: json['client_code'] ?? '',
      clientName: json['client_name'] ?? '',
      shortName: json['short_name'] ?? '',
      address: json['address'] ?? '',
      contactPerson: json['contact_person'] ?? '',
      contactEmail: json['contact_email'] ?? '',
      contactPhone: json['contact_phone'] ?? '',
      isActive: json['is_active'] ?? 0,
    );
  }
}
