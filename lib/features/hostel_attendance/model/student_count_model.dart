
class StudentCountModel {
  bool success;
  String message;
  Data data;

  StudentCountModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory StudentCountModel.fromJson(Map<String, dynamic> json) =>
      StudentCountModel(
        success: json["success"],
        message: json["message"],
        data: Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data.toJson(),
      };
}

class Data {
  int present;
  int absent;
  int total;
  DateTime date;

  Data({
    required this.present,
    required this.absent,
    required this.total,
    required this.date,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        present: json["present"],
        absent: json["absent"],
        total: json["total"],
        date: DateTime.parse(json["date"]),
      );

  Map<String, dynamic> toJson() => {
        "present": present,
        "absent": absent,
        "total": total,
        "date":
            "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}",
      };
}
