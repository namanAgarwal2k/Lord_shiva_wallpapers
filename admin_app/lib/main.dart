import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shiva_shared/shiva_shared.dart';
import 'package:shiva_sanctum_admin/services/admin_api_client.dart';

const _black = Color(0xFF050508);
const _charcoal = Color(0xFF111218);
const _gold = Color(0xFFD4AF37);
const _ash = Color(0xFFA8AAB8);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key, this.storage, this.client});

  final FlutterSecureStorage? storage;
  final AdminApiClient? client;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shiva Sanctum Admin',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _black,
        colorScheme: const ColorScheme.dark(primary: _gold, surface: _charcoal),
      ),
      home: AdminGate(storage: storage ?? const FlutterSecureStorage(), client: client),
    );
  }
}

class AdminGate extends StatefulWidget {
  const AdminGate({super.key, required this.storage, this.client});

  final FlutterSecureStorage storage;
  final AdminApiClient? client;

  @override
  State<AdminGate> createState() => _AdminGateState();
}

class _AdminGateState extends State<AdminGate> {
  final _url = TextEditingController(text: 'https://lord-shiva-wallpapers.pages.dev');
  final _token = TextEditingController(text: 'DEMO_ADMIN_TOKEN_CHANGE_ME');
  AdminApiClient? _client;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    if (widget.client != null) {
      _client = widget.client;
      setState(() => _ready = true);
      return;
    }
    final url = await widget.storage.read(key: 'worker_url');
    final token = await widget.storage.read(key: 'admin_token');
    if (url != null) _url.text = url;
    if (token != null) _token.text = token;
    setState(() => _ready = true);
  }

  Future<void> _login() async {
    await widget.storage.write(key: 'worker_url', value: _url.text.trim());
    await widget.storage.write(key: 'admin_token', value: _token.text.trim());
    setState(() {
      _client = AdminApiClient(baseUrl: _url.text.trim(), token: _token.text.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: _gold)));
    }
    if (_client == null) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Shiva Sanctum Admin', style: TextStyle(color: _gold, fontSize: 28, fontFamily: 'Georgia')),
                const SizedBox(height: 8),
                const Text('Private sideload tool. Never upload this APK to Google Play.', style: TextStyle(color: _ash)),
                const SizedBox(height: 24),
                TextField(controller: _url, decoration: const InputDecoration(labelText: 'Worker base URL')),
                const SizedBox(height: 12),
                TextField(controller: _token, obscureText: true, decoration: const InputDecoration(labelText: 'Bearer token')),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _login,
                    style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _black),
                    child: const Text('Enter Sanctum Admin'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return AdminHome(client: _client!);
  }
}

class AdminHome extends StatefulWidget {
  const AdminHome({super.key, required this.client});

  final AdminApiClient client;

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DraftQueueScreen(client: widget.client),
      UploadScreen(client: widget.client),
      GenerateScreen(client: widget.client),
      FestivalScreen(client: widget.client),
    ];
    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox_outlined), label: 'Drafts'),
          NavigationDestination(icon: Icon(Icons.upload_outlined), label: 'Upload'),
          NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'AI Drop'),
          NavigationDestination(icon: Icon(Icons.flag_outlined), label: 'Festival'),
        ],
      ),
    );
  }
}

class DraftQueueScreen extends StatefulWidget {
  const DraftQueueScreen({super.key, required this.client});
  final AdminApiClient client;

  @override
  State<DraftQueueScreen> createState() => _DraftQueueScreenState();
}

