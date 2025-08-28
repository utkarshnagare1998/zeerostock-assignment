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

// --- Placeholder Data Models (You'd get these from your API) ---
class AssetRequest {
  final String id;
  final String assetName;
  final String type;
  final String status;
  final DateTime requestedDate;
  final String priority;

  AssetRequest({
    required this.id,
    required this.assetName,
    required this.type,
    required this.status,
    required this.requestedDate,
    required this.priority,
  });
}

class AllocatedAsset {
  final String id;
  final String assetName;
  final DateTime allocatedDate;
  final DateTime returnByDate;

  AllocatedAsset({
    required this.id,
    required this.assetName,
    required this.allocatedDate,
    required this.returnByDate,
  });
}
// ----------------------------------------------------------------

class AssetRequestScreen extends StatefulWidget with BackNavigationHandler {
  const AssetRequestScreen({super.key});

  @override
  State<AssetRequestScreen> createState() => _AssetRequestScreenState();
}

class _AssetRequestScreenState extends State<AssetRequestScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  int _currentTabIndex = 0;

  // --- Observable Lists to hold your data (simulate fetching from a controller) ---
  final RxList<AssetRequest> _pendingRequests = <AssetRequest>[].obs;
  final RxList<AllocatedAsset> _allocatedAssets = <AllocatedAsset>[].obs;
  final RxList<AssetRequest> _allRequests = <AssetRequest>[].obs;
  // --------------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    // Simulate fetching data. In a real app, this would come from a service/controller.
    _fetchData();
  }

  // Simulate data fetching
  void _fetchData() {
    // Example: Populate with some data initially, or leave empty to show "No Data Found"
    // To show "No Data Found" for a specific tab, comment out its population below.

    // Pending Requests
    _pendingRequests.addAll([
      AssetRequest(
          id: 'REQ001',
          assetName: 'Laptop - Dell Inspiron',
          type: 'Laptop',
          status: 'Pending',
          requestedDate: DateTime(2024, 2, 15),
          priority: 'High'),
      AssetRequest(
          id: 'REQ002',
          assetName: 'Mouse - Logitech MX Master',
          type: 'Peripheral',
          status: 'Pending',
          requestedDate: DateTime(2024, 2, 16),
          priority: 'Medium'),
    ]);

    // Allocated Assets
    _allocatedAssets.addAll([
      AllocatedAsset(
          id: 'AST001',
          assetName: 'MacBook Pro - 13 inch',
          allocatedDate: DateTime(2024, 2, 20),
          returnByDate: DateTime(2024, 12, 31)),
      AllocatedAsset(
          id: 'AST002',
          assetName: 'Monitor - LG Ultrawide',
          allocatedDate: DateTime(2024, 2, 22),
          returnByDate: DateTime(2024, 11, 30)),
    ]);

    // All Requests
    _allRequests.addAll([
      AssetRequest(
          id: 'REQ001',
          assetName: 'Monitor - Samsung 24"',
          type: 'Monitor',
          status: 'Pending',
          requestedDate: DateTime(2024, 2, 10),
          priority: 'Medium'),
      AssetRequest(
          id: 'REQ002',
          assetName: 'Keyboard - Mechanical',
          type: 'Peripheral',
          status: 'Approved',
          requestedDate: DateTime(2024, 2, 11),
          priority: 'Low'),
      AssetRequest(
          id: 'REQ003',
          assetName: 'Webcam - Logitech C920',
          type: 'Peripheral',
          status: 'Allocated',
          requestedDate: DateTime(2024, 2, 12),
          priority: 'High'),
      AssetRequest(
          id: 'REQ004',
          assetName: 'Desk Chair - Ergonomic',
          type: 'Furniture',
          status: 'Rejected',
          requestedDate: DateTime(2024, 2, 13),
          priority: 'High'),
    ]);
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
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();

    // Check permissions for different asset request tabs
    final bool canViewPendingRequests =
        bottomNavController.hasPermissionAction('ASMD', 'read') ||
            bottomNavController.hasPermissionAction('AREQ', 'read');
    final bool canViewAllocatedAssets =
        bottomNavController.hasPermissionAction('ASMD', 'read') ||
            bottomNavController.hasPermissionAction('ALLC', 'read');
    final bool canViewAllRequests =
        bottomNavController.hasPermissionAction('ASMD', 'read');

    // Create list of available tabs based on permissions
    List<Widget> availableTabs = [];
    List<Widget> availableTabViews = [];

    if (canViewPendingRequests) {
      availableTabs.add(
        Tab(
          child: Text(
            'Pending Requests',
            style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.white),
          ),
        ),
      );
      availableTabViews.add(Obx(() => _buildPendingRequestsTab()));
    }

    if (canViewAllocatedAssets) {
      availableTabs.add(
        Tab(
          child: Text(
            'Allocated',
            style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.white),
          ),
        ),
      );
      availableTabViews.add(Obx(() => _buildAllocatedAssetsTab()));
    }

    if (canViewAllRequests) {
      availableTabs.add(
        Tab(
          child: Text(
            'All Requests',
            style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.white),
          ),
        ),
      );
      availableTabViews.add(Obx(() => _buildAllRequestsTab()));
    }

    // If no permissions available, show access denied
    if (availableTabs.isEmpty) {
      return _buildAccessDeniedScreen(scaffoldKey);
    }

    // Initialize _tabController only if availableTabs is not empty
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
                setState(() {
                  _currentTabIndex = tabController.index;
                });
              }
            });

            return Scaffold(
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
                            // Tab Bar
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
                                  controller: _tabController,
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
                            // Single tab header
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
                            // Tab Content
                            Expanded(
                              child: availableTabs.length > 1
                                  ? TabBarView(
                                      controller: _tabController,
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
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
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
              // Floating Action Button for new request
              floatingActionButton: canViewPendingRequests
                  ? FloatingActionButton.extended(
                      onPressed: () {
                        _showNewRequestDialog(context);
                      },
                      backgroundColor: AppColors.parentBgColor,
                      label: Text(
                        'New Request',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 14,
                          color: AppColors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      icon: const Icon(
                        Icons.add,
                        color: AppColors.white,
                      ),
                    )
                  : null,
            );
          },
        ),
      ),
    );
  }

  Widget _buildAccessDeniedScreen(GlobalKey<ScaffoldState> scaffoldKey) {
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
                        'You don\'t have permission to access Asset Requests.',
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
              padding: const EdgeInsets.symmetric(horizontal: 20),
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

  // Helper widget for "No Data Found"
  Widget _buildNoDataFound() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.info_outline,
            size: 48,
            color: AppColors.white.withOpacity(0.6),
          ),
          10.height,
          Text(
            'No Data Found',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 16,
              color: AppColors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingRequestsTab() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pending Requests',
            style: AppTextStyle.mediumHeader.copyWith(
              fontSize: 20,
              color: AppColors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          20.height,
          Expanded(
            child: _pendingRequests.isEmpty
                ? _buildNoDataFound()
                : ListView.builder(
                    itemCount: _pendingRequests.length,
                    itemBuilder: (context, index) {
                      final request = _pendingRequests[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: AppColors.white.withOpacity(0.9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.schedule,
                                      color: Colors.orange,
                                      size: 20,
                                    ),
                                  ),
                                  12.width,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Asset Request #${request.id}',
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.parentBgColor,
                                          ),
                                        ),
                                        Text(
                                          request.assetName,
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(
                                            fontSize: 14,
                                            color: AppColors.parentBgColor
                                                .withOpacity(0.7),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      request.status,
                                      style: AppTextStyle.mediumNormalText
                                          .copyWith(
                                        fontSize: 12,
                                        color: Colors.orange,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              12.height,
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 14,
                                    color:
                                        AppColors.parentBgColor.withOpacity(0.5),
                                  ),
                                  4.width,
                                  Text(
                                    'Requested: ${request.requestedDate.toLocal().toString().split(' ')[0]}',
                                    style: AppTextStyle.mediumNormalText
                                        .copyWith(
                                      fontSize: 12,
                                      color: AppColors.parentBgColor
                                          .withOpacity(0.5),
                                    ),
                                  ),
                                  20.width,
                                  Icon(
                                    Icons.priority_high,
                                    size: 14,
                                    color: Colors.red.withOpacity(0.7),
                                  ),
                                  4.width,
                                  Text(
                                    '${request.priority} Priority',
                                    style: AppTextStyle.mediumNormalText
                                        .copyWith(
                                      fontSize: 12,
                                      color: Colors.red.withOpacity(0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllocatedAssetsTab() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Allocated Assets',
            style: AppTextStyle.mediumHeader.copyWith(
              fontSize: 20,
              color: AppColors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          20.height,
          Expanded(
            child: _allocatedAssets.isEmpty
                ? _buildNoDataFound()
                : ListView.builder(
                    itemCount: _allocatedAssets.length,
                    itemBuilder: (context, index) {
                      final asset = _allocatedAssets[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: AppColors.white.withOpacity(0.9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                      size: 20,
                                    ),
                                  ),
                                  12.width,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Asset ID: ${asset.id}',
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.parentBgColor,
                                          ),
                                        ),
                                        Text(
                                          asset.assetName,
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(
                                            fontSize: 14,
                                            color: AppColors.parentBgColor
                                                .withOpacity(0.7),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Allocated',
                                      style: AppTextStyle.mediumNormalText
                                          .copyWith(
                                        fontSize: 12,
                                        color: Colors.green,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              12.height,
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 14,
                                    color:
                                        AppColors.parentBgColor.withOpacity(0.5),
                                  ),
                                  4.width,
                                  Text(
                                    'Allocated: ${asset.allocatedDate.toLocal().toString().split(' ')[0]}',
                                    style: AppTextStyle.mediumNormalText
                                        .copyWith(
                                      fontSize: 12,
                                      color: AppColors.parentBgColor
                                          .withOpacity(0.5),
                                    ),
                                  ),
                                  20.width,
                                  Icon(
                                    Icons.schedule,
                                    size: 14,
                                    color:
                                        AppColors.parentBgColor.withOpacity(0.5),
                                  ),
                                  4.width,
                                  Text(
                                    'Return by: ${asset.returnByDate.toLocal().toString().split(' ')[0]}',
                                    style: AppTextStyle.mediumNormalText
                                        .copyWith(
                                      fontSize: 12,
                                      color: AppColors.parentBgColor
                                          .withOpacity(0.5),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllRequestsTab() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'All Requests',
            style: AppTextStyle.mediumHeader.copyWith(
              fontSize: 20,
              color: AppColors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          20.height,
          Expanded(
            child: _allRequests.isEmpty
                ? _buildNoDataFound()
                : ListView.builder(
                    itemCount: _allRequests.length,
                    itemBuilder: (context, index) {
                      final request = _allRequests[index];
                      final Map<String, dynamic> statusInfo = _getStatusInfo(request.status);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: AppColors.cardBackgroundColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: statusInfo['color'].withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      statusInfo['icon'],
                                      color: statusInfo['color'],
                                      size: 20,
                                    ),
                                  ),
                                  12.width,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Request #${request.id}',
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.parentBgColor,
                                          ),
                                        ),
                                        Text(
                                          request.assetName,
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(
                                            fontSize: 14,
                                            color: AppColors.parentBgColor
                                                .withOpacity(0.7),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: statusInfo['color'].withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      request.status,
                                      style: AppTextStyle.mediumNormalText
                                          .copyWith(
                                        fontSize: 12,
                                        color: statusInfo['color'],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              12.height,
                              Text(
                                'Requested: ${request.requestedDate.toLocal().toString().split(' ')[0]} | Updated: ${request.requestedDate.add(const Duration(days: 2)).toLocal().toString().split(' ')[0]}', // Simulate update date
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 12,
                                  color: AppColors.parentBgColor.withOpacity(0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // Helper to get status-related information
  Map<String, dynamic> _getStatusInfo(String status) {
    switch (status) {
      case 'Pending':
        return {'color': Colors.orange, 'icon': Icons.schedule};
      case 'Approved':
        return {'color': Colors.blue, 'icon': Icons.thumb_up};
      case 'Allocated':
        return {'color': Colors.green, 'icon': Icons.check_circle};
      case 'Rejected':
        return {'color': Colors.red, 'icon': Icons.cancel};
      default:
        return {'color': Colors.grey, 'icon': Icons.help_outline};
    }
  }

  void _showNewRequestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'New Asset Request',
            style: AppTextStyle.mediumHeader.copyWith(
              fontSize: 18,
              color: AppColors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Asset Type',
                  labelStyle:
                      TextStyle(color: AppColors.white.withOpacity(0.7)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: AppColors.white.withOpacity(0.3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: AppColors.white.withOpacity(0.3)),
                  ),
                ),
                style: TextStyle(color: AppColors.white),
              ),
              16.height,
              TextField(
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description',
                  labelStyle:
                      TextStyle(color: AppColors.white.withOpacity(0.7)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: AppColors.white.withOpacity(0.3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: AppColors.white.withOpacity(0.3)),
                  ),
                ),
                style: TextStyle(color: AppColors.white),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.white.withOpacity(0.7)),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Handle request submission
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.parentBgColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Submit Request',
                style: TextStyle(color: AppColors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}