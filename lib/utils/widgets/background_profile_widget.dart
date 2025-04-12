import 'dart:io';
import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../constants/app_colors.dart';

class BackgroundProfileWidget extends StatelessWidget {
  final Widget? headerWidget;
  final Widget bodyWidget;
  final EdgeInsetsGeometry? margin;
  final Color? parentBgColor;
  final String? backgroundImageUrl;
  final String defaultNetworkImage;

  const BackgroundProfileWidget({
    super.key,
    this.headerWidget,
    required this.bodyWidget,
    this.margin,
    this.parentBgColor = Colors.white,
    this.backgroundImageUrl,
    this.defaultNetworkImage = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSAzBE_P3rPclK8gJnC-y1Mq7kNOvyL8yUHlg&s",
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
          decoration: BoxDecoration(
            image: DecorationImage(
              image: _getBackgroundImage(),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.2),
                BlendMode.darken,
              ),
            ),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(24.0),
              bottomRight: Radius.circular(24.0),
            ),
          ),
        ),
        Column(
          children: [
            30.height,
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

  ImageProvider _getBackgroundImage() {
    try {
      if (backgroundImageUrl != null && backgroundImageUrl!.isNotEmpty && backgroundImageUrl != "null") {
        if (backgroundImageUrl!.startsWith("http")) {
          return NetworkImage(backgroundImageUrl!);
        } else {
          // Check if file exists before using it
          File imageFile = File(backgroundImageUrl!);
          if (imageFile.existsSync()) {
            return FileImage(imageFile);
          }
        }
      }
      // Return default NETWORK image if URL is invalid or file doesn't exist
      return NetworkImage(defaultNetworkImage);
    } catch (e) {
      // Fallback to default network image in case of any error
      return NetworkImage(defaultNetworkImage);
    }
  }
}