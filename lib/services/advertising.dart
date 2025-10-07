import 'dart:developer';

import 'package:app_purchases_flutter/store_config.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class Advertising with ChangeNotifier {
  BannerAd? _banner;
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;

  BannerAd? get banner => _banner;

  InterstitialAd? get interstitialAd => _interstitialAd;

  RewardedAd? get rewardedAd => _rewardedAd;

  Future<InitializationStatus> initialization;

  Advertising(this.initialization);

  void intialized() {
    initialization.then((_) {
      _banner = BannerAd(
        size: AdSize.fullBanner,
        adUnitId: StoreConfig.bannerAdUnitId!,
        listener: bannerListener,
        request: const AdRequest(),
      )..load();
    });
    loadIntertitalAdd();
    loadRewardAdd();
    notifyListeners();
  }

  // Intertial Add
  loadIntertitalAdd() async {
    await InterstitialAd.load(
        adUnitId: StoreConfig.interstitialAdUnitId!,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (InterstitialAd onAdLoaded) {
            _interstitialAd = onAdLoaded;
            notifyListeners();
          },
          onAdFailedToLoad: (LoadAdError error) {
            _interstitialAd = null;
            notifyListeners();
          },
        ));
  }

  showIntertitalAdd() async {
    if (_interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          loadIntertitalAdd();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          loadIntertitalAdd();
        },
      );
      await _interstitialAd!.show();
    }
  }

  // Reward Add
  loadRewardAdd() async {
    await RewardedAd.load(
        adUnitId: StoreConfig.rewardAdUnitId!,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (RewardedAd onAdLoaded) {
            _rewardedAd = onAdLoaded;
            notifyListeners();
          },
          onAdFailedToLoad: (error) {
            _rewardedAd = null;
            notifyListeners();
          },
        ));
  }

  showRewardAdd() async {
    if (_rewardedAd != null) {
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          loadRewardAdd();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          loadRewardAdd();
        },
      );

      await _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          log(reward.type);
          log("User Earned Coins");
          _rewardedAd = null;
          notifyListeners();
        },
      );
    }
  }

  final BannerAdListener bannerListener = BannerAdListener(
    onAdLoaded: (Ad ad) => log('Ad loaded.'),
    onAdFailedToLoad: (Ad ad, LoadAdError error) {
      ad.dispose();
      log('Ad failed to load: $error');
    },
    onAdOpened: (Ad ad) => log('Ad opened.'),
    onAdClosed: (Ad ad) => log('Ad closed.'),
  );
}
