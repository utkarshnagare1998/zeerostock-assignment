import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../logger_service.dart';

Future<void> launchWebUrl(String url) async {
  String pageUrl;
  if (url.startsWith("https://") || url.startsWith("http://")) {
    pageUrl = url;
  } else {
    pageUrl = "https://$url";
  }
  
  final Uri uri = Uri.parse(pageUrl);
  
  try {
    if (await canLaunchUrl(uri)) {
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      
      if (!launched) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      }
    } else {
      throw 'Could not launch $pageUrl';
    }
  } catch (e) {
    if (kDebugMode) {
      LoggerService.log("Error launching URL: $e");
    }
    
    try {
      await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
      );
    } catch (secondError) {
      if (kDebugMode) {
        LoggerService.log("Second attempt failed: $secondError");
      }
      throw 'Could not launch $pageUrl';
    }
  }
}