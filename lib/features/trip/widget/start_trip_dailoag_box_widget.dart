import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class StartTripConfirmationDialog extends StatefulWidget {
  final String routeNumber;
  final String boardingPoint;
  final String droppingPoint;
  final String vehicleNumber;
  final String driverName;
  final Function(String selectedPath) onConfirm;

  const StartTripConfirmationDialog({
    super.key,
    required this.routeNumber,
    required this.boardingPoint,
    required this.droppingPoint,
    required this.vehicleNumber,
    required this.driverName,
    required this.onConfirm,
  });

  @override
  State<StartTripConfirmationDialog> createState() => _StartTripConfirmationDialogState();
}

class _StartTripConfirmationDialogState extends State<StartTripConfirmationDialog>
    with SingleTickerProviderStateMixin {
  String? selectedPath;
  final List<String> pathOptions = ['Pick-Up', 'Drop'];
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  String _getPathKey(String displayPath) {
    switch (displayPath) {
      case 'Pick-Up':
        return 'pick-up';
      case 'Drop':
        return 'drop';
      default:
        return 'pick-up';
    }
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 400),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha:0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildHeader(),
                      _buildContent(),
                      _buildActions(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.parentBgColor, AppColors.parentBgColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha:0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.directions_bus_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
         12.height,
           Text(
            "Start Trip",
            style: AppTextStyle.mediumNormalText.copyWith(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          4.height,
          Text(
            "Confirm trip details and select path",
            style: AppTextStyle.mediumNormalText.copyWith(
              color: Colors.white.withValues(alpha:0.9),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTripDetails(),
          24.height,
          _buildPathSelection(),
        ],
      ),
    );
  }

  Widget _buildTripDetails() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.info_outline,
                  color: Color(0xFF6366F1),
                  size: 16,
                ),
              ),
              8.width,
               Text(
                "Trip Details",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: const Color(0xFF1E293B),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDetailRow("Route", widget.routeNumber, Icons.route_rounded),
          const SizedBox(height: 8),
          _buildDetailRow("From", widget.boardingPoint, Icons.location_on_rounded),
          const SizedBox(height: 8),
          _buildDetailRow("To", widget.droppingPoint, Icons.location_on_outlined),
          const SizedBox(height: 8),
          _buildDetailRow("Vehicle", widget.vehicleNumber, Icons.directions_bus_filled_rounded),
          const SizedBox(height: 8),
          _buildDetailRow("Driver", widget.driverName, Icons.person_rounded),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          color: const Color(0xFF64748B),
          size: 16,
        ),
       8.width,
        Text(
          "$label:",
          style: AppTextStyle.mediumNormalText.copyWith(
            color: const Color(0xFF64748B),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        4.width,
        Expanded(
          child: Text(
            value,
            style:  AppTextStyle.mediumNormalText.copyWith(
              color: const Color(0xFF1E293B),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPathSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withValues(alpha:0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.alt_route_rounded,
                color: Color(0xFFEF4444),
                size: 16,
              ),
            ),
            8.width,
             Text(
              "Select Trip Path",
              style: AppTextStyle.mediumNormalText.copyWith(
                color: const Color(0xFF1E293B),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
             Text(
              " *",
              style: AppTextStyle.mediumNormalText.copyWith(
                color: const Color(0xFFEF4444),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
       12.height,
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selectedPath == null 
                ? const Color(0xFFE2E8F0) 
                :  AppColors.parentBgColor,
              width: selectedPath == null ? 1 : 2,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedPath,
              hint:  Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.arrow_drop_down_circle_outlined,
                      color: Color(0xFF64748B),
                      size: 20,
                    ),
                    12.width,
                    Text(
                      "Choose a path",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: const Color(0xFF64748B),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              isExpanded: true,
              elevation: 8,
              borderRadius: BorderRadius.circular(12),
              dropdownColor: Colors.white,
              items: pathOptions.map((path) {
                return DropdownMenuItem<String>(
                  value: path,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: path == 'Pick-Up' 
                              ? const Color(0xFF10B981).withValues(alpha:0.1)
                              : const Color(0xFFF59E0B).withValues(alpha:0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            path == 'Pick-Up' 
                              ? Icons.arrow_upward_rounded 
                              : Icons.arrow_downward_rounded,
                            color: path == 'Pick-Up' 
                              ? const Color(0xFF10B981)
                              : const Color(0xFFF59E0B),
                            size: 16,
                          ),
                        ),
                       12.width,
                        Text(
                          path,
                          style:  AppTextStyle.mediumNormalText.copyWith(
                            color: const Color(0xFF1E293B),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedPath = value;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child:  Text(
                "Cancel",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: const Color(0xFF64748B),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: selectedPath != null 
                ? () {
                    Navigator.pop(context);
                   widget.onConfirm(_getPathKey(selectedPath!));
                  }
                : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.parentBgColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                disabledBackgroundColor: const Color(0xFFE2E8F0),
                disabledForegroundColor: const Color(0xFF94A3B8),
              ),
              child:  Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.play_arrow_rounded, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    "Start Trip",
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Helper extension to show the dialog
extension StartTripDialogExtension on BuildContext {
  Future<void> showStartTripDialog({
    required String routeNumber,
    required String boardingPoint,
    required String droppingPoint,
    required String vehicleNumber,
    required String driverName,
    required Function(String selectedPath) onConfirm,
  }) {
    return showDialog<void>(
      context: this,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha:0.5),
      builder: (BuildContext context) {
        return StartTripConfirmationDialog(
          routeNumber: routeNumber,
          boardingPoint: boardingPoint,
          droppingPoint: droppingPoint,
          vehicleNumber: vehicleNumber,
          driverName: driverName,
          onConfirm: onConfirm,
        );
      },
    );
  }
}