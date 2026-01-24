import 'package:dio/dio.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/trips_retrieved_model.dart';
import '../model/trips_card_details_model.dart' as card_detail;
import '../model/route_participants.dart' as route_participant;
import '../model/payment_summary_model.dart';
import '../model/trip_installment_model.dart';
import '../model/payment_history_model.dart';

abstract class ITripDetailsRepo {
  Future<TripsRetrievedModel?> getTrips({
    required String clientId,
    Map<String, dynamic>? queryParams,
  });

  Future<card_detail.TripsCardDetailsModel?> getTripDetail({
    required String clientId,
    required String tripId,
        Map<String, dynamic>? queryParams,

  });

  Future<route_participant.RouteParticipantsModel?> getRouteParticipants({
    required String clientId,
    Map<String, dynamic>? queryParams,
  });

  Future<PaymentSummaryModel?> getPaymentSummary({
    required String clientId,
    required String routeParticipantId,
  });

  Future<TransportInstallmentModel?> getTransportInstallments({
    required String clientId,
    required String routeParticipantId,
  });

  Future<PaymentHistoryModel?> getPaymentHistory({
    required String clientId,
    required String routeParticipantId,
  });
}

class TripDetailsRepo implements ITripDetailsRepo {
  TripDetailsRepo._internal();
  static final TripDetailsRepo _instance = TripDetailsRepo._internal();
  factory TripDetailsRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<TripsRetrievedModel?> getTrips({
    required String clientId,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _service.getRequest(
        '${EndPoint.getAllRecentTripsUrl}/$clientId/myown',
        queryParameters: queryParams,
      );

      return TripsRetrievedModel.fromJson(response);
    } on DioException catch (e) {
      final dynamic errorBody = e.response?.data;
      LoggerService.error(
        'TripDetailsRepo Dio error: ${errorBody is Map<String, dynamic> ? (errorBody['message'] ?? errorBody['error']) : errorBody ?? e.message}',
      );
      return null;
    } catch (e) {
      LoggerService.error('TripDetailsRepo unexpected error: $e');
      return null;
    }
  }

  @override
  Future<card_detail.TripsCardDetailsModel?> getTripDetail({
    required String clientId,
    required String tripId,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _service.getRequest(
        '${EndPoint.getAllRecentTripsUrl}/$clientId/trip/$tripId/myown',
        queryParameters: queryParams,
      );

      return card_detail.TripsCardDetailsModel.fromJson(response);
    } on DioException catch (e) {
      final dynamic errorBody = e.response?.data;
      LoggerService.error(
        'TripDetailsRepo Dio error: ${errorBody is Map<String, dynamic> ? (errorBody['message'] ?? errorBody['error']) : errorBody ?? e.message}',
      );
      return null;
    } catch (e) {
      LoggerService.error('TripDetailsRepo unexpected error: $e');
      return null;
    }
  }

  @override
  Future<route_participant.RouteParticipantsModel?> getRouteParticipants({
    required String clientId,
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _service.getRequest(
        '${EndPoint.getTripParticipantsUrl}$clientId/route-participant/myown',
        queryParameters: queryParams,
      );
      return route_participant.RouteParticipantsModel.fromJson(response);
    } on DioException catch (e) {
      final dynamic errorBody = e.response?.data;
      LoggerService.error(
        'TripDetailsRepo Dio participants error: ${errorBody is Map<String, dynamic> ? (errorBody['message'] ?? errorBody['error']) : errorBody ?? e.message}',
      );
      return null;
    } catch (e) {
      LoggerService.error('TripDetailsRepo unexpected participants error: $e');
      return null;
    }
  }

  @override
  Future<PaymentSummaryModel?> getPaymentSummary({
    required String clientId,
    required String routeParticipantId,
  }) async {
    try {
      final response = await _service.getRequest(
        '${EndPoint.getTripParticipantsUrl}$clientId/$routeParticipantId/payment-summary/myown',
      );
      return PaymentSummaryModel.fromJson(response);
    } on DioException catch (e) {
      final dynamic errorBody = e.response?.data;
      LoggerService.error(
        'TripDetailsRepo Dio payment summary error: ${errorBody is Map<String, dynamic> ? (errorBody['message'] ?? errorBody['error']) : errorBody ?? e.message}',
      );
      return null;
    } catch (e) {
      LoggerService.error('TripDetailsRepo unexpected payment summary error: $e');
      return null;
    }
  }

  @override
  Future<TransportInstallmentModel?> getTransportInstallments({
    required String clientId,
    required String routeParticipantId,
  }) async {
    try {
      final response = await _service.getRequest(
        '${EndPoint.getTripParticipantsUrl}$clientId/transport-installment/$routeParticipantId/myown',
      );
      return TransportInstallmentModel.fromJson(response);
    } on DioException catch (e) {
      final dynamic errorBody = e.response?.data;
      LoggerService.error(
        'TripDetailsRepo Dio transport installment error: ${errorBody is Map<String, dynamic> ? (errorBody['message'] ?? errorBody['error']) : errorBody ?? e.message}',
      );
      return null;
    } catch (e) {
      LoggerService.error(
          'TripDetailsRepo unexpected transport installment error: $e');
      return null;
    }
  }

  @override
  Future<PaymentHistoryModel?> getPaymentHistory({
    required String clientId,
    required String routeParticipantId,
  }) async {
    try {
      final response = await _service.getRequest(
        '${EndPoint.getTripParticipantsUrl}$clientId/participant/$routeParticipantId/payment-summary/myown',
      );
      return PaymentHistoryModel.fromJson(response);
    } on DioException catch (e) {
      final dynamic errorBody = e.response?.data;
      LoggerService.error(
        'TripDetailsRepo Dio payment history error: ${errorBody is Map<String, dynamic> ? (errorBody['message'] ?? errorBody['error']) : errorBody ?? e.message}',
      );
      return null;
    } catch (e) {
      LoggerService.error(
          'TripDetailsRepo unexpected payment history error: $e');
      return null;
    }
  }
}

