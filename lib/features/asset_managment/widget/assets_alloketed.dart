class AllocatedAsset {
  final String memberName;
  final String assetType;
  final String status;
  final String priority;
  final String id;
  final String assetRequestId;
  final int? quantity;
  final String? requestType;

  AllocatedAsset({
    required this.memberName,
    required this.assetType,
    required this.status,
    required this.priority,
    required this.id,
    required this.assetRequestId,
    this.quantity,
    this.requestType,
  });

  factory AllocatedAsset.fromJson(Map<String, dynamic> json) {
    return AllocatedAsset(
        memberName: json['memberName'] ?? '',
        assetType: json['assetType'] ?? '',
        status: json['status'] ?? '',
        priority: json['priority'] ?? '',
        id: json['id'] ?? '',
        assetRequestId: json['assetRequestId'] ?? '',
        quantity: json['quantity'],
        requestType: json['requestType'],
        );
        
  }
}

class GetAllocatedAsset {
  final String? id;
  final String memberName;
  final String assetType;
  final String status;
  final String priority;
  final int? quantity;
  final String? requestType;

  GetAllocatedAsset({
     this.id,
    required this.memberName,
    required this.assetType,
    required this.status,
    required this.priority,
    this.quantity,
    this.requestType,
  });

  factory GetAllocatedAsset.fromJson(Map<String, dynamic> json) {
    return GetAllocatedAsset(
      id: json['id']?.toString() ?? '', // safe for int/String
      memberName: json['memberName'] ?? '',
      assetType: json['assetType'] ?? '',
      status: json['status'] ?? '',
      priority: json['priority'] ?? '',
      quantity: json['quantity'],
      requestType: json['requestType'],
    );
  }
}

class GetAllRequiest {
  final String memberName;
  final String assetType;
  final String status;
  final String priority;

  GetAllRequiest({
    required this.memberName,
    required this.assetType,
    required this.status,
    required this.priority,
  });

  factory GetAllRequiest.fromJson(Map<String, dynamic> json) {
    return GetAllRequiest(
      memberName: json['memberName'] ?? '',
      assetType: json['assetType'] ?? '',
      status: json['status'] ?? '',
      priority: json['priority'] ?? '',
    );
  }
}
