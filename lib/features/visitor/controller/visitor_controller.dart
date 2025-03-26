import 'dart:async';

import 'package:get/state_manager.dart';

import '../model/visitor_model.dart';

class VisitorController extends GetxController {
  // widget rebuild key
  final String visitorUiChangeKey = 'visitorUiChangeKey';
  final List<VisitorModel> visitors = [];
  bool isLoading = true;

  @override
  void onInit() {
    super.onInit();
    // Add sample data
    Timer(const Duration(seconds: 2), () {
      isLoading = false;
      update([visitorUiChangeKey]);
    });

    addVisitor(VisitorModel(
      id: '1',
      name: 'Uddhav Dabhade',
      role: 'Student',
      visitDate: '12/2/2024',
      visitTime: '10:30 AM',
      location: 'Sangamner',
      imageUrl: 'assets/profile_image.jpg',
      isApproved: true,
    ));
    addVisitor(VisitorModel(
      id: '1',
      name: 'Krushna Gangurde',
      role: 'Student',
      visitDate: '12/2/2024',
      visitTime: '10:30 AM',
      location: 'Sangamner',
      imageUrl: 'assets/profile_image.jpg',
      isApproved: true,
    ));
    addVisitor(VisitorModel(
      id: '1',
      name: 'Seema Karkera',
      role: 'Student',
      visitDate: '12/2/2024',
      visitTime: '10:30 AM',
      location: 'Sangamner',
      imageUrl: 'assets/profile_image.jpg',
      isApproved: true,
    ));
    addVisitor(VisitorModel(
      id: '1',
      name: 'Seema Karkera',
      role: 'Student',
      visitDate: '12/2/2024',
      visitTime: '10:30 AM',
      location: 'Sangamner',
      imageUrl: 'assets/profile_image.jpg',
      isApproved: true,
    ));
    addVisitor(VisitorModel(
      id: '1',
      name: 'Seema Karkera',
      role: 'Student',
      visitDate: '12/2/2024',
      visitTime: '10:30 AM',
      location: 'Sangamner',
      imageUrl: 'assets/profile_image.jpg',
      isApproved: true,
    ));
    addVisitor(VisitorModel(
      id: '1',
      name: 'Seema Karkera',
      role: 'Student',
      visitDate: '12/2/2024',
      visitTime: '10:30 AM',
      location: 'Sangamner',
      imageUrl: 'assets/profile_image.jpg',
      isApproved: true,
    ));
    // Duplicate entry for demonstration
    addVisitor(VisitorModel(
      id: '2',
      name: 'Seema Karkera',
      role: 'Student',
      visitDate: '12/2/2024',
      visitTime: '10:30 AM',
      location: 'Sangamner',
      imageUrl: 'assets/profile_image.jpg',
      isApproved: true,
    ));
  }

  void addVisitor(VisitorModel visitor) {
    visitors.add(visitor);
    update();
  }

  void removeVisitor(String id) {
    visitors.removeWhere((visitor) => visitor.id == id);
    update();
  }

  void toggleApproval(String id) {
    final index = visitors.indexWhere((visitor) => visitor.id == id);
    if (index != -1) {
      visitors[index].isApproved = !visitors[index].isApproved;
      update();
    }
  }
}
