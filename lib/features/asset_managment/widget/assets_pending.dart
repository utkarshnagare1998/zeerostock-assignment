class AssetRequest {
  final String id;
  final String memberName;
  final String assetType;
  final String status;
  final String priority;
  final String ? approverId;

  AssetRequest({
    required this.memberName,
    required this.assetType,
    required this.status,
    required this.priority,
    this.id = '',
    this.approverId,
  });

  factory AssetRequest.fromJson(Map<String, dynamic> json) {
    return AssetRequest(
      memberName: json['memberName'] ?? '',
      assetType: json['assetType'] ?? '',
      status: json['status'] ?? '',
      priority: json['priority'] ?? '',
      id: json['id'] ?? '',
      approverId: json['approverId'] ?? '',
    );
  }
}