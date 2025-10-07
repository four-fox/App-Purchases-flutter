import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart'
    show InAppPurchaseAndroidPlatformAddition, GooglePlayPurchaseParam;

class InAppPurchasedFlutter with ChangeNotifier {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;

  List<ProductDetails> _productDetails = [];
  List<PurchaseDetails> _purchasedDetails = [];
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final List<String> _productIds = [];

  List<ProductDetails> get productDetails => _productDetails;

  // Initliazed the in App Purchased
  Future<void> init() async {
    bool isAvailable = await _inAppPurchase.isAvailable();
    if (!isAvailable) {
      _productDetails = [];
      _purchasedDetails = [];
      notifyListeners();
    }

    final ProductDetailsResponse productDetailsResponse =
        await _inAppPurchase.queryProductDetails(_productIds.toSet());

    if (productDetailsResponse.error != null) {
      _productDetails = productDetailsResponse.productDetails;
      _purchasedDetails = <PurchaseDetails>[];
      notifyListeners();
    }

    if (productDetailsResponse.productDetails.isEmpty) {
      _productDetails = productDetailsResponse.productDetails;
      _purchasedDetails = <PurchaseDetails>[];
      notifyListeners();
    }

    _productDetails = productDetailsResponse.productDetails;
  }

  void listenProductSubscriptionStatus(int? badgeId) async {
    Stream<List<PurchaseDetails>> stream = _inAppPurchase.purchaseStream;
    _subscription = stream.listen(
      (List<PurchaseDetails> purchaseDetailsList) {
        _listenPurchaseDetailsStatus(purchaseDetailsList, badgeId);
      },
      onDone: () {
        _subscription!.cancel();
      },
      onError: (error) {},
    );
  }

  Future<void> _listenPurchaseDetailsStatus(
      List<PurchaseDetails> purchasedDetails, int? badgeId) async {
    for (final purchasedDetail in purchasedDetails) {
      if (purchasedDetail.status == PurchaseStatus.pending) {
        break;
      } else if (purchasedDetail.status == PurchaseStatus.canceled) {
        break;
      } else {
        if (purchasedDetail.status == PurchaseStatus.error) {
          handleError(purchasedDetail.error);
        } else if (purchasedDetail.status == PurchaseStatus.purchased ||
            purchasedDetail.status == PurchaseStatus.restored) {
          final bool isValid = purchasedDetail.productID == "subscriptions"
              ? await _verifySubscription(purchasedDetail)
              : await _verifyPurchase(purchasedDetail, badgeId);
          if (isValid) {
            unawaited(deliverProduct(purchasedDetail));
          } else {
            handleError(purchasedDetail.error);
            return;
          }
          break;
        } else {
          // BotToast.showText(text: "Error buying an item");
          break;
        }
        if (Platform.isAndroid) {
          if (purchasedDetail.productID == "subscription") {
            final InAppPurchaseAndroidPlatformAddition androidAddition =
                _inAppPurchase.getPlatformAddition<
                    InAppPurchaseAndroidPlatformAddition>();

            await androidAddition.consumePurchase(purchasedDetail);
          }
        }
        if (purchasedDetail.pendingCompletePurchase) {
          await _inAppPurchase.completePurchase(purchasedDetail);
        }
        break;
      }
    }
  }

  handleError(IAPError? error) {
    if (error?.message != null) {
      log(error!.message);
    }
  }

  _verifySubscription(PurchaseDetails purchasedDetails) {
    if (purchasedDetails.status == PurchaseStatus.purchased) {
      // verifySubscription
    } else if (purchasedDetails.status == PurchaseStatus.restored) {
      // restore api subscription
    }
    return Future<bool>.value(true);
  }

  _verifyPurchase(PurchaseDetails purchasedDetails, int? badgeId) {
    if (purchasedDetails.status == PurchaseStatus.purchased) {
      if (badgeId != null) {
        // addBages Api
      }
    }
    return Future<bool>.value(true);
  }

  deliverProduct(PurchaseDetails purchasedDetails) {
    if (purchasedDetails.productID == "subscription") {
    } else {
      _purchasedDetails.add(purchasedDetails);
    }
  }

  buyConsumableProduct(ProductDetails productDetails) async {
    late PurchaseParam purchaseParam;
    if (Platform.isAndroid) {
      purchaseParam = GooglePlayPurchaseParam(productDetails: productDetails);
    }
    purchaseParam = PurchaseParam(productDetails: productDetails);
    await _inAppPurchase.buyConsumable(purchaseParam: purchaseParam);
  }

  buyNonConsumableProduct(ProductDetails productDetails) async {
    late PurchaseParam purchaseParam;
    if (Platform.isAndroid) {
      purchaseParam = GooglePlayPurchaseParam(productDetails: productDetails);
    }
    purchaseParam = PurchaseParam(productDetails: productDetails);
    await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
  }


}
