import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:office_book_app/features/profile/model/profile_user_model.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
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
  final String? firstName;
  final String? lastName;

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
    this.firstName,
    this.lastName,
  });
  String _getUserInitials() {
    try {
      final fName = firstName?.trim() ?? '';
      final lName = lastName?.trim() ?? '';
      if (fName.isNotEmpty && lName.isNotEmpty) {
        return (fName[0] + lName[0]).toUpperCase();
      } else if (fName.isNotEmpty) {
        return fName.substring(0, 1).toUpperCase();
      } else if (lName.isNotEmpty) {
        return lName.substring(0, 1).toUpperCase();
      }
    } catch (e) {
      return "OB";
    }
    return "OB";
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      top: false,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            height: MediaQuery.sizeOf(context).height,
            color: parentBgColor,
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
      ),
    );
  }

 Widget _buildBackgroundImage() {  try {
      if (backgroundImageUrl != null &&
          backgroundImageUrl!.isNotEmpty &&
          backgroundImageUrl != "null") {
        if (backgroundImageUrl!.startsWith("http")) {
          return CachedNetworkImage(
            imageUrl: backgroundImageUrl!,
            fit: BoxFit.cover,
            placeholder: (context, url) => _buildLoadingIndicator(),
            errorWidget: (context, url, error) => _buildInitialsOrDefaultImage(),
            imageBuilder: (context, imageProvider) => Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24.0),
                  bottomRight: Radius.circular(24.0),
                ),
                image: DecorationImage(
                  image: imageProvider,
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withOpacity(0.25),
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
                  alignment: Alignment.bottomCenter,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withOpacity(0.25),
                    BlendMode.darken,
                  ),
                ),
              ),
            );
          }
        }
      }
      return _buildInitialsOrDefaultImage();
    } catch (e) {
      return _buildInitialsOrDefaultImage();
    }
  }

  Widget _buildInitialsOrDefaultImage() {
    final initials = _getUserInitials();
    if (initials != "OB") {
      return _buildInitialsWidget(initials);
    }
    return _buildNetworkImage(defaultNetworkImage);
  }

  Widget _buildInitialsWidget(String initials) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(24.0),
              bottomRight: Radius.circular(24.0),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.backgroundColor.withOpacity(0.9),
                AppColors.backgroundColor,
              ],
            ),
          ),
        ),

        Positioned(
          bottom: 135,
          child: Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.25),
              border: Border.all(
                color: Colors.white.withOpacity(0.4),
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Text(
                initials,
                style: AppTextStyle.mediumHeader.copyWith(
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 4,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNetworkImage(String imageUrl) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => _buildLoadingIndicator(),
      errorWidget: (context, url, error) => const Center(child: 
      Icon(Icons.error, color: Colors.red, size: 48)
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
            alignment: Alignment.bottomCenter,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.2),
              BlendMode.darken,
            ),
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