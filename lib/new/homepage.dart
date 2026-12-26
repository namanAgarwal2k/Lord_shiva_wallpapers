import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shiv_wallpaper/models/wallpaper.dart';
import '../main.dart';
import 'appDrawer.dart';
import 'fullscreen.dart';
import 'wallpaper_provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class HomePage extends StatefulHookConsumerWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  InterstitialAd? _interstitialAd;
  bool interstitialAdLoaded = false;
  // late NativeAdWidget nativeAdWidget;

  // TODO: replace this test ad unit with your own ad unit.
  final adUnitId = 'ca-app-pub-5328933201523290/2099069206';

  @override
  void initState() {
    loadInterstitialAd();
    // nativeAdWidget = NativeAdWidget();
    super.initState();
  }

  /// Loads an interstitial ad.
  void loadInterstitialAd() {
    InterstitialAd.load(
        adUnitId: adUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          // Called when an ad is successfully received.
          onAdLoaded: (ad) {
            debugPrint('$ad loaded.');
            // Keep a reference to the ad so you can show it later.
            setState(() {
              _interstitialAd = ad;
              interstitialAdLoaded = true;
            });
          },
          // Called when an ad request failed.
          onAdFailedToLoad: (LoadAdError error) {
            debugPrint('InterstitialAd failed to load: $error');
          },
        ));
  }

  void _showInterstitialAd(String imgPath) {
    if (interstitialAdLoaded) {
      _interstitialAd?.show();
      _interstitialAd?.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (ad) {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => Fullscreen(
                      url: imgPath,
                    )),
          );
          loadInterstitialAd();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          print('Interstitial Ad failed to show: $error');
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => Fullscreen(
                      url: imgPath,
                    )),
          );
        },
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => Fullscreen(
                  url: imgPath,
                )),
      );
    }
  }

  Future<void> _refreshCatalogue() async {
    ref.invalidate(wallpaperCatalogueProvider);
    await ref.read(wallpaperCatalogueProvider.future);
  }

  @override
  void dispose() {
    setState(() {
      _interstitialAd?.dispose();
      interstitialAdLoaded = false;
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final watchState = ref.watch(wallpaperCatalogueProvider);

    return Scaffold(
        appBar: AppBar(
            toolbarHeight: 50,
            title: Center(
              child: Text(
                'Jai BholeNath',
                style: TextStyle(
                    fontWeight: FontWeight.w400,
                    color: Colors.blue,
                    letterSpacing: 1),
              ),
            ),
            actions: [
              IconButton(
                  icon: Icon(MyApp.themeNotifier.value == ThemeMode.light
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode),
                  onPressed: () {
                    MyApp.themeNotifier.value =
                        MyApp.themeNotifier.value == ThemeMode.light
                            ? ThemeMode.dark
                            : ThemeMode.light;
                  }),
              // IconButton(
              //     onPressed: () {
              //       navigatorKey.currentState?.pushNamed(
              //         NotificationScreen.route,
              //       );
              //     },
              //     icon: Icon(Icons.notifications))
            ]),
        drawer: AppDrawer(),
        body: watchState.when(
          data: (catalogue) {
            return RefreshIndicator(
              onRefresh: _refreshCatalogue,
              child: _WallpaperGrid(
                wallpapers: catalogue.wallpapers,
                onOpen: _showInterstitialAd,
              ),
            );
          },
          error: (error, stackTrace) {
            return RefreshIndicator(
              onRefresh: _refreshCatalogue,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline,
                                size: 48, color: Colors.redAccent),
                            const SizedBox(height: 12),
                            const Text(
                              'Could not load wallpapers.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 18),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              error.toString(),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _refreshCatalogue,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          loading: () {
            return const Center(
                child: CircularProgressIndicator(
              color: Colors.red,
            ));
          },
        ));
  }
}

class _WallpaperGrid extends StatelessWidget {
  const _WallpaperGrid({
    Key? key,
    required this.wallpapers,
    required this.onOpen,
  }) : super(key: key);

  final List<Wallpaper> wallpapers;
  final void Function(String imgPath) onOpen;

  @override
  Widget build(BuildContext context) {
    if (wallpapers.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 180),
          Center(child: Text('No wallpapers available right now.')),
        ],
      );
    }

    return StaggeredGridView.countBuilder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: wallpapers.length,
      crossAxisCount: 2,
      staggeredTileBuilder: (int index) {
        if (wallpapers.length > 1 &&
            (index % (wallpapers.length - 1) == 0) &&
            index != 0) {
          // Set the ad tile to span two columns and one row
          return StaggeredTile.count(2, 3.2); //2, 1.85
        } else {
          // Set the grid item tile to span one column and one row
          return StaggeredTile.count(1, 1.6);
        }
      },
      itemBuilder: (context, index) {
        final imgPath = wallpapers[index].imageUrl;
        return InkWell(
          onTap: () {
            onOpen(imgPath);
          },
          child: Padding(
            padding: const EdgeInsets.all(2.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                maxHeightDiskCache: 340,
                maxWidthDiskCache: 240,
                fit: BoxFit.cover,
                imageUrl: imgPath,
                progressIndicatorBuilder: (context, url, downloadProgress) =>
                    Center(
                  child: Padding(
                    padding: const EdgeInsets.all(58.0),
                    child: LinearProgressIndicator(
                        value: downloadProgress.progress),
                  ),
                ),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
          ),
        );
      },
    );
  }
}
