import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/logger_service.dart';
import '../controller/trip_live_tracking_map_controller.dart';
import '../model/trips_retrieved_model.dart';

class TripLiveTrackingMapScreen extends StatefulWidget {
  const TripLiveTrackingMapScreen({
    super.key,
    required this.trip,
  });

  final Datum trip;

  @override
  State<TripLiveTrackingMapScreen> createState() =>
      _TripLiveTrackingMapScreenState();
}

class _TripLiveTrackingMapScreenState
    extends State<TripLiveTrackingMapScreen> {
  late TripLiveTrackingMapController controller;
  late String controllerTag;

  @override
  void initState() {
    super.initState();
    controllerTag = widget.trip.tripsId ??
        'trip_${DateTime.now().millisecondsSinceEpoch}';

    if (Get.isRegistered<TripLiveTrackingMapController>(tag: controllerTag)) {
      controller = Get.find<TripLiveTrackingMapController>(tag: controllerTag);
    } else {
      controller = Get.put(
        TripLiveTrackingMapController(trip: widget.trip),
        tag: controllerTag,
        permanent: false,
      );
    }
  }

  @override
  void dispose() {
    if (Get.isRegistered<TripLiveTrackingMapController>(tag: controllerTag)) {
      Get.delete<TripLiveTrackingMapController>(tag: controllerTag);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Live Trip Tracking',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        actions: [
          GetBuilder<TripLiveTrackingMapController>(
            tag: controllerTag,
            builder: (controller) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      controller.currentMapType == MapType.hybrid 
                          ? Icons.map 
                          : Icons.satellite_alt,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      controller.toggleMapType();
                    },
                    tooltip: controller.currentMapType == MapType.hybrid 
                        ? 'Switch to Normal View' 
                        : 'Switch to Satellite View',
                  ),
                  IconButton(
                    icon: const Icon(Icons.my_location, color: Colors.white),
                    onPressed: controller.hasInitialDataLoaded
                        ? () {
                            LoggerService.log('Recenter button pressed');
                            controller.fitBoundsToRoute();
                          }
                        : null,
                    tooltip: 'Recenter Map',
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: GetBuilder<TripLiveTrackingMapController>(
        tag: controllerTag,
        builder: (controller) {
          LoggerService.log('🔄 Building UI - hasData: ${controller.hasInitialDataLoaded}');
          
          if (!controller.hasInitialDataLoaded) {
            return Container(
              color: AppColors.backgroundColor,
              child:  Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    16.height,
                    const Text(
                      'Loading trip route...',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            );
          }

          return Stack(
            children: [
              _buildMap(controller),
              _buildTripInfoCard(controller),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMap(TripLiveTrackingMapController controller) {
    final markers = <Marker>{};
    if (controller.boardingMarker != null) {
      markers.add(controller.boardingMarker!);
      LoggerService.log('  Added boarding marker');
    }
    if (controller.droppingMarker != null) {
      markers.add(controller.droppingMarker!);
      LoggerService.log('    Added dropping marker');
    }
    if (controller.busMarker != null) {
      markers.add(controller.busMarker!);
      LoggerService.log('    Added bus marker');
    }

    if (controller.stopMarkers.isNotEmpty) {
      markers.addAll(controller.stopMarkers);
      LoggerService.log('    Added ${controller.stopMarkers.length} stop markers');
    }

    LoggerService.log(' Rendering map:');
    LoggerService.log('   - Markers: ${markers.length}');
    LoggerService.log('   - Polylines: ${controller.polylines.length}');
    
    for (final polyline in controller.polylines) {
      LoggerService.log('   - ${polyline.polylineId.value}: ${polyline.points.length} pts, width: ${polyline.width}px, color: ${polyline.color}');
    }

    final initialCamera = controller.initialCameraPosition;
    LoggerService.log(' Initial camera target: ${initialCamera.target}, zoom: ${initialCamera.zoom}');

    return GoogleMap(
      initialCameraPosition: initialCamera, 
      markers: markers,
      polylines: controller.polylines, 
      onMapCreated: (mapController) {
        LoggerService.log(' GoogleMap.onMapCreated fired');
        LoggerService.log('   - Polylines on map: ${controller.polylines.length}');
        LoggerService.log('   - Route points: ${controller.routePoints.length}');
        controller.onMapCreated(mapController);
      },
      myLocationEnabled: false,
      myLocationButtonEnabled: false,
      compassEnabled: true,
      mapToolbarEnabled: false,
      zoomControlsEnabled: false,
      buildingsEnabled: false,
      trafficEnabled: false,
      indoorViewEnabled: false,
      mapType: controller.currentMapType,
      padding: const EdgeInsets.only(
        bottom: 200, 
        top: 80,    
      ),
      minMaxZoomPreference: const MinMaxZoomPreference(7, 20),
      rotateGesturesEnabled: true,
      scrollGesturesEnabled: true,
      tiltGesturesEnabled: false,
      zoomGesturesEnabled: true,
    );
  }

  Widget _buildTripInfoCard(TripLiveTrackingMapController controller) {
    return Positioned(
      left: 12,
      right: 12,
      bottom: 16,
      child: Material(
        elevation: 12,
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Colors.grey.shade50],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
             
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: controller.isActiveTrip
                          ? Colors.green.shade50
                          : Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      controller.isActiveTrip
                          ? Icons.directions_bus
                          : Icons.schedule,
                      color: controller.isActiveTrip
                          ? Colors.green.shade700
                          : Colors.orange.shade700,
                      size: 20,
                    ),
                  ),
                  112.width,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.isActiveTrip ? 'Trip Active' : 'Scheduled',
                          style:  AppTextStyle.mediumNormalText.copyWith(
                            color: controller.isActiveTrip
                                ? Colors.green.shade700
                                : Colors.orange.shade700,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        if (controller.isActiveTrip)
                          Text(
                            'Tracking live',
                            style:  AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (controller.isActiveTrip)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withValues(alpha:0.5),
                            blurRadius: 4,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              
              20.height,
              
              
              Row(
                children: [
                  Expanded(
                    child: _buildRoutePoint(
                      icon: Icons.trip_origin,
                      iconColor: Colors.green,
                      label: 'FROM',
                      value: controller.boardingMarker != null
                          ? (controller.boardingMarker!.infoWindow.title
                                  ?.replaceFirst('START: ', '') ??
                              'Boarding')
                          : 'Loading...',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      children: [
                        Container(
                          width: 40,
                          height: 3,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.green.shade300, Colors.red.shade300],
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        4.height,
                        Icon(Icons.arrow_forward, color: Colors.grey.shade400, size: 18),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _buildRoutePoint(
                      icon: Icons.location_on,
                      iconColor: Colors.red,
                      label: 'TO',
                      value: controller.droppingMarker != null
                          ? (controller.droppingMarker!.infoWindow.title
                                  ?.replaceFirst('END: ', '') ??
                              'Dropping')
                          : 'Loading...',
                    ),
                  ),
                ],
              ),
              
              if (controller.busMarker != null) ...[
                16.height,
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.orange.shade50, Colors.orange.shade100],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange.shade200, width: 1),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade700,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.directions_bus, color: Colors.white, size: 22),
                      ),
                      14.width,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bus on Route',
                              style:  AppTextStyle.mediumNormalText.copyWith(
                                color: Colors.orange.shade900,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            2.height,
                            Text(
                              'Follow the orange marker',
                              style:  AppTextStyle.mediumNormalText.copyWith(
                                color: Colors.orange.shade700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.gps_fixed, size: 14, color: Colors.orange.shade700),
                            4.width,
                            Text(
                              'LIVE',
                              style:  AppTextStyle.mediumNormalText.copyWith(
                                color: Colors.orange.shade700,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoutePoint({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha:0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: iconColor.withValues(alpha:0.2), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 16),
             6.width,
              Text(
                label,
                style: TextStyle(
                  color: iconColor.withValues(alpha:0.8),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          6.height,
          Text(
            value,
            style: TextStyle(
              color: Colors.grey.shade800,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}