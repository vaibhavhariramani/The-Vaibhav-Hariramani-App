import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:vaibhav_app/content.dart';
import 'package:vaibhav_app/main.dart';

void main() {
  setUp(() => SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty());

  testWidgets('every listed article ships with a body', (tester) async {
    await tester.runAsync(() async {
      final articles = await loadArticles(rootBundle);
      expect(articles, isNotEmpty);
      expect({for (final a in articles) a.id}.length, articles.length);
      for (final a in articles) {
        expect((await loadArticleBody(rootBundle, a.id)).length,
            greaterThan(500), reason: a.id);
      }
    });
  });

  testWidgets('search, save and filter', (tester) async {
    final store = SavedStore();
    await tester.pumpWidget(VaibhavApp(saved: store));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'kubernetes');
    await tester.pumpAndSettle();
    expect(find.textContaining('Kubernetes: Orchestrating'), findsOneWidget);
    await tester.tap(find.byTooltip('Save').first);
    await tester.pumpAndSettle();
    expect(await store.load(), hasLength(1));
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.bookmark), findsOneWidget);
  });
}