class _DraftQueueScreenState extends State<DraftQueueScreen> {
  late Future<List<DraftItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.client.fetchDrafts();
  }

  Future<void> _reload() async {
    setState(() => _future = widget.client.fetchDrafts());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Draft Review Queue'), backgroundColor: _black),
      body: FutureBuilder<List<DraftItem>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load drafts: ${snapshot.error}', style: const TextStyle(color: _ash)),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: _gold));
          }
          final drafts = snapshot.data!;
          if (drafts.isEmpty) {
            return const Center(child: Text('No pending drafts', style: TextStyle(color: _ash)));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: drafts.length,
            itemBuilder: (context, index) {
              final draft = drafts[index];
              return Card(
                color: _charcoal,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(draft.wallpaper?.title.en ?? draft.mantra?.sanskrit ?? draft.id,
                          style: const TextStyle(color: _gold, fontSize: 18)),
                      const SizedBox(height: 6),
                      Text(draft.wallpaper?.title.hi ?? draft.mantra?.meaning.hi ?? '',
                          style: const TextStyle(color: _ash)),
                      if (draft.mantra != null) Text(draft.mantra!.sanskrit),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          FilledButton(
                            onPressed: () async {
                              try {
                                await widget.client.approve(draft.id);
                                await _reload();
                              } catch (error) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
                                }
                              }
                            },
                            style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _black),
                            child: const Text('Approve & Publish'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () async {
                              try {
                                await widget.client.reject(draft.id);
                                await _reload();
                              } catch (error) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
                                }
                              }
                            },
                            child: const Text('Reject'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key, required this.client});
  final AdminApiClient client;

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _en = TextEditingController();
  final _hi = TextEditingController();
  String _collection = 'adiyogi-minimal';
  bool _fourK = true;
  bool _depth = true;
  bool _live = false;
  bool _premium = false;
  String? _imagePath;
  String _status = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manual Upload'), backgroundColor: _black),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(controller: _en, decoration: const InputDecoration(labelText: 'Title EN')),
          TextField(controller: _hi, decoration: const InputDecoration(labelText: 'Title HI')),
          DropdownButton<String>(
            value: _collection,
            items: const [
              DropdownMenuItem(value: 'adiyogi-minimal', child: Text('Adiyogi Minimal')),
              DropdownMenuItem(value: 'amoled-pure-black', child: Text('AMOLED Pure Black')),
              DropdownMenuItem(value: 'jyotirlinga-twelve', child: Text('12 Jyotirlingas')),
              DropdownMenuItem(value: 'kailash-cosmic', child: Text('Kailash Cosmic')),
              DropdownMenuItem(value: 'live-darshan', child: Text('Live Darshan')),
              DropdownMenuItem(value: 'trishul-damaru', child: Text('Trishul & Damaru')),
            ],
            onChanged: (value) => setState(() => _collection = value ?? _collection),
          ),
          SwitchListTile(title: const Text('4K'), value: _fourK, onChanged: (v) => setState(() => _fourK = v)),
          SwitchListTile(title: const Text('Depth-Ready'), value: _depth, onChanged: (v) => setState(() => _depth = v)),
          SwitchListTile(title: const Text('Live / Parallax'), value: _live, onChanged: (v) => setState(() => _live = v)),
          SwitchListTile(title: const Text('Premium'), value: _premium, onChanged: (v) => setState(() => _premium = v)),
          OutlinedButton(
            onPressed: () async {
              final file = await ImagePicker().pickImage(source: ImageSource.gallery);
              setState(() => _imagePath = file?.path);
            },
            child: Text(_imagePath == null ? 'Pick image from gallery' : 'Image selected'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () async {
              if (_imagePath == null) {
                setState(() => _status = 'Pick an image before uploading');
                return;
              }
              final bytes = await File(_imagePath!).readAsBytes();
              await widget.client.uploadWallpaper({
                'title': {'en': _en.text, 'hi': _hi.text},
                'collectionId': _collection,
                'type': _live ? 'live_parallax' : (_fourK ? 'static_4k' : 'static_hd'),
                'depthReady': _depth,
                'isPremium': _premium,
                'tags': ['manual'],
                'imageBase64': base64Encode(bytes),
              });
              setState(() => _status = 'Saved to draft queue for review');
            },
            style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _black),
            child: const Text('Upload as draft'),
          ),
          if (_status.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_status, style: const TextStyle(color: _ash))),
        ],
      ),
    );
  }
}

class GenerateScreen extends StatefulWidget {
  const GenerateScreen({super.key, required this.client});
  final AdminApiClient client;

  @override
  State<GenerateScreen> createState() => _GenerateScreenState();
}

class _GenerateScreenState extends State<GenerateScreen> {
  String _mood = 'Somwar';
  String _status = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Drop'), backgroundColor: _black),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Generate a culturally guarded draft. Nothing publishes until you approve it.', style: TextStyle(color: _ash)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                for (final mood in ['Somwar', 'Adiyogi AMOLED', 'Kailash', 'Pradosh'])
                  ChoiceChip(
                    label: Text(mood),
                    selected: _mood == mood,
                    onSelected: (_) => setState(() => _mood = mood),
                  ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  final draft = await widget.client.generateDrop(_mood);
                  setState(() => _status = 'Queued ${draft.id} for review');
                },
                style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _black),
                child: const Text('Generate Trending AI Drop'),
              ),
            ),
            if (_status.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_status)),
          ],
        ),
      ),
    );
  }
}

class FestivalScreen extends StatefulWidget {
  const FestivalScreen({super.key, required this.client});
  final AdminApiClient client;

  @override
  State<FestivalScreen> createState() => _FestivalScreenState();
}

class _FestivalScreenState extends State<FestivalScreen> {
  final _badgeEn = TextEditingController(text: 'Somwar Darshan');
  final _badgeHi = TextEditingController(text: 'सोमवार दर्शन');
  final _titleEn = TextEditingController(text: 'Sacred Monday Blessings');
  final _titleHi = TextEditingController(text: 'पावन सोमवार आशीर्वाद');
  final _accent = TextEditingController(text: '#D4AF37');
  final _collection = TextEditingController(text: 'adiyogi-minimal');
  final _start = TextEditingController(text: '2026-12-28T00:00:00+05:30');
  final _end = TextEditingController(text: '2026-12-28T23:59:59+05:30');
  String _status = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Festival Banner'), backgroundColor: _black),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(controller: _badgeEn, decoration: const InputDecoration(labelText: 'Badge EN')),
          TextField(controller: _badgeHi, decoration: const InputDecoration(labelText: 'Badge HI')),
          TextField(controller: _titleEn, decoration: const InputDecoration(labelText: 'Title EN')),
          TextField(controller: _titleHi, decoration: const InputDecoration(labelText: 'Title HI')),
          TextField(controller: _accent, decoration: const InputDecoration(labelText: 'Accent hex')),
          TextField(controller: _collection, decoration: const InputDecoration(labelText: 'Featured collection')),
          TextField(controller: _start, decoration: const InputDecoration(labelText: 'Starts at')),
          TextField(controller: _end, decoration: const InputDecoration(labelText: 'Ends at')),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              await widget.client.updateFestival(
                FestivalBanner(
                  id: 'admin-festival',
                  badge: LocalizedText(en: _badgeEn.text, hi: _badgeHi.text),
                  title: LocalizedText(en: _titleEn.text, hi: _titleHi.text),
                  accentHex: _accent.text,
                  featuredCollectionId: _collection.text,
                  startsAt: _start.text,
                  endsAt: _end.text,
                ),
              );
              setState(() => _status = 'Festival banner updated');
            },
            style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _black),
            child: const Text('Update festival'),
          ),
          if (_status.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_status)),
        ],
      ),
    );
  }
}
