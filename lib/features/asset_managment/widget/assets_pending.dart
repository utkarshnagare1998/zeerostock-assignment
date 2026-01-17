class AssetRequest {
  final String id;
  final String memberName;
  final String assetType;
  final String status;
  final String priority;
  final String ? approverId;
  final int? quantity;
  final String? requestType;

  AssetRequest({
    required this.memberName,
    required this.assetType,
    required this.status,
    required this.priority,
    this.id = '',
    this.approverId,
    this.quantity,
    this.requestType,
  });

  factory AssetRequest.fromJson(Map<String, dynamic> json) {
    return AssetRequest(
      memberName: json['memberName'] ?? '',
      assetType: json['assetType'] ?? '',
      status: json['status'] ?? '',
      priority: json['priority'] ?? '',
      id: json['id'] ?? '',
      approverId: json['approverId'] ?? '',
      quantity: json['quantity'],
      requestType: json['requestType'],
    );
  }
}