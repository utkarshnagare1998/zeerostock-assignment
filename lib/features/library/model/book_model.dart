  class BookModel {
    bool? success;
    String? message;
    List<Book>? books;
    int? totalBooks;
    int? totalPages;
    int? currentPage;

    BookModel({
      this.success,
      this.message,
      this.books,
      this.totalBooks,
      this.totalPages,
      this.currentPage,
    });

    factory BookModel.fromJson(Map<String, dynamic> json) => BookModel(
          success: json["success"],
          message: json["message"],
          books: json["books"] == null
              ? []
              : List<Book>.from(json["books"]!.map((x) => Book.fromJson(x))),
          totalBooks: json["totalBooks"],
          totalPages: json["totalPages"],
          currentPage: json["currentPage"],
        );

    Map<String, dynamic> toJson() => {
          "success": success,
          "message": message,
          "books": books == null
              ? []
              : List<dynamic>.from(books!.map((x) => x.toJson())),
          "totalBooks": totalBooks,
          "totalPages": totalPages,
          "currentPage": currentPage,
        };
  }

  class Book {
    String? bookId;
    dynamic bookImg;
    String? bookName;
    String? author;
    String? isbn;
    int? totalCopies;
    dynamic description;
    String? publisherId;
    String? shelfId;
    String? rackId;
    bool? isDeleted;
    String? clientId;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    int? availableCount;
    Publisher? publisher;
    BookShelf? bookShelf;
    Racks? racks;
    bool? isReserved; // Added this property

    Book({
      this.bookId,
      this.bookImg,
      this.bookName,
      this.author,
      this.isbn,
      this.totalCopies,
      this.description,
      this.publisherId,
      this.shelfId,
      this.rackId,
      this.isDeleted,
      this.clientId,
      this.createdBy,
      this.updatedBy,
      this.createdAt,
      this.updatedAt,
      this.availableCount,
      this.publisher,
      this.bookShelf,
      this.racks,
      this.isReserved, // Added this property
    });

    factory Book.fromJson(Map<String, dynamic> json) => Book(
          bookId: json["book_id"],
          bookImg: json["book_img"],
          bookName: json["book_name"],
          author: json["author"],
          isbn: json["ISBN"],
          totalCopies: json["total_copies"],
          description: json["description"],
          publisherId: json["publisher_id"],
          shelfId: json["shelf_id"],
          rackId: json["rack_id"],
          isDeleted: json["is_deleted"],
          clientId: json["client_id"],
          createdBy: json["created_by"],
          updatedBy: json["updated_by"],
          createdAt: json["created_at"] == null
              ? null
              : DateTime.parse(json["created_at"]),
          updatedAt: json["updated_at"] == null
              ? null
              : DateTime.parse(json["updated_at"]),
          availableCount: json["available_count"],
          publisher: json["publisher"] == null
              ? null
              : Publisher.fromJson(json["publisher"]),
          bookShelf: json["book_shelf"] == null
              ? null
              : BookShelf.fromJson(json["book_shelf"]),
          racks: json["racks"] == null ? null : Racks.fromJson(json["racks"]),
          isReserved: json["is_reserved"] ??
              false, // Added this property with default value
        );

    Map<String, dynamic> toJson() => {
          "book_id": bookId,
          "book_img": bookImg,
          "book_name": bookName,
          "author": author,
          "ISBN": isbn,
          "total_copies": totalCopies,
          "description": description,
          "publisher_id": publisherId,
          "shelf_id": shelfId,
          "rack_id": rackId,
          "is_deleted": isDeleted,
          "client_id": clientId,
          "created_by": createdBy,
          "updated_by": updatedBy,
          "created_at": createdAt?.toIso8601String(),
          "updated_at": updatedAt?.toIso8601String(),
          "available_count": availableCount,
          "publisher": publisher?.toJson(),
          "book_shelf": bookShelf?.toJson(),
          "racks": racks?.toJson(),
          "is_reserved": isReserved, // Added this property
        };
  }

  class BookShelf {
    String? shelfId;
    String? shelfName;

    BookShelf({
      this.shelfId,
      this.shelfName,
    });

    factory BookShelf.fromJson(Map<String, dynamic> json) => BookShelf(
          shelfId: json["shelf_id"],
          shelfName: json["shelf_name"],
        );

    Map<String, dynamic> toJson() => {
          "shelf_id": shelfId,
          "shelf_name": shelfName,
        };
  }

  class Publisher {
    String? publisherId;
    String? publisherName;

    Publisher({
      this.publisherId,
      this.publisherName,
    });

    factory Publisher.fromJson(Map<String, dynamic> json) => Publisher(
          publisherId: json["publisher_id"],
          publisherName: json["publisher_name"],
        );

    Map<String, dynamic> toJson() => {
          "publisher_id": publisherId,
          "publisher_name": publisherName,
        };
  }

  class Racks {
    String? rackId;
    RackName? rackName;

    Racks({
      this.rackId,
      this.rackName,
    });

    factory Racks.fromJson(Map<String, dynamic> json) => Racks(
          rackId: json["rack_id"],
          rackName: rackNameValues.map[json["rack_name"]]!,
        );

    Map<String, dynamic> toJson() => {
          "rack_id": rackId,
          "rack_name": rackNameValues.reverse[rackName],
        };
  }

  enum RackName { FICTION_RACK_A, RACK_A }

  final rackNameValues = EnumValues(
      {"Fiction Rack A": RackName.FICTION_RACK_A, "Rack A": RackName.RACK_A});

  class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
      reverseMap = map.map((k, v) => MapEntry(v, k));
      return reverseMap;
    }
  }
