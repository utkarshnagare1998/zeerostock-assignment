import '../../environment_config/environment_config.dart';

class EndPoint {
  // dev appId
  static const int appId = 3498234234232;
  static const String currentAppVersion = '4.0.8';
  static const String faveBaseUrl = '13.127.215.111:8000';

  // static const String baseUrl = 'ssp-dev.simplifysandbox.net';
  static var appBaseUrl = EnvironmentConfiguration.baseUrlApi!;
  static var faceBaseUrl = EnvironmentConfiguration.faceUrlApi!;
  static const String loginUrl = '/auth/api/auth/login';
  static const String groupUrl = '/auth/api/clients';
  static const String attendanceInOut = '/auth/api/attendance/';
  static const String getUserRolePermission = '/auth/api/permissions/client/';
  static const String leaveUrl = '/auth/api/leave-management/';
  static const String getAllShiftUrl = '/teai/worker/shifts';
  static const String shiftLog = '/teai/shift-log';
  static const String getUserInfo = '/auth/v1/api/user';
  static const String refreshTokenUrl = '/auth/api/auth/refresh-token';
  static const String applyShift = 'teai/shift';
  static const String acceptRejectShift = 'teai/shift';
  static const String leaveMasterUrl = '/auth/api/leave-config';
  static const String attendanceGetUrl = '/auth/api/attendance';
  static const String taskDetailsUrl = '/auth/api/task';
  // static const String leaveApproveRejectRequestsUrl =
  //     '/auth/api/leave-management/pending-approvals';

  static const String   leaveApproveRejectRequestsUrl ='/auth/api/leave-management/client/';
  static const String leaveBulkApproveBase = '/auth/api/leave-management/client/';
  static const String leaveApproveRejectUrl ='/auth/api/leave-management/status';
  static const String deleteLeaveUrl = '/auth/api/leave-management/';
  static const String getManagerResponseUrl = '/auth/api/users';
  static const String regulizationRequestUrl = '/auth/api/regularizations';
  static const String regularizationConfigUrl = '/auth/api/regularization-configuration/';
  // For pending regularizations list: /auth/api/regularizations/client/{clientId}/pending
  static const String regulizationPendingRequestBase = '/auth/api/regularizations/client/';
  static const String comoffRequestUrl = '/auth/api/compensatory-off/client/';
  static const String regulizationApproveRejectUrl = '/auth/api/regularizations/client/';
  static const String workflowTriggerUrl = '/auth/api/workflow-trigger/client/'; // Added: workflow trigger URL
  static const String compOffUrl = '/auth/api/compensatory-off';
  static const String compOffApproveRejectUrl = '/auth/api/compensatory-off/client/';
  static const String profileUserUrl = '/auth/api/users/';
  static const String sendOtpUrl = '/auth/api/auth/request-otp';
  static const String verifyOtpUrl = '/auth/api/auth/verify-otp';
  static const String createVisitorUrl = '/auth/api/visitors/';
  static const String updateVisitorUrl = '/auth/api/visitors/approve/visitor';
  static const String userRoleUrl = '/auth/api/roles/';
  static const String leaveCountUrl = '/auth/api/leave-management/client/';
  static const String saveFirebaseToken = '/auth/api/firebase-tokens';
  static const String getFeesDetailsUrl = '/auth/api/fees-installment/client/';
  static const String getFeesTotalDetailsUrl = '/auth/api/fees-installment/client/';   
  static const String getFeesDetailsUrlComponents = '/auth/api/fees-template/';
  static const String getApprovedCertificateUrl = '/auth/api/certificate_requests/approved';
  static const String paymentProviderGatewayUrl = '/auth/api/payment-provider';
  static const String getAllCertificatesUrl = '/auth/api/certificate-master';
  static const String requestCertificateUrl = '/auth/api/certificate_requests';
  static const String faceDetactionApiUrl = 'search_employee';
  static const String certificateDownloadUrl = '/auth/api/certificate-master';
  static const String createrequestCertificateUrl = '/auth/api/certificate_requests/client/';
  static const String markAttendanceByFace = '/auth/api/attendance/user';
  static const String initicalPaymentUrl ='/auth/api/fees-payment/upi/initiate';
  static const String   getFeesPaymentHistoryUrl = 'auth/api/fees-payment/client/';
  static const String admissionDetailsUrl =  '/auth/api/fees-installment/client/';
  static const String academicSectionUrl = '/auth/api/academic-session';
  static const String paymentProcessUrl =  '/auth/api/fees-payment/upi/process-response';
  static const String paymentInitialCertificateUrl = '/auth/api/certificate_requests/upi/initiate';
  static const String paymentProcessCertificateUrl = '/auth/api/certificate_requests/upi/process-response';
  static const String libraryGetAllBooksUrl = '/auth/api/books/client/';
  static const String libraryGetAllReserveBookUrl = '/auth/api/reserve-books/client/';
  static const String libraryGetAllIssuedBookUrl = '/auth/api/book-allotment/client/';
  static const String librarayCancleReservationUrl = '/auth/api/reserve-books/client/';
  static const String libraryPaymentInitialUrl = '/auth/api/book-allotment/upi/initiate';
  static const String libraryPaymentProcessUrl = "/auth/api/book-allotment/upi/process-response";
  static const String getAppVersionCheckUrl = '/auth/api/app/version';
  static const String shiftGetUrl = 'auth/api/shifts/client/';
  static const String updateLeave = '/auth/api/leave-management/';
  static const String breakAttachmentUrl='/auth/api/attendance-adjustment/client/';
   static const String hybridWorkRequestUrl =
      '/auth/api/hybrid-overide-request/client/';
  // hostel urls
  static const String getAllGatepassesUrl = '/auth/api/hostel/gatepass/client/';
  static const String getAllHostelFeesUrl = '/auth/api/fees-installment/getalldetails';
  static const String hostelAdmissionsUrl = '/auth/api/hostel/admissions/client/';
  static const String hostelAttendanceUrl = '/auth/api/hostel/attendance/client/';
  static const String hostelAttendanceDetailsUrl = '/auth/api/hostel/admissions/client';
  static const String getAllHostelCourcesUrl = '/auth/api/courses/client/';
    static const String getdivisionUrl = '/auth/api/divisions/client/';
      static const String getClassesUrl = '/auth/api/classes/client/';
      static const String getPipPermissonUrl='/auth/api/hostel/admissions/client/';  
      
