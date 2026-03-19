import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';

class AppLottieLoader extends StatelessWidget {
  const AppLottieLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return ColorFiltered(
      colorFilter: const ColorFilter.mode(
          AppColors.parentBgColor, BlendMode.srcIn),
      child: SizedBox(
        width: 160,
        height: 160,
        child: Lottie.asset(
          'assets/lottie/app_lottie_loader.json',
          repeat: true,
          reverse: true,
          animate: true,
        ),
      ),
    );
  }
}
