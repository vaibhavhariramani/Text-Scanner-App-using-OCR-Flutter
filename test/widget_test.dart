import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:text_scanner/main.dart';
import 'package:text_scanner/recognizer.dart';
import 'package:text_scanner/scan_store.dart';

class FakeReader implements TextReader {
  @override
  Future<String> read(String imagePath, ScanLanguage language) async => 'hi';
}

void main() {
  late ScanStore store;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    store = ScanStore();
  });

  Scan scan(String id, String text) =>
      Scan(id: id, text: text, createdAt: DateTime(2026, 12, 28));

  test('store keeps newest first, updates in place and deletes', () async {
    await store.save(scan('1', 'one'));
    await store.save(scan('2', 'two'));
    await store.save(scan('1', 'one edited'));
    expect((await store.load()).map((s) => s.text), ['two', 'one edited']);
    await store.delete('2');
    expect((await store.load()).single.id, '1');
    await store.clear();
    expect(await store.load(), isEmpty);
  });

  test('title is the first line with text', () {
    expect(scan('1', '\n  \n Milk \nEggs').title, 'Milk');
    expect(scan('1', ' ').title, 'Empty scan');
  });

  testWidgets('search filters scans, and an edit is kept', (tester) async {
    await store.save(scan('1', 'Shopping list\nMilk'));
    await store.save(scan('2', 'Train times'));
    await tester.pumpWidget(TextScannerApp(store: store, reader: FakeReader()));
    await tester.pumpAndSettle();
    expect(find.text('Train times'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Search your scans'), 'milk');
    await tester.pumpAndSettle();
    expect(find.text('Train times'), findsNothing);

    await tester.ensureVisible(find.text('Shopping list'));
    await tester.tap(find.text('Shopping list'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Shopping list\nBread');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect((await store.load()).last.text, 'Shopping list\nBread');
  });
}
