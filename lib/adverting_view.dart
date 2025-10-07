import 'package:app_purchases_flutter/services/advertising.dart';
import 'package:app_purchases_flutter/store_config.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

class AdvertingView extends StatefulWidget {
  const AdvertingView({super.key});

  @override
  State<AdvertingView> createState() => _AdvertingViewState();
}

class _AdvertingViewState extends State<AdvertingView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        context.read<Advertising>().intialized();
      },
    );
    getDataList();
  }

  //  data.banner != null ? AdWidget(ad: data.banner!) : const SizedBox(),

  List<Object> stringList = [
    "hello",
    "hello1",
    "hello",
    "hello1",
    "hello",
    "hello1",
    "hello",
    "hello1",
    "hello",
    "hello1",
    "hello",
    "hello1",
    "hello",
    "hello1",
    "hello",
    "hello1",
    "hello",
    "hello1",
    "hello",
    "hello1",
    "hello",
    "hello1",
    "hello",
    "hello1",
    "hello",
    "hello1",
    "hello",
    "hello1",
    "hello",
    "hello1",
  ];

  getDataList() {
    for (var i = stringList.length - 3; i > 3; i -= 7) {
      stringList.insert(
          i,
          BannerAd(
            size: AdSize.fullBanner,
            adUnitId: StoreConfig.bannerAdUnitId!,
            listener: context.read<Advertising>().bannerListener,
            request: const AdRequest(),
          )..load());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<Advertising>(builder: (context, data, _) {
      return Scaffold(
          appBar: AppBar(
            title: const Text("Add Mob"),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: IconButton(
                    onPressed: () {
                      context.read<Advertising>().showRewardAdd();
                    },
                    icon: const Icon(Icons.done)),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView.builder(
              itemBuilder: (context, index) {
                if (stringList[index] is String) {
                  return Card(
                    child: ListTile(
                      onTap: () {
                        context.read<Advertising>().showIntertitalAdd();
                      },
                      title: Text("Testing $index"),
                    ),
                  );
                } else if (stringList[index] is BannerAd) {
                  return Container(
                    height: 60,
                    color: Colors.white,
                    child: AdWidget(ad: stringList[index] as BannerAd),
                  );
                } else {
                  return const SizedBox();
                }
              },
              itemCount: stringList.length,
            ),
          ));
    });
  }
}
