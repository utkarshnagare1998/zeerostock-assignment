import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

launchWebUrl(url) async {
  String pageUrl;
  if (url.startsWith("https://")) {
    pageUrl = url;
  } else {
    pageUrl = "https://$url";
  }
  Uri uri = Uri.parse(pageUrl);
  if (await canLaunchUrl(uri)) {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication
          // forceWebView: true,
          // enableJavaScript: true,
          // forceSafariVC: true,
          );
    } catch (e) {
      if (kDebugMode) {
        debugPrint("====>>>$e");
      }
    }
  } else {
    throw 'Could not launch $pageUrl';
  }
}
