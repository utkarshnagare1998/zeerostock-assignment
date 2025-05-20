
class PaymentProviderGatewayResponse {
    bool? success;
    String? message;
    List<Datum>? data;

    PaymentProviderGatewayResponse({
        this.success,
        this.message,
        this.data,
    });

    factory PaymentProviderGatewayResponse.fromJson(Map<String, dynamic> json) => PaymentProviderGatewayResponse(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
    };
}

class Datum {
    String? id;
    String? providerName;
    String? description;
    String? createdBy;
    DateTime? createdAt;
    DateTime? updatedAt;

    Datum({
        this.id,
        this.providerName,
        this.description,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        providerName: json["provider_name"],
        description: json["description"],
        createdBy: json["created_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "provider_name": providerName,
        "description": description,
        "created_by": createdBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };
}
