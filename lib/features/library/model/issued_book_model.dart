

class IssuedBookModelResponse {
    bool? success;
    String? message;
    List<Allotment>? allotment;
    int? totalAllotment;
    int? issueBook;
    int? returnBook;
    int? totalPages;
    int? currentPage;

    IssuedBookModelResponse({
        this.success,
        this.message,
        this.allotment,
        this.totalAllotment,
        this.issueBook,
        this.returnBook,
        this.totalPages,
        this.currentPage,
    });

    factory IssuedBookModelResponse.fromJson(Map<String, dynamic> json) => IssuedBookModelResponse(
        success: json["success"],
        message: json["message"],
        allotment: json["allotment"] == null ? [] : List<Allotment>.from(json["allotment"]!.map((x) => Allotment.fromJson(x))),
        totalAllotment: json["totalAllotment"],
        issueBook: json["issueBook"],
        returnBook: json["returnBook"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "allotment": allotment == null ? [] : List<dynamic>.from(allotment!.map((x) => x.toJson())),
        "totalAllotment": totalAllotment,
        "issueBook": issueBook,
        "returnBook": returnBook,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class Allotment {
    String? allotmentId;
    String? userId;
    String? bookId;
    DateTime? issuedDate;
    DateTime? returnDate;
    DateTime? returnedDate;
    bool? isReturned;
    int? fineAmount;
    String? fineCancelReason;
    bool? isDeleted;
    String? clientId;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    User? user;
    Books? books;
    Payment? payment;
    Status? fineStatus;
    PaidStatus? paidStatus;

    Allotment({
        this.allotmentId,
        this.userId,
        this.bookId,
        this.issuedDate,
        this.returnDate,
        this.returnedDate,
        this.isReturned,
        this.fineAmount,
        this.fineCancelReason,
        this.isDeleted,
        this.clientId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.user,
        this.books,
        this.payment,
        this.fineStatus,
        this.paidStatus,
    });

    factory Allotment.fromJson(Map<String, dynamic> json) => Allotment(
        allotmentId: json["allotment_id"],
        userId: json["user_id"],
        bookId: json["book_id"],
        issuedDate: json["issued_date"] == null ? null : DateTime.parse(json["issued_date"]),
        returnDate: json["return_date"] == null ? null : DateTime.parse(json["return_date"]),
        returnedDate: json["returned_date"] == null ? null : DateTime.parse(json["returned_date"]),
        isReturned: json["is_returned"],
        fineAmount: json["fine_amount"],
        fineCancelReason: json["fine_cancel_reason"],
        isDeleted: json["is_deleted"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        books: json["books"] == null ? null : Books.fromJson(json["books"]),
        payment: json["payment"] == null ? null : Payment.fromJson(json["payment"]),
        fineStatus: statusValues.map[json["fine_status"]]!,
        paidStatus: paidStatusValues.map[json["paid_status"]]!,
    );

    Map<String, dynamic> toJson() => {
        "allotment_id": allotmentId,
        "user_id": userId,
        "book_id": bookId,
        "issued_date": issuedDate?.toIso8601String(),
        "return_date": returnDate?.toIso8601String(),
        "returned_date": returnedDate?.toIso8601String(),
        "is_returned": isReturned,
        "fine_amount": fineAmount,
        "fine_cancel_reason": fineCancelReason,
        "is_deleted": isDeleted,
        "client_id": clientId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
        "books": books?.toJson(),
        "payment": payment?.toJson(),
        "fine_status": statusValues.reverse[fineStatus],
        "paid_status": paidStatusValues.reverse[paidStatus],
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

enum Status {
    PAID,
    UNPAID
}

final statusValues = EnumValues({
    "paid": Status.PAID,
    "unpaid": Status.UNPAID
});

enum PaidStatus {
    PAID,
    PENDING
}

final paidStatusValues = EnumValues({
    "paid": PaidStatus.PAID,
    "pending": PaidStatus.PENDING
});

class Payment {
    String? referenceId;
    Status? paymentStatus;

    Payment({
        this.referenceId,
        this.paymentStatus,
    });

    factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        referenceId: json["reference_id"],
        paymentStatus: statusValues.map[json["payment_status"]]!,
    );

    Map<String, dynamic> toJson() => {
        "reference_id": referenceId,
        "payment_status": statusValues.reverse[paymentStatus],
    };
}

class User {
    String? id;
    String? firstName;
    String? lastName;

    User({
        this.id,
        this.firstName,
        this.lastName,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
    };
}

class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
            reverseMap = map.map((k, v) => MapEntry(v, k));
            return reverseMap;
    }
}
