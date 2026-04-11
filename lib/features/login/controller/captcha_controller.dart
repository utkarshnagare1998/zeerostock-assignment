import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../utils/constants/app_colors.dart';

class CaptchaController extends GetxController {
  static const String  siteKey = "6Ld9rpssAAAAAIlubK6282FkwOruK94GbcHKVwwA";

  bool _isVerifying = false;
  bool get isVerifying => _isVerifying;

  bool _isVerifiedSuccessfully = false;
  bool get isVerifiedSuccessfully => _isVerifiedSuccessfully;

  String? _captchaToken;
  String? get captchaToken => _captchaToken;

  final String verifyStateId = "captcha_verify_state";
  final String tokenId = "captcha_token";

  void Function(String token)? onCaptchaCompleted;
  Future<void> showCaptchaDialog({
    required BuildContext context,
    void Function(String token)? onCompleted,
  }) async {
    if (kIsWeb) return;
    FocusManager.instance.primaryFocus?.unfocus();
    SystemChannels.textInput.invokeMethod('TextInput.hide');
    onCaptchaCompleted = onCompleted;
    _isVerifying = false;
    _isVerifiedSuccessfully = false;
    update([verifyStateId]);

    final webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.transparent)
      ..addJavaScriptChannel(
        'CaptchaChannel',
        onMessageReceived: (JavaScriptMessage message) {
          final result = message.message;
          if (result == "error" || result == "expired") {
            _onErrorOrExpired();
          } else {
            _onTokenReceived(result, context);
          }
        },
      )
      ..loadHtmlString(_getCaptchaHtml(), baseUrl: 'https://localhost');

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: AppColors.transparent,
      builder: (dialogContext) {
        final screenSize = MediaQuery.of(context).size;
        final dialogWidth = (screenSize.width * 0.88).clamp(310.0, 340.0);
        final dialogHeight = screenSize.height * 0.58;

        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          elevation: 0,
          backgroundColor: AppColors.transparent,
          surfaceTintColor: AppColors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: GetBuilder<CaptchaController>(
            id: verifyStateId,
            builder: (ctrl) {
              if (ctrl.isVerifying) return _buildVerifyingContent(dialogWidth);
              if (ctrl.isVerifiedSuccessfully) return _buildVerifiedContent(dialogWidth);
              
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 55),
                    child: Container(
                      height: dialogHeight,
                      width: dialogWidth,
                      decoration: BoxDecoration(
                        color: AppColors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: WebViewWidget(controller: webViewController),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
    onCaptchaCompleted = null;
  }
  void _onTokenReceived(String token, BuildContext context) {
    _isVerifying = true;
    update([verifyStateId]);

    Future.delayed(const Duration(milliseconds: 1200), () {
      _captchaToken = token;
      _isVerifying = false;
      _isVerifiedSuccessfully = true;
      update([verifyStateId, tokenId]);

      Future.delayed(const Duration(milliseconds: 900), () {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
        final cb = onCaptchaCompleted;
        onCaptchaCompleted = null;
        cb?.call(token); 
      });
    });
  }

  void _onErrorOrExpired() {
    _captchaToken = null;
    _isVerifying = false;
    _isVerifiedSuccessfully = false;
    onCaptchaCompleted = null;
    update([verifyStateId, tokenId]);
  }
  Widget _buildVerifyingContent(double width) {
    return Container(
      height: 180,
      width: width,
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 36,
              height: 36,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00C9A7)),
              ),
            ),
           14.height,
            const Text(
              "Verifying...",
              style: TextStyle(
                color: AppColors.disabledBackgroundColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerifiedContent(double width) {
    return Container(
      height: 180,
      width: width,
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child:  Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_rounded,
                color: AppColors.parentBgColor, size: 52),
            12.height,
             Text(
              "Verified!",
              style: AppTextStyle.mediumNormalText.copyWith(
                 color: AppColors.parentBgColor,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCaptchaHtml() {
    return """
<!DOCTYPE html>
<html lang="en">
  <head>
    <title>reCAPTCHA</title>
    <script src="https://www.google.com/recaptcha/api.js" async defer></script>
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <style>
      html, body {
        margin: 0;
        padding: 0;
        width: 100%;
        height: 100%;
        background-color: transparent !important;
        display: flex;
        justify-content: center;
        align-items: center;
        overflow: hidden;
      }
      .g-recaptcha {
        display: flex;
        justify-content: center;
        align-items: center;
      }
    </style>
  </head>
  <body>
    <div class="g-recaptcha"
         data-sitekey="$siteKey"
         data-callback="onSuccess"
         data-expired-callback="onExpired"
         data-error-callback="onError">
    </div>
    <script>
      function onSuccess(token) {
        if (window.CaptchaChannel) window.CaptchaChannel.postMessage(token);
      }
      function onExpired() {
        if (window.CaptchaChannel) window.CaptchaChannel.postMessage("expired");
      }
      function onError() {
        if (window.CaptchaChannel) window.CaptchaChannel.postMessage("error");
      }
    </script>
  </body>
</html>
""";
  }


  void reset() {
    _captchaToken = null;
    _isVerifying = false;
    _isVerifiedSuccessfully = false;
    onCaptchaCompleted = null;
    update([verifyStateId, tokenId]);
  }
}
