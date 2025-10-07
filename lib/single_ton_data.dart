class AppData {
  AppData._interval();

  static final AppData instance = AppData._interval();

  String appUserId = "";
  bool entitlementActive = false;

  factory AppData() {
    return instance;
  }
}

final appData = AppData();
