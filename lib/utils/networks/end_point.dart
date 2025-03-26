import '../../environment_config/environment_config.dart';

class EndPoint {
  
  // static const String baseUrl = 'ssp-dev.simplifysandbox.net';
  static var appBaseUrl = EnvironmentConfiguration.baseUrlApi!;
  static const String loginUrl = '/auth/api/auth/login';
  static const String groupUrl='/auth/api/clients';
  static const String attendanceInOut='/auth/api/attendance/';
  static const String leaveApplyUrl='/auth/api/leave-management/';
  static const String getAllShiftUrl = '/teai/worker/shifts';
  static const String shiftLog = '/teai/shift-log';
  static const String getUserInfo = '/auth/v1/api/user';
  static const String refreshTokenUrl = '/auth/v1/api/user/refresh-token';
  static const String applyShift = 'teai/shift';
  static const String acceptRejectShift = 'teai/shift';
  static const String leaveMasterUrl = 'auth/api/leave-config?client_id=eeccafd3-18fc-4fc8-b032-a6460872a6da&page=1&limit=10';
}
