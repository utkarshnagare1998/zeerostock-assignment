

import 'package:office_book_app/features/fees/model/fees_details_reponse_components_model.dart';

class IssuedBookModelResponse {
    bool? success;
    String? message;
    List<book>? data;
    int? totalBooks;
    int? reserveBooksCount;
    int? allottedBooksCount;
    bool? isMyOwn;

    IssuedBookModelResponse({
        this.success,
        this.message,
        this.data,
        this.totalBooks,
        this.reserveBooksCount,
        this.allottedBooksCount,
        this.isMyOwn,
    });

    factory IssuedBookModelResponse.fromJson(Map<String, dynamic> json) => IssuedBookModelResponse(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<book>.from(json["data"]!.map((x) => book.fromJson(x))),
        totalBooks: json["totalBooks"],
        reserveBooksCount: json["reserveBooksCount"],
        allottedBooksCount: json["allottedBooksCount"],
        isMyOwn: json["isMyOwn"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "totalBooks": totalBooks,
        "reserveBooksCount": reserveBooksCount,
        "allottedBooksCount": allottedBooksCount,
        "isMyOwn": isMyOwn,
    };
}

class book {
    String? allotmentId;
    String? userId;
    String? bookId;
    DateTime? issuedDate;
    DateTime? returnDate;
    DateTime? returnedDate;
    bool? isReturned;
    int? fineAmount;
    dynamic fineCancelReason;
    bool? isDeleted;
    String? clientId;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    Books? books;
    User? user;
    Payment? payment;
    String? type;
    String? fineStatus;
    String? paymentStatus;

    book({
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
        this.books,
        this.user,
        this.payment,
        this.type,
        this.fineStatus,
        this.paymentStatus,
    });

    factory book.fromJson(Map<String, dynamic> json) => book(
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
        books: json["books"] == null ? null : Books.fromJson(json["books"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        payment: json["payment"] == null ? null : Payment.fromJson(json["payment"]),
        type: json["type"],
        fineStatus: json["fine_status"],
        paymentStatus: json["payment_status"],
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
        "books": books?.toJson(),
        "user": user?.toJson(),
        "payment": payment?.toJson(),
        "type": type,
        "fine_status": fineStatus,
        "payment_status": paymentStatus,
    };
}

class Books {
    String? bookId;
    String? bookName;
    String? isbn;
    String? author;
    int? totalCopies;
    String? publisherId;
    String? shelfId;
    String? rackId;
    bool? isDeleted;

    Books({
        this.bookId,
        this.bookName,
        this.isbn,
        this.author,
        this.totalCopies,
        this.publisherId,
        this.shelfId,
        this.rackId,
        this.isDeleted,
    });

    factory Books.fromJson(Map<String, dynamic> json) => Books(
        bookId: json["book_id"],
        bookName: json["book_name"],
        isbn: json["ISBN"],
        author: json["author"],
        totalCopies: json["total_copies"],
        publisherId: json["publisher_id"],
        shelfId: json["shelf_id"],
        rackId: json["rack_id"],
        isDeleted: json["is_deleted"],
    );

    Map<String, dynamic> toJson() => {
        "book_id": bookId,
        "book_name": bookName,
        "ISBN": isbn,
        "author": author,
        "total_copies": totalCopies,
        "publisher_id": publisherId,
        "shelf_id": shelfId,
        "rack_id": rackId,
        "is_deleted": isDeleted,
    };
}

class Payment {
    String? id;
    String? receiverId;
    DateTime? receivedOn;
    String? requestId;
    String? referenceId;
    String? clientId;
    String? type;
    DateTime? date;
    dynamic bankName;
    dynamic ddDate;
    dynamic ddNumber;
    int? paymentNumber;
    String? paymentMode;
    String? paymentStatus;
    int? amount;
    dynamic paymentCredentialId;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;

    Payment({
        this.id,
        this.receiverId,
        this.receivedOn,
        this.requestId,
        this.referenceId,
        this.clientId,
        this.type,
        this.date,
        this.bankName,
        this.ddDate,
        this.ddNumber,
        this.paymentNumber,
        this.paymentMode,
        this.paymentStatus,
        this.amount,
        this.paymentCredentialId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
    });

    factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        id: json["id"],
        receiverId: json["receiver_id"],
        receivedOn: json["received_on"] == null ? null : DateTime.parse(json["received_on"]),
        requestId: json["request_id"],
        referenceId: json["reference_id"],
        clientId: json["client_id"],
        type: json["type"],
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        bankName: json["bank_name"],
        ddDate: json["dd_date"],
        ddNumber: json["dd_number"],
        paymentNumber: json["payment_number"],
        paymentMode: json["payment_mode"],
        paymentStatus: json["payment_status"],
        amount: json["amount"],
        paymentCredentialId: json["payment_credential_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "receiver_id": receiverId,
        "received_on": receivedOn?.toIso8601String(),
        "request_id": requestId,
        "reference_id": referenceId,
        "client_id": clientId,
        "type": type,
        "date": date?.toIso8601String(),
        "bank_name": bankName,
        "dd_date": ddDate,
        "dd_number": ddNumber,
        "payment_number": paymentNumber,
        "payment_mode": paymentMode,
        "payment_status": paymentStatus,
        "amount": amount,
        "payment_credential_id": paymentCredentialId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };
}

class User {
    String? id;
    String? name;

    User({
        this.id,
        this.name,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    };
}
