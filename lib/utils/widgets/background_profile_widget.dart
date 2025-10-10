import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:office_book_app/features/profile/model/profile_user_model.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../constants/app_colors.dart';
import '../constants/app_images.dart';

class BackgroundProfileWidget extends StatelessWidget {
  final Widget? headerWidget;
  final Widget bodyWidget;
  final EdgeInsetsGeometry? margin;
  final Color? parentBgColor;
  final String? backgroundImageUrl;
  final String defaultNetworkImage;
  final String? gender;

  const BackgroundProfileWidget({
    super.key,
    this.headerWidget,
    required this.bodyWidget,
    this.margin,
    this.parentBgColor = Colors.white,
    this.backgroundImageUrl,
    this.defaultNetworkImage =
        "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSAzBE_P3rPclK8gJnC-y1Mq7kNOvyL8yUHlg&s",
    this.gender,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Container(
          height: MediaQuery.sizeOf(context).height,
          decoration: BoxDecoration(
            color: parentBgColor,
          ),
        ),
        Container(
          height: MediaQuery.sizeOf(context).height * 0.4,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(24.0),
              bottomRight: Radius.circular(24.0),
            ),
            color: AppColors.backgroundColor,
          ),
          child: _buildBackgroundImage(),
        ),
        Column(
          children: [
            if (!kIsWeb) 30.height,
            headerWidget ?? const SizedBox.shrink(),
            Expanded(
              child: Container(
                margin: margin ??
                    EdgeInsets.only(
                      top: MediaQuery.of(context).size.height * 0.2 -
                          MediaQuery.of(context).padding.top,
                    ),
                padding: const EdgeInsets.all(20.0),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8.0,
                      spreadRadius: 2.0,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: bodyWidget,
              ),
            )
          ],
        ),
      ],
    );
  }

 Widget _buildBackgroundImage() {
  try {
      if (backgroundImageUrl != null && backgroundImageUrl!.isNotEmpty && backgroundImageUrl != "null") {
      if (backgroundImageUrl!.startsWith("http")) {
        return CachedNetworkImage(
          imageUrl: backgroundImageUrl!,
          fit: BoxFit.cover,
          placeholder: (context, url) => _buildLoadingIndicator(),
          errorWidget: (context, url, error) =>
              _buildGenderBasedDefaultImage(),
          imageBuilder: (context, imageProvider) => Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24.0),
                bottomRight: Radius.circular(24.0),
              ),
              image: DecorationImage(
                image: imageProvider,
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.2),
                  BlendMode.darken,
                ),
              ),
            ),
          ),
        );
      } else {
        File imageFile = File(backgroundImageUrl!);
        if (imageFile.existsSync()) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24.0),
                bottomRight: Radius.circular(24.0),
              ),
              image: DecorationImage(
                image: FileImage(imageFile),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.2),
                  BlendMode.darken,
                ),
              ),
            ),
          );
        }
      }
    }

    return _buildGenderBasedDefaultImage();
  } catch (e) {
    return _buildGenderBasedDefaultImage();
  }
}

Widget _buildGenderBasedDefaultImage() {
  final String? g = gender?.toLowerCase().trim();

  if (g == 'female' || g == 'f') {
    return _buildAssetImage(AppImages.defaultGirlImage);
  } else if (g == 'male' || g == 'm') {
    return _buildAssetImage(AppImages.defaultBoyImage);
  } else {
    // For "other" or null gender
    return _buildNetworkImage(
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSAzBE_P3rPclK8gJnC-y1Mq7kNOvyL8yUHlg&s",
    );
  }
}

  Widget _buildNetworkImage(String imageUrl) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => _buildLoadingIndicator(),
      errorWidget: (context, url, error) => const Center(
        child: Icon(Icons.error, color: Colors.red, size: 48),
      ),
      imageBuilder: (context, imageProvider) => Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(24.0),
            bottomRight: Radius.circular(24.0),
          ),
          image: DecorationImage(
            image: imageProvider,
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.2),
              BlendMode.darken,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAssetImage(String assetPath) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24.0),
          bottomRight: Radius.circular(24.0),
        ),
        image: DecorationImage(
          image: AssetImage(assetPath),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.2),
            BlendMode.darken,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.transparent,
        strokeWidth: 3,
      ),
    );
  }
}