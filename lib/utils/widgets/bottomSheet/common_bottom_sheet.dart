import 'package:flutter/material.dart';

import '../../constants/local_storage_key_strings.dart';

class CommonBottomSheet {
  static void show({
    required Widget body,
    bool isDismissible = true,
    bool enableDrag = true,
    BoxConstraints? constraints
  }) {
    showModalBottomSheet(
      constraints: constraints,
      context: LocalStorageKeyStrings.appNavKey.currentContext!,
      isScrollControlled: true,
      isDismissible: isDismissible,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return body;
      },
    );
  }

  static hideBottomSheet() {
    Navigator.pop(LocalStorageKeyStrings.appNavKey.currentContext!);
  }
}
