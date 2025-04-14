import 'package:flutter/cupertino.dart';

import 'empty_notification_widget.dart';

class PendingNotification extends StatelessWidget {
  const PendingNotification({super.key});

  @override
  Widget build(BuildContext context) {
     return const Center(
      child: EmptyNotificationWidget(),
    );
  }
}