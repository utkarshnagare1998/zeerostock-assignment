import 'package:flutter/cupertino.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/enum_constant.dart';
import 'empty_notification_widget.dart';
import 'notification_card_widget.dart';

class AllNotification extends StatelessWidget {
  const AllNotification({super.key});

  @override
  Widget build(BuildContext context) {
    // return ListView.separated(
    //   itemCount: notificationData.length,
    //   shrinkWrap: true,
    //   padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 25),
    //   itemBuilder: (context, count) {
    //     var data = notificationData[count];
    //     return NotificationCard(
    //       notificationType: data['notificationType'],
    //       bgColor: data['bgColor'],
    //       placeholderBgColor: data['placeHolderBgColor'],
    //       borderColor: data['borderColor'],
    //       clockIn: data['clockIn'],
    //       ignore: data['ignore'],
    //     );
    //   },
    //   separatorBuilder: (BuildContext context, int index) {
    //     return 20.height;
    //   },
    // );
    return EmptyNotificationWidget();
  }
}

List notificationData = [
  {
    "notificationType": NotificationType.missed,
    "bgColor": AppColors.black.withOpacity(0.2),
    "placeHolderBgColor": AppColors.redColorDark,
    "borderColor": null,
    "clockIn": () {},
    "ignore": () {},
  },
  {
    "notificationType": NotificationType.assigned,
    "bgColor": AppColors.black.withOpacity(0.2),
    "placeHolderBgColor": AppColors.blueColor,
    "borderColor": null,
    "clockIn": null,
    "ignore": null,
  },
  {
    "notificationType": NotificationType.assigned,
    "bgColor": AppColors.black.withOpacity(0.2),
    "placeHolderBgColor": AppColors.buttonBlueDark,
    "borderColor": null,
    "clockIn": null,
    "ignore": null,
  },
  {
    "bgColor": AppColors.black.withOpacity(0.2),
    "placeHolderBgColor": AppColors.buttonBlueDark,
    "borderColor": null,
    "clockIn": null,
    "ignore": null,
  }
];
