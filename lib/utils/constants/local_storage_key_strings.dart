//
import 'package:flutter/widgets.dart';

class LocalStorageKeyStrings {
    /// Key used to store and retrieve the user's login status in local storage.
  static const isLogin = 'isLogin';
  static const accessToken = 'accessToken';
  static const loggedInUserId = 'loggedInUserId';
  static const refreshToken = 'refreshToken';
  static const loginResp = 'loginResp';
  static const clientId='clientId';
  static const userName='userName';
  static const clientName='clientName';
  static const searchManager='searchManager';
  static const userRole='userRole';
  static const profileImage='profileImage';
  static const shiftId='shiftId';
  static const roleName='roleName';
  static const roleId='roleId';

  static GlobalKey<NavigatorState> appNavKey = GlobalKey<NavigatorState>();
}