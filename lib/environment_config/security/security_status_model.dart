class SecurityStatus {
  bool isJailBroken = false;
  bool isMockLocation = false;
  bool isDeveloperMode = false;
  bool checksComplete = false;
  
  bool get isFailed => isJailBroken || isMockLocation || isDeveloperMode;
}