  // trips Urls
  static const String getAllRecentTripsUrl =  '/auth/api/transport-trips/client';
  static const String getTripParticipantsUrl = '/auth/api/route-participants/client';
  static const String updateActiveTripLocationUrl ='/auth/api/active/trip/client/';
  static const String getActiveTripUrl = '/auth/api/active/trip/client/';
  static const String getAllRouteUrl = '/auth/api/vehicle-driver-mapping/client';
  static const String getNextStopUrl = '/auth/api/routes/client';
  static const String getStaticsticsUrl = '/auth/api/routes/client';
  static const String onboardTripStatusParticipents ='/auth/api/trips-participants/client';

  /// Documents
  static const String getDocumentsUrl = "/auth/api/documents/client/";
  static const String getSignedUrlBase = "/doc-upload/signed-url";
  static const String getDeviceUrl = '/auth/api/clients/';


  // configuration
  static const String getConfigurationUrl = '/auth/api/configuration/client/';
  static const String getAllNoticesUrl='/auth/api/notices/client/';
  static const String dateFormatDeviceCheck='auth/api/auth/device/';
  static const String forgotPasswordSendOtpUrl='/auth/api/auth/reset-password';
  static const String forgotPasswordVerfityOtpUrl='/auth/api/auth/verify-password-reset-otp';
  static const String forgotPasswordResetUrl='/auth/api/auth/reset-password';
  static const String passwordCheckpasswordUrl='/auth/api/auth/check-password';

  // syllabus planner
  static const String syllabusPlannerUrl = '/auth/api/chapters/client/';

  // TimeTable
  static const String timeTableUrl = '/auth/api/timetable/client/';
  static const String timeTebalChapterUrl='/auth/api/chapters/client/';
  // Asset Management
  static const String assetRequestUrl = '/auth/api/asset-request/client/';
  static const String assetApprovedUrl = '/auth/api/asset-request-approver/client/';

  // Asset Management
  static const String assetCategories = '/auth/api/asset-categories/client/';
  static const String assetRequests = '/auth/api/asset-request/client/';
  static const String assetRequestdetail = '/auth/api/asset-request-detail/client/';
  static const String deleteCertificate = '/auth/api/certificate_requests/client/';
  static const String payrollPayslipUrl = '/auth/api/payslip/client/';

  // Exam
  static const String getMyExamUrl = '/auth/api/exams/client/';
  static const String getExamSubjectsResultUrl = '/auth/api/exam-subject-results/client/';
  static const String breakAdjustmentApprovalUrl = '/auth/api/attendance-adjustment/client/';
  static const String uploadAdjustmentFileUrl = '/auth/api/attendance-adjustment/client/';
    static const String getAllEmployeePIP= "/auth/api/employee-pip/client/";


  // Admission
  static const String academicSessionUrl = '/auth/api/addmissions/client/';

  // Invalid Attendance Request
  static const String invalidAttendanceRequestUrl = '/auth/api/invalid-attendance-request/client/';
}

// schoolbook://certificates/certificates/request?certificateId=5b57c4a4-dbdd-42cb-9d38-65d3ca3c7b6aproduct_details=&payload=oV05dfntXol__hKHoj_hM122dMmYaRM5ma2vL8RnQFrrC_ZQjCRC3MYwttd8oPQdgZlxj23O--qZbWkmpwIEVfk2gMi4ppPVN2t3fwQ-pXD5VzY5E56JfM5fNUR2D7izp37vkfDoEK7fdnKL7B8q-RUnzx_JxykDCHuM16n6J6rzG-iIjv0ECrT8ZrVIC_CPJQAoLgnK603yITxeT-_3mlJ-NPbe0ZN1CLQGYkUkSPA&merchant_code=PERP00276&scheme_code=PERP00276_S1
