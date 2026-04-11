

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/captcha_controller.dart';

class RecaptchaWidget extends StatelessWidget {
  const RecaptchaWidget({super.key});
  static Future<void> showCaptchaDialog(
    BuildContext context, {
    void Function(String token)? onCompleted,
  }) async {
    final CaptchaController controller = Get.find<CaptchaController>();
    await controller.showCaptchaDialog(
      context: context,
      onCompleted: onCompleted,
    );
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}




