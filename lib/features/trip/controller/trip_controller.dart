import 'package:get/get.dart';

class TripController extends GetxController {
  List<Map<String, dynamic>> passengers = [];

  @override
  void onInit() {
    super.onInit();
    loadPassengers();
  }

  void loadPassengers() {
    passengers = [
      {
        "name": "Raosaheb Ghuge",
        "location": "Paregaon Kh",
        "imageUrl": "https://via.placeholder.com/150",
        "isOnboarded": false,
        "time": null,
      },
      {
        "name": "Disha Sharma",
        "location": "Paregaon Kh",
        "imageUrl": "https://via.placeholder.com/150",
        "isOnboarded": true,
        "time": "10:30 AM",
      },
    ];
    update(); // Notify GetBuilder
  }

  void markAsOnboarded(int index) {
    passengers[index]["isOnboarded"] = true;
    passengers[index]["time"] = "10:45 AM"; // or use current time
    update(); // Notify GetBuilder
  }
}
