// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/app_lottie_loader.dart';
import '../../trip_details/view/trip_live_tracking_map_screen.dart';
import '../model/trips_retrieved_model.dart';
import '../repo/trip_details_repo.dart';
import '../model/trips_card_details_model.dart' as card_detail;
import '../widgets/trip_detail_bottom_sheet.dart';
import '../view/payment_history_screen.dart';

class TripDetailsController extends GetxController {
  TripDetailsController();

  final String tripDetailsWidgetKey = 'trip_details_widget';
  final ITripDetailsRepo _tripDetailsRepo = TripDetailsRepo();

  bool isLoading = false;
  bool isFetchingMore = false;
  String? errorMessage;
  List<Datum> trips = [];
  int currentPage = 1;
  int pageSize = 10;
  int totalRecords = 0;
  bool isDetailLoading = false;
  card_detail.Data? selectedTripDetail;

  @override
  void onInit() {
    super.onInit();
    loadTrips();
  }

  Future<void> loadTrips() async {
    final String clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';

    if (clientId.isEmpty) {
      errorMessage = 'Client information is missing.';
      ToastServices.error('Error', errorMessage ?? 'Missing client id');
      update([tripDetailsWidgetKey]);
      return;
    }

    try {
      await _fetchTrips(
        clientId: clientId,
        page: 1,
        reset: true,
      );
    } catch (e) {
      errorMessage = 'Something went wrong while loading trips.';
      ToastServices.error('Error', errorMessage ?? 'Failed to load trips');
    } finally {
      update([tripDetailsWidgetKey]);
    }
  }

  Future<void> fetchTripsPaginated(int page, int limit) async {
    if (isFetchingMore) return;

    // Prevent extra calls when all data is loaded
    if (trips.length >= totalRecords && totalRecords != 0 && page != 1) {
      return;
    }

    pageSize = limit;
    final String clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
    if (clientId.isEmpty) {
      ToastServices.error('Error', 'Client information is missing.');
      return;
    }

    await _fetchTrips(
      clientId: clientId,
      page: page,
      reset: page == 1,
      isPagination: page != 1,
    );
  }

  Future<void> _fetchTrips({
    required String clientId,
    required int page,
    bool reset = false,
    bool isPagination = false,
  }) async {
    try {
      if (reset) {
        isLoading = true;
      } else if (isPagination) {
        isFetchingMore = true;
      }
      if (reset) {
        trips = [];
        totalRecords = 0;
      }
      errorMessage = null;
      update([tripDetailsWidgetKey]);

      final TripsRetrievedModel? response =
          await _tripDetailsRepo.getTrips(clientId: clientId, queryParams: {
        'page': page.toString(),
        'limit': pageSize.toString(),
      });

      if (response == null) {
        if (reset) {
          trips = [];
          errorMessage = 'Unable to load trips right now.';
          ToastServices.error('Error', errorMessage!);
        }
        return;
      }

      final List<Datum> newTrips = response.data ?? [];
      if (reset) {
        trips = newTrips;
      } else {
        final existingIds = trips.map((e) => e.tripsId).toSet();
        trips.addAll(
          newTrips.where((t) => t.tripsId == null || !existingIds.contains(t.tripsId)),
        );
      }

      totalRecords = response.pagination?.total ?? trips.length;
      currentPage = page;

      if (trips.isEmpty) {
        errorMessage = 'No trips available right now.';
      }
    } catch (e) {
      errorMessage = 'Something went wrong while loading trips.';
      ToastServices.error('Error', errorMessage ?? 'Failed to load trips');
    } finally {
      isLoading = false;
      isFetchingMore = false;
      update([tripDetailsWidgetKey]);
    }
  }

  Future<void> openTripDetail(Datum trip, BuildContext context) async {
    if ((trip.tripsId ?? '').isEmpty) {
      ToastServices.error('Error', 'Trip id is missing.');
      return;
    }
    final String clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ??
            trip.clientId ??
            '';
    if (clientId.isEmpty) {
      ToastServices.error('Error', 'Client information is missing.');
      return;
    }

    try {
      isDetailLoading = true;
      // show loader without blocking the async flow
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: AppLottieLoader()),
      );

      Map<String, dynamic>? queryParams = {
       'type': trip.type
      };

      final card_detail.TripsCardDetailsModel? response =
          await _tripDetailsRepo.getTripDetail(
        clientId: clientId,
        tripId: trip.tripsId!,
       queryParams: queryParams
      );

      _closeLoader(context); // close loader

      selectedTripDetail = response?.data;
      if (selectedTripDetail == null) {
        ToastServices.error('Error', 'Unable to load trip details');
        return;
      }

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => TripDetailBottomSheet(tripDetail: selectedTripDetail!),
      );
    } catch (e) {
      _closeLoader(context);
      ToastServices.error('Error', 'Unable to load trip details');
    } finally {
      isDetailLoading = false;
    }
  }

  void _closeLoader(BuildContext context) {
    final nav = Navigator.of(context, rootNavigator: true);
    if (nav.canPop()) {
      nav.pop();
    }
  }

  Future<void> openPaymentHistory(Datum trip, BuildContext context) async {
    final String? routeId = trip.routeId ?? trip.route?.id;
    if (routeId == null || routeId.isEmpty) {
      ToastServices.error('Error', 'Route information is missing.');
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PaymentHistoryScreen(routeId: routeId),
      ),
    );
  }

 Future<void> openLiveTracking(Datum trip, BuildContext context) async {
    if ((trip.tripsId ?? '').isEmpty) {
      ToastServices.error('Error', 'Trip id is missing.');
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TripLiveTrackingMapScreen(trip: trip),
      ),
    );
  }
}