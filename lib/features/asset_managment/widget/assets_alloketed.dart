class AllocatedAsset {
  final String memberName;
  final String assetType;
  final String status;
  final String priority;
  final String id;
  final String assetRequestId;

  AllocatedAsset({
    required this.memberName,
    required this.assetType,
    required this.status,
    required this.priority,
    required this.id,
    required this.assetRequestId,
  });

  factory AllocatedAsset.fromJson(Map<String, dynamic> json) {
    return AllocatedAsset(
        memberName: json['memberName'] ?? '',
        assetType: json['assetType'] ?? '',
        status: json['status'] ?? '',
        priority: json['priority'] ?? '',
        id: json['id'] ?? '',
        assetRequestId: json['assetRequestId'] ?? '',
        );
        
  }
}

class GetAllocatedAsset {
  final String? id;
  final String memberName;
  final String assetType;
  final String status;
  final String priority;

  GetAllocatedAsset({
     this.id,
    required this.memberName,
    required this.assetType,
    required this.status,
    required this.priority,
  });

  factory GetAllocatedAsset.fromJson(Map<String, dynamic> json) {
    return GetAllocatedAsset(
      id: json['id']?.toString() ?? '', // safe for int/String
      memberName: json['memberName'] ?? '',
      assetType: json['assetType'] ?? '',
      status: json['status'] ?? '',
      priority: json['priority'] ?? '',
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
