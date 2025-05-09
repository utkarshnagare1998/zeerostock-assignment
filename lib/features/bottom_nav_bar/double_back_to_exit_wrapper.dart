  import 'package:flutter/material.dart';

  import 'package:flutter/material.dart';
  import 'package:get/get.dart';
  import 'package:office_book_app/features/bottom_nav_bar/bottom_nav_bar_controller.dart';

  class DoubleBackToExitWrapper extends StatefulWidget {
    final Widget child;

    const DoubleBackToExitWrapper({super.key, required this.child});

    @override
    State<DoubleBackToExitWrapper> createState() => _DoubleBackToExitWrapperState();
  }

  class _DoubleBackToExitWrapperState extends State<DoubleBackToExitWrapper> {
    DateTime? _lastPressed;

    Future<bool> _onWillPop() async {
      final controller = Get.find<BottomNavBarController>();
      if (controller.getBottomNavIndex != 0) {
        controller.updateBottomNavIndex(0);
        return false;
      }

      final now = DateTime.now();
      if (_lastPressed == null || now.difference(_lastPressed!) > const Duration(seconds: 2)) {
        _lastPressed = now;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Press back again to exit')),
        );
        return false;
      }

      return true;
    }

    @override
    Widget build(BuildContext context) {
      return WillPopScope(
        onWillPop: _onWillPop,
        child: widget.child,
      );
    }
  }
