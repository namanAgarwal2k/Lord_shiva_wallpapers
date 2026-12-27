import 'package:flutter_test/flutter_test.dart';
import 'package:shiva_sanctum_admin/main.dart';
import 'package:shiva_sanctum_admin/services/admin_api_client.dart';
import 'package:shiva_shared/shiva_shared.dart';

class FakeAdminClient extends AdminApiClient {
  FakeAdminClient() : super(baseUrl: 'http://localhost', token: 'test');

  final drafts = <DraftItem>[
    DraftItem(
      id: 'draft-1',
      kind: 'drop',
      status: 'pending_review',
      createdAt: '2026-12-27T00:00:00Z',
      source: 'ai',
      wallpaper: WallpaperItem(
        id: 'ai-1',
        title: const LocalizedText(en: 'Kailash Draft', hi: 'कैलाश ड्राफ्ट'),
        collectionId: 'adiyogi-minimal',
        imageUrl: 'draft://ai-1',
        ultraHdUrl: null,
        liveMotionUrl: null,
        type: WallpaperType.static4k,
        depthReady: true,
        amoledPureBlack: true,
        isPremium: false,
        tags: const ['ai'],
        createdAt: '2026-12-27T00:00:00Z',
      ),
    ),
  ];

  @override
  Future<List<DraftItem>> fetchDrafts() async => List.of(drafts);

  @override
  Future<void> approve(String id) async {
    drafts.removeWhere((draft) => draft.id == id);
  }

  @override
  Future<void> reject(String id) async {
    drafts.removeWhere((draft) => draft.id == id);
  }

  @override
  Future<DraftItem> generateDrop(String mood) async {
    return drafts.first;
  }
}

void main() {
  testWidgets('Admin login opens the draft queue', (tester) async {
    await tester.pumpWidget(AdminApp(client: FakeAdminClient()));
    await tester.pumpAndSettle();
    expect(find.text('Draft Review Queue'), findsOneWidget);
    expect(find.text('Kailash Draft'), findsOneWidget);
    expect(find.text('Approve & Publish'), findsOneWidget);
  });
}
