import 'dart:async';
import 'dart:io';

import 'package:in_app_purchase/in_app_purchase.dart';
// ignore: depend_on_referenced_packages
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
// ignore: depend_on_referenced_packages
import 'package:in_app_purchase_storekit/store_kit_wrappers.dart';

class InAppPurchasedFlutter {
  final InAppPurchase inAppPurchased = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> inAppSubScription;
  late StreamSubscription<List<PurchaseDetails>> subscription;

  List<ProductDetails> _products = [];
  List<PurchaseDetails> _purchased = [];

  final List<String> _androidProductIds = [];
  final List<String> _iosProductIds = [];

  initStoreInfo() async {
    bool isAvailable = await inAppPurchased.isAvailable();
    if (!isAvailable) {
      _products = [];
      _purchased = [];
    }
    if (Platform.isIOS) {
      inAppPurchased
          .getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>();
    }
    final ProductDetailsResponse productDetailsResponse =
        await inAppPurchased.queryProductDetails(Platform.isIOS
            ? _iosProductIds.toSet()
            : _androidProductIds.toSet());

    if (productDetailsResponse.error != null) {
      _products = productDetailsResponse.productDetails;
      _purchased = <PurchaseDetails>[];
      return;
    }

    if (productDetailsResponse.productDetails.isEmpty) {
      _products = productDetailsResponse.productDetails;
      _purchased = <PurchaseDetails>[];
      return;
    }
    _products = productDetailsResponse.productDetails;
  }

  StreamSubscription<List<PurchaseDetails>> getInAppSubscription() {
    final Stream<List<PurchaseDetails>> subscriptionUpdated =
        inAppPurchased.purchaseStream;

    subscription = subscriptionUpdated.listen(
      (List<PurchaseDetails> purchaseDetails) {
        _listenToPurchaseUpdated(purchaseDetails);
      },
      onDone: () {
        subscription.cancel();
      },
    );
    return subscription;
  }

  StreamSubscription<List<PurchaseDetails>> getInAppPurchasedStatus() {
    final Stream<List<PurchaseDetails>> purchasedUpdated =
        inAppPurchased.purchaseStream;

    inAppSubScription =
        purchasedUpdated.listen((List<PurchaseDetails> purchaseDetailsList) {
      _listenToPurchaseUpdated(purchaseDetailsList);
    }, onDone: () {
      inAppSubScription.cancel();
    }, onError: (Object error) {
      // handle error here.
    });
    return inAppSubScription;
  }

  Future<void> _listenToPurchaseUpdated(
      List<PurchaseDetails> purchasedDetails) async {
    for (final PurchaseDetails purchaseDetails in purchasedDetails) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        break;
      } else if (purchaseDetails.status == PurchaseStatus.canceled) {
        break;
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          handleError(purchaseDetails.error!);
        } else if (purchaseDetails.status == PurchaseStatus.purchased) {
          final bool valid = purchaseDetails.productID == "subscription"
              ? await _verifySubscription(purchaseDetails)
              : await _verifyPurchase(purchaseDetails);
          if (valid) {
            unawaited(deliverProduct(purchaseDetails));
          } else {
            _handleInvalidPurchase(purchaseDetails);
            return;
          }
          break;
        } else {
          // Error Toaster
          break;
        }
        if (purchaseDetails.pendingCompletePurchase) {
          await inAppPurchased.completePurchase(purchaseDetails);
        }
        break;
      }
    }
  }

  void handleError(IAPError error) {}

  Future<bool> _verifyPurchase(PurchaseDetails purchasedDetails) async {
    if (purchasedDetails.status == PurchaseStatus.purchased) {
      // some api hit
    }
    return Future<bool>.value(true);
  }

  Future<bool> _verifySubscription(PurchaseDetails purchasedDetails) async {
    if (purchasedDetails.status == PurchaseStatus.purchased) {
      // some api hit
    }
    return Future<bool>.value(true);
  }

  Future<void> deliverProduct(PurchaseDetails purchaseDetails) async {
    _purchased.add(purchaseDetails);
  }

  void _handleInvalidPurchase(PurchaseDetails purchaseDetails) async {}

  finishPreviousPaymentAndPurchased() async {
    final Completer<void> purchaseCompleter = Completer();
    final paymentWrapper = SKPaymentQueueWrapper();

    try {
      final transactions = await paymentWrapper.transactions();

      for (var transaction in transactions) {
        await paymentWrapper.finishTransaction(transaction);
      }
    } catch (e) {
      rethrow;
    }

    // calling this here because when i tap on purchase this stream listen and we want to hit api when purchase status to be purchased
    getInAppPurchasedStatus();

    if (_products.isNotEmpty) {
      // show Dialog

      // You want to pass the product where come from the backend and match that id to our productIds
      // inAppPurchased
      //     .buyConsumable(
      //         purchaseParam: PurchaseParam(productDetails: productDetails))
      //     .then((_) {
      //   purchaseCompleter.complete();
      // });
    }
    await purchaseCompleter.future; // Wait until purchase completes
  }

  finishPaymentSubscription() async {
    final Completer<void> completer = Completer();
    final wrapperTransaction = SKPaymentQueueWrapper();
    final List<SKPaymentTransactionWrapper> transations =
        await wrapperTransaction.transactions();
    for (var transation in transations) {
      wrapperTransaction.finishTransaction(transation);
    }

    await inAppPurchased
        .buyNonConsumable(
            purchaseParam: PurchaseParam(
                productDetails:
                    _products.singleWhere((ProductDetails e) => e.id == "")))
        .then((_) {
      completer.complete();
    });
  }
}
