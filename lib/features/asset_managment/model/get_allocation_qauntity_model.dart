
class GetAllocationQauntityResponseModel {
    String? message;
    Allocation? data;

    GetAllocationQauntityResponseModel({
        this.message,
        this.data,
    });

    factory GetAllocationQauntityResponseModel.fromJson(Map<String, dynamic> json) => GetAllocationQauntityResponseModel(
        message: json["message"],
        data: json["data"] == null ? null : Allocation.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
    };
}

class Allocation {
    int? allocatedQuantity;

    Allocation({
        this.allocatedQuantity,
    });

    factory Allocation.fromJson(Map<String, dynamic> json) => Allocation(
        allocatedQuantity: json["allocated_quantity"],
    );

    Map<String, dynamic> toJson() => {
        "allocated_quantity": allocatedQuantity,
    };
}
