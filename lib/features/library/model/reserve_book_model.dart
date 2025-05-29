
class ReserveBookModel {
    bool? success;
    String? message;
    List<Datum>? data;
    int? totalReserveBooks;
    int? totalPages;
    int? currentPage;

    ReserveBookModel({
        this.success,
        this.message,
        this.data,
        this.totalReserveBooks,
        this.totalPages,
        this.currentPage,
    });

    factory ReserveBookModel.fromJson(Map<String, dynamic> json) => ReserveBookModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        totalReserveBooks: json["totalReserveBooks"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "totalReserveBooks": totalReserveBooks,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class Datum {
    String? reservationId;
    String? bookId;
    String? userId;
    bool? isAllocated;
    bool? isDeleted;
    String? clientId;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    Books? books;
    Users? users;

    Datum({
        this.reservationId,
        this.bookId,
        this.userId,
        this.isAllocated,
        this.isDeleted,
        this.clientId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.books,
        this.users,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        reservationId: json["reservation_id"],
        bookId: json["book_id"],
        userId: json["user_id"],
        isAllocated: json["is_allocated"],
        isDeleted: json["is_deleted"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        books: json["books"] == null ? null : Books.fromJson(json["books"]),
        users: json["users"] == null ? null : Users.fromJson(json["users"]),
    );

    Map<String, dynamic> toJson() => {
        "reservation_id": reservationId,
        "book_id": bookId,
        "user_id": userId,
        "is_allocated": isAllocated,
        "is_deleted": isDeleted,
        "client_id": clientId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "books": books?.toJson(),
        "users": users?.toJson(),
    };
}

class Books {
    String? bookId;
    String? bookName;
    String? isbn;

    Books({
        this.bookId,
        this.bookName,
        this.isbn,
    });

    factory Books.fromJson(Map<String, dynamic> json) => Books(
        bookId: json["book_id"],
        bookName: json["book_name"],
        isbn: json["ISBN"],
    );

    Map<String, dynamic> toJson() => {
        "book_id": bookId,
        "book_name": bookName,
        "ISBN": isbn,
    };
}

class Users {
    String? id;
    Name? name;

    Users({
        this.id,
        this.name,
    });

    factory Users.fromJson(Map<String, dynamic> json) => Users(
        id: json["id"],
        name: nameValues.map[json["name"]]!,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": nameValues.reverse[name],
    };
}

enum Name {
    RAO_GHUGE
}

final nameValues = EnumValues({
    "Rao Ghuge": Name.RAO_GHUGE
});

class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
            reverseMap = map.map((k, v) => MapEntry(v, k));
            return reverseMap;
    }
}
