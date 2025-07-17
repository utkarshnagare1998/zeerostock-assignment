import 'package:dio/dio.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/book_model.dart';
import '../model/issued_book_model.dart';
import '../model/reserve_book_model.dart';

class LibraryRepo {
  static final _instance = LibraryRepo._internal();
  LibraryRepo._internal();
  factory LibraryRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  /// Get all books data
  Future<BookModel?> getAllBooks(
      {required Map<String, dynamic> data, String? clientId}) async {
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

  /// Search all books
  Future<BookModel?> searchAllBooks(
      {required Map<String, dynamic> data, String? clientId}) async {
    try {
      BookModel? bookModel;

      final response = await _service.getRequest(
        "${EndPoint.libraryGetAllBooksUrl}/$clientId", // Assuming you have this endpoint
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
      {required Map<String, dynamic> data, String? clientId}) async {
    try {
      ReserveBookModel? reserveBookModel;

      final response = await _service.getRequest(
        "${EndPoint.libraryGetAllReserveBookUrl}/$clientId/myown",
        queryParameters: data,
      );
      reserveBookModel = ReserveBookModel.fromJson(response);
      return reserveBookModel;
    } catch (e) {
      return null;
    }
  }

  Future<IssuedBookModelResponse?> getAllIshuBooks(
      {required Map<String, dynamic> mydata, String? clientId}) async {
    try {
      IssuedBookModelResponse? ishuedBookModel;

      final response = await _service.getRequest(
        "${EndPoint.libraryGetAllReserveBookUrl}/$clientId/myown",
        queryParameters: mydata,
      );
      ishuedBookModel = IssuedBookModelResponse.fromJson(response);
      return ishuedBookModel;
    } catch (e) {
      return null;
    }
  }

  /// Search reserved books
  Future<ReserveBookModel?> searchReservedBooks(
      {required Map<String, dynamic> data, String? clientId}) async {
    try {
      ReserveBookModel? reserveBookModel;

      final response = await _service.getRequest(
        "${EndPoint.libraryGetAllReserveBookUrl}/$clientId/myown", // Assuming you have this endpoint
        queryParameters: data,
      );
      reserveBookModel = ReserveBookModel.fromJson(response);
      return reserveBookModel;
    } catch (e) {
      return null;
    }
  }

  /// Get issued books data
  // Future<IssuedBookModelResponse?> getIssuedBooks(
  //     {required Map<String, dynamic> data, String? clientId}) async {
  //   try {
  //     IssuedBookModelResponse? issuedBookModelResponse;

  //     final response = await _service.getRequest(
  //       "${EndPoint.libraryGetAllIssuedBookUrl}/$clientId",
  //       queryParameters: data,
  //     );
  //     issuedBookModelResponse = IssuedBookModelResponse.fromJson(response);
  //     return issuedBookModelResponse;
  //   } catch (e) {
  //     return null;
  //   }
  // }

  /// Search issued books
  Future<IssuedBookModelResponse?> searchIssuedBooks(
      {required Map<String, dynamic> data, String? clientId}) async {
    try {
      IssuedBookModelResponse? issuedBookModelResponse;

      final response = await _service.getRequest(
        "${EndPoint.libraryGetAllIssuedBookUrl}/$clientId", // Assuming you have this endpoint
        queryParameters: data,
      );
      issuedBookModelResponse = IssuedBookModelResponse.fromJson(response);
      return issuedBookModelResponse;
    } catch (e) {
      return null;
    }
  }

  Future<bool> createBookReservation({
    required Map<String, dynamic> data,
    String? clientId,
  }) async {
    try {
      await _service.postRequest(
        "${EndPoint.libraryGetAllReserveBookUrl}$clientId",
        body: data,
      );
      return true;
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        final errorData = e.response!.data;
        if (errorData is Map && errorData.containsKey('error')) {
          throw errorData['error'];
        }
      }
      throw "Failed to reserve book. Please try again.";
    } catch (e) {
      throw "Something went wrong.";
    }
  }

  Future<bool> cancelBookReservation({String? bookId}) async {
    try {
      await _service.deleteRequest(
        "${EndPoint.librarayCancleReservationUrl}$bookId",
      );
      return true;
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        final errorData = e.response!.data;
        if (errorData is Map && errorData.containsKey('error')) {
          throw errorData['error'];
        }
      }
      throw "Failed to cancel reservation. Please try again.";
    } catch (e) {
      throw "Something went wrong.";
    }
  }

  Future<bool> returnBookReservation(
      {String? allotmentId,
      String? clientId,
      Map<String, dynamic>? data}) async {
    try {
      await _service.putRequest(
          "${EndPoint.libraryGetAllIssuedBookUrl}$clientId/allotment/$allotmentId",
          body: data);
      return true;
    } catch (e) {
      return false;
    }
  }

// Future<Map<String, dynamic>?> payFineReturnBook({Map<String, dynamic>? data}) async {
//   try {
//     final response = await _service.postRequest(EndPoint.libraryPaymentInitialUrl, body: data);
//     return response;
//   } catch (e) {
//     return null;
//   }
// }
}
