import 'package:flutter_test/flutter_test.dart';
import 'package:shiv_wallpaper/models/wallpaper.dart';

void main() {
  test('wallpaper model keeps id and imageUrl', () {
    const wallpaper = Wallpaper(
      id: 'shiva-001',
      imageUrl: 'https://lord-shiva-wallpapers.pages.dev/images/shiva-001.jpg',
    );

    expect(wallpaper.id, 'shiva-001');
    expect(
      wallpaper.imageUrl,
      'https://lord-shiva-wallpapers.pages.dev/images/shiva-001.jpg',
    );
  });
}
