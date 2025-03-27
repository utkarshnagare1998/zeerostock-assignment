import 'package:flutter/cupertino.dart';

import 'empty_notification_widget.dart';

class UnreadNotification extends StatelessWidget {
  const UnreadNotification({super.key});

  @override
  Widget build(BuildContext context) {
     return const Center(
      child:EmptyNotificationWidget(),
    );
  }
}