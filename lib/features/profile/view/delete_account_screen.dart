import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/constants/regex_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/themes/app_text_style.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/networks/app_interceptor.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  bool _isDeleteEnabled = false;
  bool _isLoading = false;
  final TextEditingController _confirmationController = TextEditingController();
  final String _deleteConfirmationText = "DELETE";

  @override
  void initState() {
    super.initState();
    _confirmationController.addListener(_checkDeleteEnabled);
  }

  @override
  void dispose() {
    _confirmationController.dispose();
    super.dispose();
  }

  void _checkDeleteEnabled() {
    setState(() {
      _isDeleteEnabled = _confirmationController.text.trim().toUpperCase() == _deleteConfirmationText;
    });
  }

  Widget _buildWarningItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.parentBgColor, size: 20),
          12.width,
          Expanded(
            child: Text(
              text,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningContainer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.parentBgColor.withValues(alpha:0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.parentBgColor.withValues(alpha:00.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, 
                   color: AppColors.parentBgColor, size: 24),
              8.width,
              Text(
                "WARNING",
                style: AppTextStyle.veryLargeHeader.copyWith(
                  color: AppColors.parentBgColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          16.height,
          Text(
            "This action cannot be undone. Once deleted:",
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          12.height,
          _buildWarningItem(
            Icons.person_remove,
            "Your account will be permanently deleted",
          ),
          _buildWarningItem(
            Icons.data_usage,
            "All your personal data will be erased",
          ),
          _buildWarningItem(
            Icons.history,
            "Your booking history will be lost",
          ),
          _buildWarningItem(
            Icons.settings,
            "All preferences and settings will be removed",
          ),
          _buildWarningItem(
            Icons.block,
            "You won't be able to recover this account",
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Confirmation Required",
            style: AppTextStyle.veryLargeHeader.copyWith(
              color: AppColors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          12.height,
          Text(
            'Type "$_deleteConfirmationText" to confirm deletion:',
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 14,
            ),
          ),
          12.height,
          TextField(
            controller: _confirmationController,
            cursorColor:AppColors.parentBgColor,
             inputFormatters: [
              FilteringTextInputFormatter.deny(RegexStrings.space),
            ],
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 16,
            ),
            decoration: InputDecoration(
              hintText: "Type DELETE here",
              hintStyle: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.textGreyColor.withValues(alpha:00.7),
                fontSize: 14,
              ),
               
              filled: true,
              fillColor: AppColors.backgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.textGreyColor.withValues(alpha:00.3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.textGreyColor.withValues(alpha:00.3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.parentBgColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showFinalConfirmationDialog() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Row(
            children: [
              const Icon(Icons.delete_forever, 
                   color: AppColors.parentBgColor, size: 28),
              8.width,
              Expanded(
                child: Text(
                  "Final Confirmation",
                  style: AppTextStyle.veryLargeHeader.copyWith(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Are you absolutely sure you want to permanently delete your account?",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
              16.height,
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.parentBgColor.withValues(alpha:00.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.parentBgColor.withValues(alpha:00.3)),
                ),
                child: Text(
                  "This action is irreversible and cannot be undone.",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.parentBgColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                "Cancel",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 16,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.parentBgColor,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "Delete Forever",
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _deleteAccount();
    }
  }

  Future<void> _deleteAccount() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate API call for account deletion
      await Future.delayed(const Duration(seconds: 2));
      
      // Clear all local storage
      await logout();
      
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Account deleted successfully",
              style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.white),
            ),
            backgroundColor: AppColors.parentBgColor,
            duration: const Duration(seconds: 2),
          ),
        );
        
        // Navigate to splash screen
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.splash);
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Failed to delete account. Please try again.",
              style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.white),
            ),
            backgroundColor: AppColors.parentBgColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => LocalStorageKeyStrings.appNavKey.currentContext?.pop(),
        ),
        title: Text(
          "Delete Account",
          style: AppTextStyle.veryLargeHeader.copyWith(
            color: AppColors.white,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Text(
              "Delete Your Account",
              style: AppTextStyle.veryLargeHeader.copyWith(
                color: AppColors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            8.height,
            Text(
              "We're sorry to see you go. Please read the information below carefully.",
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.textGreyColor,
                fontSize: 16,
              ),
            ),
            24.height,
            _buildWarningContainer(),
            24.height,
            _buildConfirmationSection(),
            32.height,
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isDeleteEnabled && !_isLoading 
                    ? _showFinalConfirmationDialog 
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isDeleteEnabled 
                      ? AppColors.parentBgColor  
                      : AppColors.textGreyColor.withValues(alpha:00.3),
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: _isDeleteEnabled ? 2 : 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: AppColors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        "Delete My Account",
                        style: AppTextStyle.veryLargeHeader.copyWith(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            16.height,
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: _isLoading ? null : () => LocalStorageKeyStrings.appNavKey.currentContext?.pop(),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.textGreyColor.withValues(alpha:00.5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  "Cancel",
                  style: AppTextStyle.veryLargeHeader.copyWith(
                    color: AppColors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
          
        ),
        ),
      ),
    );
  }
}
