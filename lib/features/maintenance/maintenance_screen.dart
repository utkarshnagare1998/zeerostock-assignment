import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../utils/constants/app_colors.dart';
import '../../utils/extension/sized_box_extension.dart';
import '../../utils/networks/end_point.dart';
import '../../utils/networks/toast_services/toast_services.dart';
import '../../utils/themes/app_text_style.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  bool _isLoading = false;

  Future<void> _checkHealth() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await Dio().get(EndPoint.healthCheckUrl);

      if (mounted) Navigator.of(context, rootNavigator: true).pop();

      if (response.statusCode != 502 && response.statusCode != 503) {
        if (mounted) {
          context.pop();
        }
      } else {
        _showMaintenanceMessage();
      }
    } on DioException catch (e) {
      if (mounted) Navigator.of(context, rootNavigator: true).pop(); 

      if (e.response == null || 
          e.response?.statusCode == 502 || 
          e.response?.statusCode == 503) {
        _showMaintenanceMessage();
      } else {
        if (mounted) {
          context.pop();
        }
      }
    } catch (e) {
      ToastServices.error('Error', e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showMaintenanceMessage() {
    ToastServices.warning('Maintenance',
        'Server is still under maintenance. Please try again later.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.parentBgColor,
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 30),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.parentBgColor,
              AppColors.parentBgColor.withValues(alpha: 0.8),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha:0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.settings_suggest_rounded,
                size: 80,
                color: AppColors.white,
              ),
            ),
            40.height,
            Text(
              'Under Maintenance',
              textAlign: TextAlign.center,
              style: AppTextStyle.largeHeader.copyWith(
                color: AppColors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            16.height,
            Text(
              'We are currently performing scheduled maintenance to improve your experience. We will be back shortly!',
              textAlign: TextAlign.center,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white.withValues(alpha:0.7),
                height: 1.5,
              ),
            ),
            50.height,
            ElevatedButton(
              onPressed: _isLoading ? null : _checkHealth,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.parentBgColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 5,
                minimumSize: const Size(180, 50),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.parentBgColor,
                      ),
                    )
                  : Text(
                      'Try Again',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.parentBgColor,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}