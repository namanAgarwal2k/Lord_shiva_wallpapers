import 'package:flutter/material.dart';
import 'package:shiv_wallpaper/app_scope.dart';
import 'package:shiv_wallpaper/screens/darshan_viewer.dart';
import 'package:shiv_wallpaper/theme/sanctum_theme.dart';
import 'package:shiv_wallpaper/widgets/wallpaper_art.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  String _filter = 'all';
  String? _collectionId;

  @override
  Widget build(BuildContext context) {
    final app = SanctumScope.of(context);
    final catalogue = app.catalogue!;
    var items = catalogue.wallpapers;
    if (_collectionId != null) {
      items = items.where((item) => item.collectionId == _collectionId).toList();
    }
    if (_filter == '4k') {
      items = items.where((item) => item.isFourK).toList();
    } else if (_filter == 'depth') {
      items = items.where((item) => item.depthReady).toList();
    } else if (_filter == 'live') {
      items = items.where((item) => item.isLive).toList();
    } else if (_filter == 'saved') {
      items = items.where((item) => app.favorites.contains(item.id)).toList();
    }

    return Column(
      children: [
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _chip(app.t('filterAll'), 'all'),
              _chip(app.t('filter4k'), '4k'),
              _chip(app.t('filterDepth'), 'depth'),
              _chip(app.t('filterLive'), 'live'),
              _chip(app.localeCode == 'hi' ? 'सहेजे' : 'Saved', 'saved'),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _collectionChip(app.localeCode == 'hi' ? 'सभी संग्रह' : 'All collections', null),
              for (final collection in catalogue.collections)
                _collectionChip(collection.title.resolve(app.localeCode), collection.id),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    app.localeCode == 'hi' ? 'कोई दर्शन नहीं मिला' : 'No darshan in this filter',
                    style: const TextStyle(color: SanctumColors.ash),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 9 / 16,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => DarshanViewer(wallpaper: item)),
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Hero(
                              tag: 'darshan-${item.id}',
                              child: WallpaperArtImage(url: item.imageUrl),
                            ),
                            Align(
                              alignment: Alignment.bottomLeft,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                color: const Color(0x99050508),
                                child: Text(
                                  item.title.resolve(app.localeCode),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: SanctumColors.ivory, fontSize: 13),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _chip(String label, String value) {
    final selected = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _filter = value),
      ),
    );
  }

  Widget _collectionChip(String label, String? id) {
    final selected = _collectionId == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _collectionId = id),
      ),
    );
  }
}
