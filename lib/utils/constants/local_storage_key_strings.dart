//
import 'package:flutter/widgets.dart';

class LocalStorageKeyStrings {
    /// Key used to store and retrieve the user's login status in local storage.
  static const isLogin = 'isLogin';
  static const authToken = 'authToken';
  static const loggedInUserId = 'loggedInUserId';
  static const refreshToken = 'refreshToken';
  static const loginResp = 'loginResp';

  static GlobalKey<NavigatorState> appNavKey = GlobalKey<NavigatorState>();
}