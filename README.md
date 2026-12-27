# shiv_wallpaper

Lord shiv wallpaper app.
Download the app from playstore:
https://play.google.com/store/apps/details?id=com.sudoStudio.shiv_wallpaper

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://flutter.dev/docs/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://flutter.dev/docs/cookbook)

For help getting started with Flutter, view our
[online documentation](https://flutter.dev/docs), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# Screen Shots
<img width="246" alt="sw6" src="https://user-images.githubusercontent.com/68550040/161701157-72465ac4-aa36-470a-9267-b6655741f71d.png">

## Cloud images & Cloudflare

The consumer app loads `https://lord-shiva-wallpapers.pages.dev/catalogue.json`, caches it on device, and falls back to the bundled catalogue when the network request fails. Wallpaper images are served from Cloudflare Pages, with bundled copies used when a `/images/v2/` download fails. Admin uploads stay in review until they are approved. Details, hosted paths, and redeploy steps are in [`docs/CLOUD_IMAGES_AND_CLOUDFLARE.md`](docs/CLOUD_IMAGES_AND_CLOUDFLARE.md).
