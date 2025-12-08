import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/payment_summary_model.dart';
import '../model/trip_installment_model.dart';
import '../model/route_participants.dart' as route_participant;
import '../repo/trip_details_repo.dart';

class PaymentHistoryController extends GetxController {
  PaymentHistoryController({required this.routeId});

  final String routeId;
  final ITripDetailsRepo _repo = TripDetailsRepo();

  bool isLoading = false;
  Summary? summary;
  String? errorMessage;
  String? routeParticipantId;
  List<Datum> installments = [];
  Set<String> expandedIds = {};

  @override
  void onInit() {
    super.onInit();
    loadPaymentSummary();
  }

  Future<void> loadPaymentSummary() async {
    final String clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
    if (clientId.isEmpty) {
      ToastServices.error('Error', 'Client information is missing.');
      errorMessage = 'Client information is missing.';
      update();
      return;
    }

    try {
      isLoading = true;
      errorMessage = null;
      update();

      final route_participant.RouteParticipantsModel? participants =
          await _repo.getRouteParticipants(
        clientId: clientId,
        queryParams: {
          'page': '1',
          'limit': '10',
          'route_id': routeId,
        },
      );

      final route_participant.Datum? matched =
          participants?.data?.firstWhereOrNull((p) => (p.id ?? '').isNotEmpty) ??
              participants?.data?.firstOrNull;

      if (matched != null && (matched.id ?? '').isNotEmpty) {
        routeParticipantId = matched.id;
        final PaymentSummaryModel? paymentSummary =
            await _repo.getPaymentSummary(
          clientId: clientId,
          routeParticipantId: matched.id!,
        );

        summary = paymentSummary?.summary;

        final TransportInstallmentModel? installmentRes =
            await _repo.getTransportInstallments(
          clientId: clientId,
          routeParticipantId: matched.id!,
        );
        installments = installmentRes?.data ?? [];

        // default expand first installment
        if (installments.isNotEmpty) {
          expandedIds = {installments.first.id ?? ''};
        }
      }
    } catch (e) {
      errorMessage = 'Something went wrong.';
    } finally {
      isLoading = false;
      update();
    }
  }

  void toggleExpand(String? id) {
    if (id == null) return;
    if (expandedIds.contains(id)) {
      expandedIds.remove(id);
    } else {
      expandedIds.add(id);
    }
    update();
  }
}

