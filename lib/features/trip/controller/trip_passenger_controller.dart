
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../repo/trip_repo.dart';
import '../model/trip_particepents_module.dart' as trip_module;

class TripPassengersController extends GetxController {
  final String tripId;
  final String routeId;
  final String? type;
  final DateTime? tripStartDate;
  final String? tripStartTime;
  final String? tripStatus;
  final DateTime? tripEndDate;
  final String? tripEndTime;

  TripPassengersController({
    required this.tripId,
    required this.routeId,
    this.type,
    this.tripStartDate,
    this.tripStartTime,
    this.tripStatus,
    this.tripEndDate,
    this.tripEndTime,
  });

  final TripRepo _tripRepo = TripRepo();
  bool isLoading = true;
  List<trip_module.Datum> passengers = [];
  String? errorMessage;

  @override
  void onInit() {
    super.onInit();
    loadPassengers();
  }
    bool get isTripEnded {
    final isCompleted = tripStatus?.toLowerCase() == 'completed';
    final hasEndDate = tripEndDate != null;
    final hasEndTime = tripEndTime != null && tripEndTime != "N/A";
    return isCompleted || (hasEndDate && hasEndTime);
  }

  Future<void> loadPassengers() async {
    isLoading = true;
    errorMessage = null;
    update();

    try {
      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';

      if (clientId.isEmpty) {
        errorMessage = 'Client ID not found';
        isLoading = false;
        update();
        return;
      }

      final response = await _tripRepo.getTripParticepents(
        clientId: clientId,
        tripId: tripId,
      );

      if (response != null && response.data.isNotEmpty) {
        passengers = response.data;
      } else {
        errorMessage = 'No passengers found';
      }
    } catch (e) {
      errorMessage = 'Error loading passengers: $e';
    }

    isLoading = false;
    update();
  }
}
