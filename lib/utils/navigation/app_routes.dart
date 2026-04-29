class AppRoutes {
  AppRoutes._();

  // Core & Auth
  static const String defaultLocation = '/';
  static const String splash = '/splash';
  static const String login = '/login';
  static const String loginFields = '/login-fields';
  static const String forgotPasswordScreen = '/forgot-password';
  static const String bottomBar = '/bottom-bar';
  static const String firstScreen = '/first';
  static const String permissionDeniedScreen = '/permission-denied';

  // Dashboard & Main
  static const String dashboardScreen = '/dashboard';
  static const String notificationScreen = '/notifications';
  static const String holidayCalendarScreen = '/holiday-calendar';
  static const String noticeBoardScreen = '/notice-board';
  static const String group = '/group';

  // Profile & Account
  static const String profileScreen = '/profile';
  static const String editProfileScreen = '/edit-profile';
  static const String accountDeleteScreen = '/account-delete';
  static const String resignationSheet = '/resignation-sheet';
  static const String myApprovalResignationRequestScreen = '/my-approval-resignation-request';

  // Attendance & Leaves
  static const String markAttendanceScreen = '/mark-attendance';
  static const String markAttendanceLeaveScreen = '/mark-attendance-leave';
  static const String breakAdjustmentScreen = '/break-adjustment';
  static const String invalidAttendanceScreen = '/invalid-attendance';
  static const String invalidAttendanceWorkflowScreen = '/invalid-attendance-workflow';
  static const String leave = '/leave';
  static const String leaveRequest = '/leave-request';
  static const String leaveApplyScreen = '/leave-apply';
  static const String leaveTypeScreen = '/leave-type';
  static const String hybridApplyScreen = '/hybrid-apply';
  static const String outdoorDutyApplyScreen = '/outdoor-duty-apply';
  static const String outdoorDutyCancelScreen = '/outdoor-duty-cancel';
  static const String outdoorDutyDetailsScreen = '/outdoor-duty-details';
  static const String regularizationRequestScreen = '/regularization-request';

  // Asset Management
  static const String assetManagementScreen = '/asset-management';
  static const String assignAssetScreen = '/assign-asset';
  static const String addAssetRequestScreen = '/asset-request';
  static const String addAllocationScreen = '/add-allocation';
  static const String addCheckoutScreen = '/add-checkout';
  static const String assetCheckoutInOutScreen = '/asset-checkout-in-out';
  static const String userAssetCheckInOutLogs = '/user-asset-check-in-out-logs';
  static const String assetRequestDetailsScreen = '/asset-request-details';
  static const String assetRequestDetailWithTabsScreen = '/asset-request-detail-with-tabs';
  static const String checkoutDetailsScreen = '/checkout-details';

  // Fees & Payroll
  static const String feesDetailsScreen = '/fees-details';
  static const String feesComponentsScreen = '/fees-components';
  static const String feesDetailsComponentsScreen = '/fees-details-components';
  static const String feesPaymentScreen = '/fees-payment';
  static const String pendingFeesScreen = '/pending-fees';
  static const String payrollScreen = '/payroll';

  // Tools & Academics
  static const String documentScreen = '/document';
  static const String assignmentScreen = '/assignment';
  static const String syllabusScreen = '/syllabus';
  static const String timeTableScreen = '/time-table';
  static const String examScreen = '/exam';
  static const String resultScreen = '/result';
  static const String certificateScreen = '/certificate';
  static const String libraryScreen = '/library';
  static const String employeePipScreen = '/employee-pip';
  static const String employeePipTaskScreen = '/employee-pip-task';

  // Trips & Scanners
  static const String currentTripScreen = '/current-trip';
  static const String recentTripScreen = '/recent-trip';
  static const String tripMainScreen = '/trip-main';
  static const String tripDetailsScreen = '/trip-details';
  static const String scannerScreen = '/scanner';
  static const String scannerDataShowScreen = '/scanner-data-show';

  // Hostel
  static const String hostelFees = '/hostel-fees';
  static const String hostelFeesDetailsScreen = '/hostel-fees-details';
  static const String hostelAttendanceScreen = '/hostel-attendance';
  static const String hostelAttendanceDetailScreen = '/hostel-attendance-detail';
  static const String gatePassScreen = '/gatepass';
  static const String createGatePassScreen = '/create-gatepass';
  static const String gatePassRequestScreen = '/gatepass-request';
  static const String maintenance = '/maintenance';
}
