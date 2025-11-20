import 'package:flutter/material.dart';
import 'package:get/get.dart';

class GatepassDraggableFabController extends GetxController {
  static const String fabPositionKey = 'gatepassFabPositionKey';

  Offset _fabPosition = const Offset(20, 0);
  bool _isDragging = false;

  Offset get fabPosition => _fabPosition;
  bool get isDragging => _isDragging;

  void updatePosition(Offset newPosition) {
    _fabPosition = newPosition;
    update([fabPositionKey]);
  }

  void setDragging(bool dragging) {
    _isDragging = dragging;
    update([fabPositionKey]);
  }

  void initializePosition(double maxY) {
    _fabPosition = Offset(20, maxY);
    update([fabPositionKey]);
  }

  void resetPosition(double maxY) {
    _fabPosition = Offset(20, maxY);
    update([fabPositionKey]);
  }
}
