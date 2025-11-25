import 'package:dio/dio.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/book_model.dart';
import '../model/issued_book_model.dart';
import '../model/reserve_book_model.dart';


abstract class ILibraryRepo {
  Future<BookModel?> getAllBooks({required Map<String, dynamic> data, String? clientId});
  Future<BookModel?> searchAllBooks({required Map<String, dynamic> data, String? clientId});
  Future<ReserveBookModel?> getAllReserveBooks({required Map<String, dynamic> data, String? clientId});
  Future<ReserveBookModel?> searchReservedBooks({required Map<String, dynamic> data, String? clientId});
  Future<IssuedBookModelResponse?> getAllIshuBooks({required Map<String, dynamic> mydata, String? clientId});
  Future<IssuedBookModelResponse?> searchIssuedBooks({required Map<String, dynamic> data, String? clientId});
  Future<bool> createBookReservation({required Map<String, dynamic> data, String? clientId});
  Future<bool> cancelBookReservation({required String clientId, required String reservationId});
  Future<bool> returnBookReservation({String? allotmentId, String? clientId, Map<String, dynamic>? data});
}


class LibraryRepo implements ILibraryRepo {
  static final _instance = LibraryRepo._internal();
  LibraryRepo._internal();
  factory LibraryRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<BookModel?> getAllBooks({required Map<String, dynamic> data, String? clientId}) async {
    try {
      final response = await _service.getRequest("${EndPoint.libraryGetAllBooksUrl}/$clientId", queryParameters: data);
      return BookModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<BookModel?> searchAllBooks({required Map<String, dynamic> data, String? clientId}) async {
    try {
      final response = await _service.getRequest("${EndPoint.libraryGetAllBooksUrl}/$clientId", queryParameters: data);
      return BookModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<ReserveBookModel?> getAllReserveBooks({required Map<String, dynamic> data, String? clientId}) async {
    try {
      final response = await _service.getRequest("${EndPoint.libraryGetAllReserveBookUrl}/$clientId/myown", queryParameters: data);
      return ReserveBookModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<ReserveBookModel?> searchReservedBooks({required Map<String, dynamic> data, String? clientId}) async {
    try {
      final response = await _service.getRequest("${EndPoint.libraryGetAllReserveBookUrl}/$clientId/myown", queryParameters: data);
      return ReserveBookModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<IssuedBookModelResponse?> getAllIshuBooks({required Map<String, dynamic> mydata, String? clientId}) async {
    try {
      final response = await _service.getRequest("${EndPoint.libraryGetAllReserveBookUrl}/$clientId/myown", queryParameters: mydata);
      return IssuedBookModelResponse.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<IssuedBookModelResponse?> searchIssuedBooks({required Map<String, dynamic> data, String? clientId}) async {
    try {
      final response = await _service.getRequest("${EndPoint.libraryGetAllIssuedBookUrl}/$clientId", queryParameters: data);
      return IssuedBookModelResponse.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> createBookReservation({required Map<String, dynamic> data, String? clientId}) async {
    try {
      await _service.postRequest("${EndPoint.libraryGetAllReserveBookUrl}$clientId", body: data);
      return true;
    } on DioException catch (e) {
      if (e.response?.data is Map && e.response?.data.containsKey('error') == true) {
        throw e.response!.data['error'];
      }
      throw "Failed to reserve book. Please try again.";
    } catch (e) {
      throw "Something went wrong.";
    }
  }

  @override
  Future<bool> cancelBookReservation({required String clientId, required String reservationId}) async {
    try {
      // Correct API path: /auth/api/reserve-books/client/{clientId}/reservation/{reservationId}
      await _service.deleteRequest("${EndPoint.librarayCancleReservationUrl}$clientId/reservation/$reservationId");
      return true;
    } on DioException catch (e) {
      if (e.response?.data is Map && e.response?.data.containsKey('error') == true) {
        throw e.response!.data['error'];
      }
      throw "Failed to cancel reservation. Please try again.";
    } catch (e) {
      throw "Something went wrong.";
    }
  }

  @override
  Future<bool> returnBookReservation({String? allotmentId, String? clientId, Map<String, dynamic>? data}) async {
    try {
      await _service.putRequest("${EndPoint.libraryGetAllIssuedBookUrl}$clientId/allotment/$allotmentId", body: data);
      return true;
    } catch (e) {
      return false;
    }
  }
}
