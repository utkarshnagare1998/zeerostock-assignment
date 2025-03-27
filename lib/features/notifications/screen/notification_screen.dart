import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../widget/all_notification.dart';
import '../widget/need_action.dart';
import '../widget/pending_notification.dart';
import '../widget/unread_notification.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> tabs = ["All", "Need Action", "Unread", "Pending"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabs.length, vsync: this);
    // _tabController.addListener(() {});
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          const Column(
            children: [
              BackgroundImageWidget(
                mobileHeightFactor: 0.25,
                webHeight: 0.2,
                imagePath: AppImages.dashboardScreenBgImage,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HcNormalAppbarWidget(title: 'Notification'),
                20.height,
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.cardBackgroundColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        20.height,
                        TabBar(
                          controller: _tabController,
                          isScrollable: true,

                          dividerHeight: 0.0,
                          tabAlignment: TabAlignment.start,
                          indicator:
                              const BoxDecoration(), // No default indicator
                          onTap: (index) => setState(() {}),
                          tabs: tabs.asMap().entries.map((entry) {
                            int index = entry.key;
                            String label = entry.value;
                            bool isSelected = _tabController.index == index;
                            return Tab(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.parentBgColor
                                      : AppColors.black.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: Text(
                                  label,
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: isSelected
                                        ? AppColors.white
                                        : AppColors.white,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10, right: 10),
                            child: TabBarView(
                                controller: _tabController,
                                children: const [
                                  AllNotification(),
                                  NeedAction(),
                                  UnreadNotification(),
                                  PendingNotification(),
                                ]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
