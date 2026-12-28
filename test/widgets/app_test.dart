import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ratpdf/app.dart';
import 'package:ratpdf/core/constants/app_colors.dart';
import 'package:ratpdf/data/models/file_record.dart';
import 'package:ratpdf/features/home/tool_catalog.dart';
import 'package:ratpdf/providers/file_library_provider.dart';
import 'package:ratpdf/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLibrary extends FileLibrary {
  @override
  Future<List<FileRecord>> build() async => [
        FileRecord(
          id: '1',
          path: '/files/Invoice.pdf',
          size: 2048,
          category: 'converted',
          createdAt: DateTime(2026, 1, 5, 9, 30),
        ),
        FileRecord(
          id: '2',
          path: '/files/Notes.txt',
          size: 100,
          category: 'ocr',
          createdAt: DateTime(2026, 1, 4),
        ),
      ];
}

Future<void> openHome(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(1080, 2400)
    ..devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'storage_prompt_done': true});
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        preferencesProvider.overrideWithValue(preferences),
        fileLibraryProvider.overrideWith(_FakeLibrary.new),
      ],
      child: const RatPdfApp(),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

ThemeData themeOf(WidgetTester tester) =>
    Theme.of(tester.element(find.text('Tools')));

void main() {
  testWidgets('home shows recent files and starts in the light theme',
      (tester) async {
    await openHome(tester);
    expect(find.text('Invoice.pdf'), findsOneWidget);
    expect(themeOf(tester).brightness, Brightness.light);
  });

  testWidgets('theme and accent colour can be changed and are stored',
      (tester) async {
    await openHome(tester);
    await tester.tap(find.byTooltip('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Blue'));
    await tester.pumpAndSettle();
    expect(themeOf(tester).colorScheme.primary, AppAccent.blue.color);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(themeOf(tester).brightness, Brightness.dark);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('accent'), 'blue');
    expect(preferences.getString('theme_mode'), 'dark');
  });

  testWidgets('every tool opens', (tester) async {
    await openHome(tester);
    for (final tool in toolCatalog) {
      await tester.tap(find.text(tool.label));
      await tester.pumpAndSettle();
      expect(find.byType(BackButton), findsOneWidget, reason: tool.label);
      expect(tester.takeException(), isNull, reason: tool.label);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('files can be filtered and searched', (tester) async {
    await openHome(tester);
    await tester.tap(find.byTooltip('Files'));
    await tester.pumpAndSettle();
    expect(find.text('Notes.txt'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Notes.txt'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
  });
}
