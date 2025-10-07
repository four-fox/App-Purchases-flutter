import 'dart:io';

import 'package:app_purchases_flutter/constant.dart';
import 'package:app_purchases_flutter/isolates_example.dart';
import 'package:app_purchases_flutter/paywalls.dart';
import 'package:app_purchases_flutter/services/advertising.dart';
import 'package:app_purchases_flutter/single_ton_data.dart';
import 'package:app_purchases_flutter/store_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
  if (Platform.isIOS) {
    StoreConfig(store: Store.appStore, apiKey: appleApiKey);
  } else if (Platform.isAndroid) {
    StoreConfig(store: Store.playStore, apiKey: googleApiKey);
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  configureSdk() async {
    PurchasesConfiguration configuration;
    configuration = PurchasesConfiguration(StoreConfig.instance.apiKey)
      ..appUserID = null
      ..purchasesAreCompletedBy = const PurchasesAreCompletedByRevenueCat();

    await Purchases.configure(configuration);
  }

  fetchTheCurrentUserActiveEntitlement() async {
    appData.appUserId = await Purchases.appUserID;
    Purchases.addCustomerInfoUpdateListener(
      (customerInfo) async {
        CustomerInfo customerInfo = await Purchases.getCustomerInfo();
        EntitlementInfo? entitlementInfo =
            customerInfo.entitlements.all[entitlementID];
        appData.entitlementActive = entitlementInfo?.isActive ?? false;
        setState(() {});
      },
    );
  }

  @override
  void initState() {
    super.initState();
    configureSdk(); // Configure the purchased
    fetchTheCurrentUserActiveEntitlement(); // Fetch the current active user entitlement
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => Advertising(MobileAds.instance.initialize()))
      ],
      builder: (context, child) {
        return MaterialApp(
          title: 'Flutter Demo',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
          ),
          // home: const MyHomePage(title: 'Flutter Demo Home Page'),
          home: const RepoScreen(),
        );
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() async {
    if (appData.entitlementActive) {
      setState(() {
        _counter++;
      });
    } else {
      Offerings? offering;
      try {
        offering = await Purchases.getOfferings();
      } on PlatformException catch (e) {
        await showDialog(
            context: context,
            builder: (context) => AlertDialog(
                  title: const Text("Error"),
                  content: Text(e.message ?? "Unknown error"),
                  actions: [
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text("OK"),
                    )
                  ],
                ));
      }
      if (offering == null || offering.current == null) {
        // offerings are empty, show a message to your user
      } else {
        await showModalBottomSheet(
            useRootNavigator: true,
            isDismissible: true,
            isScrollControlled: true,
            backgroundColor: const Color.fromRGBO(30, 28, 33, 1.0),
            context: context,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
            ),
            builder: (context) {
              return StatefulBuilder(
                builder: (context, setState) {
                  return Paywall(
                    offering: offering!.current!,
                  );
                },
              );
            });
      }
    }

    void incrementCounter2() async {
      if (appData.entitlementActive) {
      } else {
        List<StoreProduct> product;
        product = await Purchases.getProducts([]);

        if (product.isEmpty) {
        } else {
          product.map((data) async {
            await showModalBottomSheet(
                useRootNavigator: true,
                isDismissible: true,
                isScrollControlled: true,
                backgroundColor: const Color.fromRGBO(30, 28, 33, 1.0),
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(25.0)),
                ),
                builder: (context) {
                  return StatefulBuilder(
                    builder: (context, setState) {
                      return ListView.builder(
                        itemBuilder: (context, index) {
                          return Text(product[index].description);
                        },
                        itemCount: product.length,
                      );
                    },
                  );
                });
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column(
          // Column is also a layout widget. It takes a list of children and
          // arranges them vertically. By default, it sizes itself to fit its
          // children horizontally, and tries to be as tall as its parent.
          //
          // Column has various properties to control how it sizes itself and
          // how it positions its children. Here we use mainAxisAlignment to
          // center the children vertically; the main axis here is the vertical
          // axis because Columns are vertical (the cross axis would be
          // horizontal).
          //
          // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
          // action in the IDE, or press "p" in the console), to see the
          // wireframe for each widget.
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              'You have pushed the button this many times:',
            ),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}
