
  class IssuedBookModelResponse {
      bool? success;
      String? message;
      List<Allotment>? allotment;
      int? totalAllotment;
      int? totalPages;
      int? currentPage;

      IssuedBookModelResponse({
          this.success,
          this.message,
          this.allotment,
          this.totalAllotment,
          this.totalPages,
          this.currentPage,
      });

      factory IssuedBookModelResponse.fromJson(Map<String, dynamic> json) => IssuedBookModelResponse(
          success: json["success"],
          message: json["message"],
          allotment: json["allotment"] == null ? [] : List<Allotment>.from(json["allotment"]!.map((x) => Allotment.fromJson(x))),
          totalAllotment: json["totalAllotment"],
          totalPages: json["totalPages"],
          currentPage: json["currentPage"],
      );

      Map<String, dynamic> toJson() => {
          "success": success,
          "message": message,
          "allotment": allotment == null ? [] : List<dynamic>.from(allotment!.map((x) => x.toJson())),
          "totalAllotment": totalAllotment,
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
      bool? isDeleted;
      String? clientId;
      String? createdBy;
      String? updatedBy;
      DateTime? createdAt;
      DateTime? updatedAt;
      User? user;
      Books? books;
      dynamic payment;
      bool? paidStatus;

      Allotment({
          this.allotmentId,
          this.userId,
          this.bookId,
          this.issuedDate,
          this.returnDate,
          this.returnedDate,
          this.isReturned,
          this.fineAmount,
          this.isDeleted,
          this.clientId,
          this.createdBy,
          this.updatedBy,
          this.createdAt,
          this.updatedAt,
          this.user,
          this.books,
          this.payment,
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
          isDeleted: json["is_deleted"],
          clientId: json["client_id"],
          createdBy: json["created_by"],
          updatedBy: json["updated_by"],
          createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
          updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
          user: json["user"] == null ? null : User.fromJson(json["user"]),
          books: json["books"] == null ? null : Books.fromJson(json["books"]),
          payment: json["payment"],
          paidStatus: json["paid_status"],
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
          "is_deleted": isDeleted,
          "client_id": clientId,
          "created_by": createdBy,
          "updated_by": updatedBy,
          "created_at": createdAt?.toIso8601String(),
          "updated_at": updatedAt?.toIso8601String(),
          "user": user?.toJson(),
          "books": books?.toJson(),
          "payment": payment,
          "paid_status": paidStatus,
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
