import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class StoreConfig {
  Store store;
  String apiKey;
  static StoreConfig? _instance;

  static String? get bannerAdUnitId {
    if (kReleaseMode) {
      if (Platform.isIOS) {
        return "ca-app-pub-2334510780816542/3582696488";
      } else if (Platform.isAndroid) {
        return "ca-app-pub-2334510780816542/3426428591";
      }
    } else {
      if (Platform.isIOS) {
        return "ca-app-pub-3940256099942544/2934735716";
      } else if (Platform.isAndroid) {
        return "ca-app-pub-3940256099942544/6300978111";
      }
    }
    return null;
  }

  static String? get interstitialAdUnitId {
    if (kReleaseMode) {
      if (Platform.isIOS) {
        return "ca-app-pub-2334510780816542/9956533145";
      } else if (Platform.isAndroid) {
        return "ca-app-pub-2334510780816542/6655227163";
      }
    } else {
      if (Platform.isIOS) {
        return "ca-app-pub-3940256099942544/4411468910";
      } else if (Platform.isAndroid) {
        return "ca-app-pub-3940256099942544/1033173712";
      }
    }
    return null;
  }

  static String? get rewardAdUnitId {
    if (kReleaseMode) {
      if (Platform.isIOS) {
        return "ca-app-pub-2334510780816542/7330369802";
      } else if (Platform.isAndroid) {
        return "ca-app-pub-2334510780816542/4704206465";
      }
    } else {
      if (Platform.isIOS) {
        return "ca-app-pub-3940256099942544/1712485313";
      } else if (Platform.isAndroid) {
        return "ca-app-pub-3940256099942544/5224354917";
      }
    }
    return null;
  }

  StoreConfig._interval({required this.store, required this.apiKey});

  factory StoreConfig({required Store store, required String apiKey}) {
    _instance ??= StoreConfig._interval(store: store, apiKey: apiKey);
    return _instance!;
  }

  static StoreConfig get instance => _instance!;

  static bool get isFromApple => instance.store == Store.appStore;

  static bool get isFromGoogle => instance.store == Store.playStore;
}
