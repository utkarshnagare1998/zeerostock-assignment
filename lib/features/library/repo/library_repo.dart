import 'package:office_book_app/features/library/model/reserve_book_model.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/book_model.dart';
import '../model/issue_book_model.dart';
import '../model/issued_book_model.dart';

class LibraryRepo {
  static final _instance = LibraryRepo._internal();
  LibraryRepo._internal();
  factory LibraryRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  /// get leave master data
  Future<BookModel?> getAllBooks({required Map<String, dynamic> data,String? clientId}) async {
    try {
      BookModel? bookModel;

      final response = await _service.getRequest(
        "${EndPoint.libraryGetAllBooksUrl}/$clientId",
        queryParameters: data,
      );
      bookModel = BookModel.fromJson(response);
      return bookModel;
    } catch (e) {
      return null;
    }
  }

  /// Get all reserved books data
  Future<ReserveBookModel?> getAllReserveBooks(
      {required Map<String, dynamic> data,String? clientId}) async {
    try {
      ReserveBookModel? reserveBookModel;

      final response = await _service.getRequest(
        "${EndPoint.libraryGetAllReserveBookUrl}/$clientId",
        queryParameters: data,
      );
      reserveBookModel = ReserveBookModel.fromJson(response);
      return reserveBookModel;
    } catch (e) {
      return null;
    }
  }

  /// Get all issued books data
  Future<IssueBookModel?> getIssueBooks(
      {required Map<String, dynamic> data,String? clientId}) async {
    try {
      IssueBookModel? issueBookModel;

      final response = await _service.getRequest(
        "${EndPoint.libraryGetAllReserveBookUrl}/$clientId",
        queryParameters: data,
      );
      issueBookModel = IssueBookModel.fromJson(response);
      return issueBookModel;
    } catch (e) {
      return null;
    }
  }

  Future<IssuedBookModelResponse?> getIssuedBooks(
      {required Map<String, dynamic> data,String? clientId}) async {
    try {
      IssuedBookModelResponse? issuedBookModelResponse;

      final response = await _service.getRequest(
        "${EndPoint.libraryGetAllIssuedBookUrl}/$clientId",
        queryParameters: data,
      );
      issuedBookModelResponse = IssuedBookModelResponse.fromJson(response);
      return issuedBookModelResponse;
    } catch (e) {
      return null;
    }
  }

  // /// Reserve a book
  // Future<Map<String, dynamic>?> reserveBook({
  //   required Map<String, dynamic> data,
  // }) async {
  //   try {
  //     final response = await _service.postRequest(
  //       "${EndPoint.libraryReserveBookUrl}cfab0611-87a2-4034-be2f-5015e9d0d883",
  //       data: data,
  //     );
  //     return response;
  //   } catch (e) {
  //     return null;
  //   }
  // }
}
  /// Unreserve a book
  // Future<Map<String, dynamic>?> unreserveBook({}
