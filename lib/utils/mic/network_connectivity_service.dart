import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/logger_service.dart';

class NetworkConnectivityService {
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  bool _isDialogShowing = false;
  bool _isInitialized = false;
  Timer? _delayTimer;
  BuildContext? _dialogContext; // Store dialog context separately

  void initialize(BuildContext context) {
    // Add delay to ensure MaterialApp is fully loaded
    _delayTimer = Timer(const Duration(seconds: 2), () {
      _isInitialized = true;
      // Check initial connectivity after delay
      _checkInitialConnectivity();
      
      // Listen to connectivity changes
      _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
        (List<ConnectivityResult> results) {
          _handleConnectivityChange(results);
        },
      );
    });
  }

  Future<void> _checkInitialConnectivity() async {
    try {
      final List<ConnectivityResult> results = await Connectivity().checkConnectivity();
      _handleConnectivityChange(results);
    } catch (e) {
      LoggerService.log('Error checking initial connectivity: $e');
    }
  }

  void _handleConnectivityChange(List<ConnectivityResult> results) {
    if (!_isInitialized) return;
    
    // Check if any of the results indicate connectivity
    bool hasConnection = results.any((result) => result != ConnectivityResult.none);
    
    LoggerService.log('Network connectivity changed: $results, hasConnection: $hasConnection');
    
    if (!hasConnection) {
      // Add small delay to ensure we have proper context
      Future.delayed(const Duration(milliseconds: 500), () {
        _showNoNetworkDialog();
      });
    } else {
      _hideNoNetworkDialog();
    }
  }

  void _showNoNetworkDialog() {
    if (_isDialogShowing || !_isInitialized) return;

    // Get context from global navigation key
    final BuildContext? context = LocalStorageKeyStrings.appNavKey.currentContext;
    if (context == null) {
      LoggerService.log('No current context available for network dialog');
      return;
    }

    // Check if context is still valid
    try {
      if (!context.mounted) {
        LoggerService.log('Context is not mounted');
        return;
      }
    } catch (e) {
      LoggerService.log('Context not ready for dialog: $e');
      // Retry after a delay
      Future.delayed(const Duration(seconds: 1), () {
        _showNoNetworkDialog();
      });
      return;
    }

    _isDialogShowing = true;
    LoggerService.log('Showing no network dialog');
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        // Store the dialog context for safe dismissal
        _dialogContext = dialogContext;
        
        return PopScope(
          canPop: false, // Prevent back button dismiss
          child: AlertDialog(
            backgroundColor: AppColors.backgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            content: Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Network icon with animation
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.wifi_off,
                      size: 48,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Title
                  const Text(
                    'No Internet Connection',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  
                  // Description
                  Text(
                    'Please check your internet connection and try again.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.white.withOpacity(0.8),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _checkConnectivityManually(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.parentBgColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Retry'),
                        ),
                      ),
                      // const SizedBox(width: 12),
                      // Expanded(
                      //   child: OutlinedButton.icon(
                      //     onPressed: () => _openNetworkSettings(),
                      //     style: OutlinedButton.styleFrom(
                      //       foregroundColor: AppColors.parentBgColor,
                      //       side: BorderSide(color: AppColors.parentBgColor),
                      //       padding: const EdgeInsets.symmetric(vertical: 12),
                      //       shape: RoundedRectangleBorder(
                      //         borderRadius: BorderRadius.circular(10),
                      //       ),
                      //     ),
                      //     icon: const Icon(Icons.settings, size: 18),
                      //     label: const Text('Settings'),
                      //   ),
                      // ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).then((_) {
      // Dialog was dismissed
      _isDialogShowing = false;
      _dialogContext = null;
    }).catchError((error) {
      LoggerService.log('Error showing dialog: $error');
      _isDialogShowing = false;
      _dialogContext = null;
    });
  }

  void _hideNoNetworkDialog() {
    if (!_isDialogShowing) return;
    
    try {
      // Use stored dialog context if available and valid
      if (_dialogContext != null && _dialogContext!.mounted) {
        Navigator.of(_dialogContext!).pop();
        LoggerService.log('Network dialog hidden using dialog context');
      } else {
        // Fallback to global context
        final BuildContext? context = LocalStorageKeyStrings.appNavKey.currentContext;
        if (context != null && context.mounted) {
          // Check if there's actually a dialog to pop
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
            LoggerService.log('Network dialog hidden using global context');
          } else {
            LoggerService.log('No dialog to pop in navigation stack');
          }
        } else {
          LoggerService.log('No valid context to hide dialog');
        }
      }
      
      _isDialogShowing = false;
      _dialogContext = null;
      
      // Show success message when connection is restored
      Future.delayed(const Duration(milliseconds: 300), () {
        _showConnectionRestoredMessage();
      });
      
    } catch (e) {
      LoggerService.log('Error hiding dialog: $e');
      _isDialogShowing = false;
      _dialogContext = null;
    }
  }

  void _showConnectionRestoredMessage() {
    final BuildContext? context = LocalStorageKeyStrings.appNavKey.currentContext;
    if (context == null) return;
    
    try {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.wifi, color: Colors.white),
                SizedBox(width: 8),
                Text('Internet connection restored'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      LoggerService.log('Error showing connection restored message: $e');
    }
  }

  Future<void> _checkConnectivityManually() async {
    try {
      final List<ConnectivityResult> results = await Connectivity().checkConnectivity();
      bool hasConnection = results.any((result) => result != ConnectivityResult.none);
      
      LoggerService.log('Manual connectivity check: $results, hasConnection: $hasConnection');
      
      if (hasConnection) {
        _hideNoNetworkDialog();
      } else {
        // Show a toast message if still no connection
        _showRetryMessage();
      }
    } catch (e) {
      LoggerService.log('Error in manual connectivity check: $e');
    }
  }

  void _showRetryMessage() {
    final BuildContext? context = LocalStorageKeyStrings.appNavKey.currentContext;
    if (context == null) return;
    
    try {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.wifi_off, color: Colors.white),
                SizedBox(width: 8),
                Text('Still no internet connection'),
              ],
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      LoggerService.log('Error showing retry message: $e');
    }
  }

  // void _openNetworkSettings() {
  //   try {
  //     // Close the dialog first using safe method
  //     _safeCloseDialog();
      
  //     // Add delay before showing settings instructions
  //     Future.delayed(const Duration(milliseconds: 300), () {
  //       _showSettingsInstructions();
  //     });
      
  //   } catch (e) {
  //     LoggerService.log('Error opening network settings: $e');
  //   }
  // }

  void _safeCloseDialog() {
    if (!_isDialogShowing) return;
    
    try {
      if (_dialogContext != null && _dialogContext!.mounted) {
        Navigator.of(_dialogContext!).pop();
        LoggerService.log('Dialog closed safely using dialog context');
      } else {
        final BuildContext? context = LocalStorageKeyStrings.appNavKey.currentContext;
        if (context != null && context.mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
          LoggerService.log('Dialog closed safely using global context');
        }
      }
    } catch (e) {
      LoggerService.log('Error safely closing dialog: $e');
    } finally {
      _isDialogShowing = false;
      _dialogContext = null;
    }
  }

  // void _showSettingsInstructions() {
  //   final BuildContext? context = LocalStorageKeyStrings.appNavKey.currentContext;
  //   if (context == null) return;
    
  //   try {
  //     if (context.mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: const Column(
  //             mainAxisSize: MainAxisSize.min,
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Row(
  //                 children: [
  //                   Icon(Icons.settings, color: Colors.white),
  //                   SizedBox(width: 8),
  //                   Text('To enable network:', style: TextStyle(fontWeight: FontWeight.bold)),
  //                 ],
  //               ),
  //               SizedBox(height: 8),
  //               Text('1. Open device Settings'),
  //               Text('2. Go to Wi-Fi or Mobile Data'),
  //               Text('3. Turn on your connection'),
  //               Text('4. Return to the app'),
  //             ],
  //           ),
  //           backgroundColor: Colors.blue,
  //           duration: const Duration(seconds: 6),
  //           behavior: SnackBarBehavior.floating,
  //           shape: RoundedRectangleBorder(
  //             borderRadius: BorderRadius.circular(10),
  //           ),
  //           action: SnackBarAction(
  //             label: 'Got it',
  //             textColor: Colors.white,
  //             onPressed: () {
  //               ScaffoldMessenger.of(context).hideCurrentSnackBar();
  //             },
  //           ),
  //         ),
  //       );
  //     }
  //   } catch (e) {
  //     LoggerService.log('Error showing settings instructions: $e');
  //   }
  // }

  void dispose() {
    _delayTimer?.cancel();
    if (_isInitialized) {
      _connectivitySubscription.cancel();
    }
    
    // Clean up dialog state
    if (_isDialogShowing) {
      _safeCloseDialog();
    }
    
    _isInitialized = false;
    _dialogContext = null;
  }}