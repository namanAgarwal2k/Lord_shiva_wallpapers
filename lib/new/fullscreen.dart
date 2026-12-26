import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_wallpaper_manager/flutter_wallpaper_manager.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:shiv_wallpaper/new/dialog_screen.dart';
import 'package:shiv_wallpaper/new/local_notification_scheduler.dart';

class Fullscreen extends StatelessWidget {
  const Fullscreen({required this.url, Key? key}) : super(key: key);
  final String url;
  _save() async {
    var response = await Dio()
        .get(url, options: Options(responseType: ResponseType.bytes));
    await ImageGallerySaver.saveImage(Uint8List.fromList(response.data),
        quality: 60, name: "jai_mahadev");
    await LocalNotificationScheduler.instance.schedulePostEngagementFollowUp();
  }

  setWallpaper() async {
    int location = WallpaperManager.HOME_SCREEN;
    var file = await DefaultCacheManager().getSingleFile(url);
    WallpaperManager.setWallpaperFromFile(file.path, location);
    await LocalNotificationScheduler.instance.schedulePostEngagementFollowUp();
  }

  setLockScreen() async {
    int location = WallpaperManager.LOCK_SCREEN;
    var file = await DefaultCacheManager().getSingleFile(url);
    WallpaperManager.setWallpaperFromFile(file.path, location);
    await LocalNotificationScheduler.instance.schedulePostEngagementFollowUp();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 2,
        ),
        extendBodyBehindAppBar: true,
        body: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: CachedNetworkImage(
                fit: BoxFit.cover,
                imageUrl: url,
                progressIndicatorBuilder: (context, url, downloadProgress) =>
                    Center(
                        child: Padding(
                  padding: const EdgeInsets.all(58.0),
                  child:
                      LinearProgressIndicator(value: downloadProgress.progress),
                )),
              ),
            ),
            Positioned(
              bottom: 15,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    style: ButtonStyle(
                        shape:
                            WidgetStateProperty.all<RoundedRectangleBorder>(
                                RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                    side: BorderSide(color: Colors.amber))),
                        backgroundColor:
                            WidgetStateProperty.all<Color>(Colors.blue)),
                    onPressed: () {
                      optionDialog(
                        context: context,
                        onPressedFirst: () {
                          setWallpaper();
                          toast('Set as HomeScreen successfully');
                        },
                        onPressedSecond: () {
                          setLockScreen();
                          toast('Set as LockScreen successfully');
                        },
                        onPressedThird: () {
                          _save();
                          toast('Saved in gallery successfully');
                        },
                      );
                    },
                    child: const Text(
                      'Set',
                      style: TextStyle(
                          fontSize: 24, color: Colors.white, letterSpacing: 2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ));
  }
}
