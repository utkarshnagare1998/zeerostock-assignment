import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../themes/app_text_style.dart';

class WebToastNotificationService {
  static final GlobalKey<OverlayState> overlayKey = GlobalKey<OverlayState>();
  static OverlayEntry? _currentOverlay;
  
  static void showNotificationToast({
    required String title,
    required String body,
    String? iconUrl,
    Duration duration = const Duration(seconds: 5),
    VoidCallback? onTap,
    VoidCallback? onClose,
  }) {
    if (!kIsWeb) return;
    
    _removeCurrentToast();
    
    final overlay = overlayKey.currentState ?? 
                   Navigator.of(overlayKey.currentContext!).overlay;
    
    _currentOverlay = OverlayEntry(
      builder: (context) => WebNotificationToast(
        title: title,
        body: body,
        iconUrl: iconUrl,
        onTap: onTap,
        onClose: () {
          _removeCurrentToast();
          onClose?.call();
        },
        duration: duration,
      ),
    );
    
    overlay?.insert(_currentOverlay!);
  }
  
  static void _removeCurrentToast() {
    _currentOverlay?.remove();
    _currentOverlay = null;
  }
}

class WebNotificationToast extends StatefulWidget {
  final String title;
  final String body;
  final String? iconUrl;
  final VoidCallback? onTap;
  final VoidCallback? onClose;
  final Duration duration;
  
  const WebNotificationToast({
    super.key,
    required this.title,
    required this.body,
    this.iconUrl,
    this.onTap,
    this.onClose,
    required this.duration,
  });
  
  @override
  State<WebNotificationToast> createState() => _WebNotificationToastState();
}

class _WebNotificationToastState extends State<WebNotificationToast>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _opacityAnimation;
  
  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      reverseDuration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0), 
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInBack,
    ));
    
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    // Start animation
    _animationController.forward();
    
    // Auto dismiss after duration
    Future.delayed(widget.duration, () {
      if (mounted) {
        _dismiss();
      }
    });
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  
  void _dismiss() async {
    await _animationController.reverse();
    widget.onClose?.call();
  }
  
  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 20,
      right: 20,
      child: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _opacityAnimation,
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(12),
            child: GestureDetector(
              onTap: widget.onTap,
              child: Container(
                width: 350,
                constraints: const BoxConstraints(
                  maxWidth: 350,
                  minHeight: 80,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey.shade200,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha:0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Progress indicator
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, child) {
                          return LinearProgressIndicator(
                            value: 1 - _animationController.value,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).primaryColor.withValues(alpha:0.3),
                            ),
                            minHeight: 3,
                          );
                        },
                      ),
                    ),
                    
                    // Main content
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // App icon or notification icon
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor.withValues(alpha:0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: widget.iconUrl != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      widget.iconUrl!,
                                      width: 40,
                                      height: 40,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Icon(
                                          Icons.notifications,
                                          color: Theme.of(context).primaryColor,
                                          size: 20,
                                        );
                                      },
                                    ),
                                  )
                                : Icon(
                                    Icons.notifications,
                                    color: Theme.of(context).primaryColor,
                                    size: 20,
                                  ),
                          ),
                          
                          const SizedBox(width: 12),
                          
                          // Text content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.title,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                4.height,
                                Text(
                                  widget.body,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                    height: 1.3,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: _dismiss,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
