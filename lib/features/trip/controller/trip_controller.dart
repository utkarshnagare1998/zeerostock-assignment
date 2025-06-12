import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/trip/model/recent_trip_model.dart';
import 'package:office_book_app/features/trip/repo/trip_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/trip_participent_response_model.dart';

class TripController extends GetxController {
  List<Map<String, dynamic>> passengers = [];

  @override
  void onInit() {
    super.onInit();
    getAllRecentTrip();
  }

  final TripRepo tripRepo = TripRepo();

  final String recentTripWidgetKey = 'recentTripWidgetKey';
  final String activeTripParticipentsWidgetKey =
      'activeTripParticipentsWidgetKey';

  bool isLoading = true;

  RecentTripResponseModel? _recentTripResponseModel;

  RecentTripResponseModel? get recentTripResponseModel =>
      _recentTripResponseModel;

  Future getAllRecentTrip() async {
    try {
      isLoading = true;
      update([recentTripWidgetKey]);
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {"status": "completed"};
      _recentTripResponseModel =
          await tripRepo.getRecentTrip(data: data, clientId: clientId);
      isLoading = false;
      update([recentTripWidgetKey]);
    } catch (e) {
      ToastServices.error(
          "Error", "Somethings Went's Wrong Please Try After Some time !");
      update([recentTripWidgetKey]);
    }
  }

// get active trip participents
  TripParticipantsResponseModel? _tripParticipantsResponseModel;

  TripParticipantsResponseModel? get tripParticipantsResponseModel =>
      _tripParticipantsResponseModel;

  Future getAllActiveParticipents() async {
    try {
      update([activeTripParticipentsWidgetKey]);
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      _tripParticipantsResponseModel =
          await tripRepo.getTripParticipants(clientId: clientId);
      update([activeTripParticipentsWidgetKey]);
    } catch (e) {
      ToastServices.error(
          "Error", "Somethings Went's Wrong Please Try After Some time !");
      update([activeTripParticipentsWidgetKey]);
    }
  }
}
