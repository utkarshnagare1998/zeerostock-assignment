import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/payment_history_model.dart';
import '../repo/trip_details_repo.dart';

class PaymentHistoryListController extends GetxController {
  PaymentHistoryListController({required this.routeParticipantId});

  final String routeParticipantId;
  final ITripDetailsRepo _repo = TripDetailsRepo();

  bool isLoading = false;
  String? errorMessage;
  List<Payment> payments = [];

  @override
  void onInit() {
    super.onInit();
    loadPayments();
  }

  Future<void> loadPayments() async {
    final String clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
    if (clientId.isEmpty) {
      errorMessage = 'Client information is missing.';
      ToastServices.error('Error', errorMessage!);
      update();
      return;
    }

    try {
      isLoading = true;
      errorMessage = null;
      update();

      final PaymentHistoryModel? res = await _repo.getPaymentHistory(
        clientId: clientId,
        routeParticipantId: routeParticipantId,
      );

      payments = res?.payments ?? [];
      if (payments.isEmpty) {
        errorMessage = res?.message ?? 'No payment history found.';
      }
    } catch (e) {
      errorMessage = 'Unable to load payment history.';
      ToastServices.error('Error', errorMessage!);
    } finally {
      isLoading = false;
      update();
    }
  }
}


