import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

class InAppPurchasedNotifier with ChangeNotifier {
  InAppPurchase inAppPurchase = InAppPurchase.instance;

  List<ProductDetails> _product = [];
  List<PurchaseDetails> _purchased = [];
  final List<String> _productIds = [];
  StreamSubscription<List<PurchaseDetails>>? _streamSubscription;

  // Todo  Check If Product is Available then add the product in a list
  Future<void> isAvailaible() async {
    bool isAvailable = await inAppPurchase.isAvailable();
    if (!isAvailable) {
      _product = [];
      _purchased = [];
    }

    ProductDetailsResponse productDetailsResponse =
        await inAppPurchase.queryProductDetails(_productIds.toSet());

    if (productDetailsResponse.error != null) {
      _product = productDetailsResponse.productDetails;
      _purchased = <PurchaseDetails>[];
    }

    if (productDetailsResponse.productDetails.isEmpty) {
      _product = productDetailsResponse.productDetails;
      _purchased = <PurchaseDetails>[];
    }

    _product = productDetailsResponse.productDetails;
    notifyListeners();
  }

  Future<void> listenProductSubscriptionStatus() async {
    _streamSubscription = inAppPurchase.purchaseStream.listen(
      (List<PurchaseDetails> purchasedDetailsList) {
        _listenPurchasesDetailsStatus(purchasedDetailsList);
      },
      onDone: () {
        _streamSubscription!.cancel();
      },
      onError: (error) {},
    );
  }

  Future<void> _listenPurchasesDetailsStatus(
      List<PurchaseDetails> purchasedList) async {
    for (var purchasedData in purchasedList) {
      if (purchasedData.status == PurchaseStatus.pending) {
        break;
      } else if (purchasedData.status == PurchaseStatus.canceled) {
        break;
      } else {
        if (purchasedData.status == PurchaseStatus.error) {
          handleError(purchasedData.error);
        } else if (purchasedData.status == PurchaseStatus.purchased ||
            purchasedData.status == PurchaseStatus.restored) {
          bool isValid = purchasedData.productID == "subscroptions"
              ? verifySubscription(purchasedData)
              : verifyPurchase(purchasedData);

          if (isValid) {
            unawaited(deleiverProduct(purchasedData));
          } else {
            handleError(purchasedData.error);
          }
        } else {
          break;
        }
        if (Platform.isAndroid) {
          if (purchasedData.productID == "subscriptions") {
            final InAppPurchaseAndroidPlatformAddition androidAddition =
                inAppPurchase.getPlatformAddition<
                    InAppPurchaseAndroidPlatformAddition>();

            await androidAddition.consumePurchase(purchasedData);
          }
          if (purchasedData.pendingCompletePurchase) {
            await inAppPurchase.completePurchase(purchasedData);
          }
          break;
        }
      }
    }
  }

  verifySubscription(PurchaseDetails purchasedDetails) {
    return Future<bool>.value(true);
  }

  verifyPurchase(PurchaseDetails purchasedDetails) {
    return Future<bool>.value(true);
  }

  deleiverProduct(PurchaseDetails purchasedDetails) {
    if (purchasedDetails.productID == "subscription") {
    } else {
      _purchased.add(purchasedDetails);
    }
  }

  handleError(IAPError? error) {
    if (error != null) {
      log("Error Log:- $error");
    }
  }

  buyConsumableProduct(ProductDetails productDetails) async {
    late PurchaseParam purchaseParam;
    if (Platform.isAndroid) {
      purchaseParam = GooglePlayPurchaseParam(productDetails: productDetails);
    }
    purchaseParam = PurchaseParam(productDetails: productDetails);

    await inAppPurchase.buyConsumable(purchaseParam: purchaseParam);
  }

  buyNonConsumableProduct(ProductDetails productDetails) async {
    late PurchaseParam purchaseParam;
    if (Platform.isAndroid) {
      purchaseParam = GooglePlayPurchaseParam(productDetails: productDetails);
    }
    purchaseParam = PurchaseParam(productDetails: productDetails);
    await inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
  }
}
