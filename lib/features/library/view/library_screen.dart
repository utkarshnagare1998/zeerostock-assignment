// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/library_controller.dart';
import '../widget/custom_search_widget.dart';
import 'tabbar_view_widgets/all_book_widget.dart';
import 'tabbar_view_widgets/issued_book_widget.dart';
import 'tabbar_view_widgets/reserve_book_tab_widget.dart';

class LibraryScreen extends StatefulWidget with BackNavigationHandler {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen>
    with TickerProviderStateMixin{
  late TabController _tabController;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    final controller = Get.find<LibraryController>();

   _tabController = TabController(length: 3, vsync: this);

_tabController.addListener(() {
  controller.onTabChanged(_tabController.index);
});


controller.onTabChanged(0);

  }


  @override
  void dispose() {
    if (_tabController.hasListeners) {
      _tabController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.find<LibraryController>();
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();

    // Check permissions for different tabs
    final bool canViewAllBooks =
        bottomNavController.hasPermissionAction('BK', 'read');
    final bool canViewReservedBooks =
        bottomNavController.hasPermissionAction('RB', 'read') ||
            bottomNavController.hasPermissionAction('BK', 'read');
    final bool canViewIssuedBooks =
        bottomNavController.hasPermissionAction('IB', 'read') ||
            bottomNavController.hasPermissionAction('BK', 'read');

    // Create list of available tabs based on permissions
    List<Widget> availableTabs = [];
    List<Widget> availableTabViews = [];

    if (canViewAllBooks) {
      availableTabs.add(
        Tab(
          child: Text(
            'All Books',
            style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.white),
          ),
        ),
      );
      availableTabViews.add(AllBooksTabWidget(controller: controller));
    }

    if (canViewIssuedBooks) {
      availableTabs.add(
        Tab(
          child: Text(
            'Issued Books',
            style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.white),
          ),
        ),
      );
      availableTabViews.add(IssuedBooksTabWidget(controller: controller));
    }

    if (canViewReservedBooks) {
      availableTabs.add(
        Tab(
          child: Text(
            'Reserved',
            style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.white),
          ),
        ),
      );
      availableTabViews.add(ReservedBooksTabWidget(controller: controller));
    }
    // If no permissions available, show access denied
    if (availableTabs.isEmpty) {
      return PopScope(
        canPop: false,
        onPopInvoked: (bool didPop) async {
          if (didPop) return;

          bool shouldExit = await widget.handleBackPress(context);
          if (shouldExit && context.mounted) {
            Navigator.of(context).pop();
          }
        },
        child: Scaffold(
          key: scaffoldKey,
          backgroundColor: AppColors.backgroundColor,
          drawer: const CustomDrawer(),
          body: Stack(
            children: [
              Column(
                children: [
                  const BackgroundImageWidget(
                    mobileHeightFactor: 0.25,
                    webHeight: 0.2,
                    imagePath: AppImages.dashboardScreenBgImage,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_outline,
                          size: 64,
                          color: AppColors.white.withOpacity(0.7),
                        ),
                        20.height,
                        Text(
                          'Access Denied',
                          style: AppTextStyle.mediumHeader.copyWith(
                            fontSize: 24,
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        10.height,
                        Text(
                          'You don\'t have permission to access the Library.',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 16,
                            color: AppColors.white.withOpacity(0.8),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 20, bottom: 20),
                    child: FooterWidget(getStart: false),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UserHeaderWidget(
                      scaffoldKey: scaffoldKey,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    _tabController = TabController(
      length: availableTabs.length,
      vsync: this,
      initialIndex:
          _currentTabIndex < availableTabs.length ? _currentTabIndex : 0,
    );

    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (didPop) return;

        bool shouldExit = await widget.handleBackPress(context);
        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: DefaultTabController(
        length: availableTabs.length,
        child: Builder(
          builder: (context) {
            final TabController tabController =
                DefaultTabController.of(context);

            tabController.addListener(() {
              if (!tabController.indexIsChanging) {
                _currentTabIndex = tabController.index;
              }
            });

            return Scaffold(
              resizeToAvoidBottomInset: false,
              key: scaffoldKey,
              backgroundColor: AppColors.backgroundColor,
              drawer: const CustomDrawer(),
              body: Stack(
                children: [
                  Column(
                    children: [
                      const BackgroundImageWidget(
                        mobileHeightFactor: 0.25,
                        webHeight: 0.2,
                        imagePath: AppImages.dashboardScreenBgImage,
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            if (availableTabs.length > 1)
                              Container(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  color: AppColors.backgroundColor,
                                  borderRadius: BorderRadius.circular(25),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.3),
                                      spreadRadius: 1,
                                      blurRadius: 5,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: TabBar(
                                 onTap: (index) {
                                 _currentTabIndex = index;          
                                  controller.onTabChanged(index);   
                                    },
                                  indicator: BoxDecoration(
                                    borderRadius: BorderRadius.circular(25),
                                    color: AppColors.parentBgColor,
                                  ),
                                  labelColor: AppColors.white,
                                  unselectedLabelColor: AppColors.parentBgColor,
                                  indicatorSize: TabBarIndicatorSize.tab,
                                  dividerColor: Colors.transparent,
                                  tabs: availableTabs,
                                ),
                              ),
                            if (availableTabs.length == 1)
                              Container(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: AppColors.parentBgColor,
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: Center(
                                  child: availableTabs.first,
                                ),
                              ),
                            Expanded(
                              child: availableTabs.length > 1
                                  ? TabBarView(
                                      children: availableTabViews,
                                    )
                                  : availableTabViews.first,
                            ),
                            const Padding(
                              padding: EdgeInsets.only(left: 20, bottom: 20),
                              child: FooterWidget(getStart: false),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        UserHeaderWidget(
                          scaffoldKey: scaffoldKey,
                        ),
                        30.height,
                        AnimatedBuilder(
                          animation: tabController,
                          builder: (context, child) {
                            if (tabController.index == 0 && canViewAllBooks) {
                              return const SearchBoxWidget();
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
