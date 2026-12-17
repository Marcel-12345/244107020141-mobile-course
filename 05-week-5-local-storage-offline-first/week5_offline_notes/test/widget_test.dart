import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:week5_offline_notes/features/notes/domain/entities/note.dart';
import 'package:week5_offline_notes/main.dart';
import 'package:week5_offline_notes/presentation/providers/notes_providers.dart';

Note _note(String title) => Note(title: title, updatedAt: DateTime(2026));

Widget _appWithNotes(List<Note> notes) {
  return ProviderScope(
    overrides: [notesProvider.overrideWith((ref) async => notes)],
    child: const MyApp(),
  );
}

void main() {
  testWidgets('search filters note titles without case sensitivity', (
    tester,
  ) async {
    await tester.pumpWidget(
      _appWithNotes([_note('Catatan Belanja'), _note('Rapat Mingguan')]),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'BELANJA');
    await tester.pumpAndSettle();

    expect(find.text('Catatan Belanja'), findsOneWidget);
    expect(find.text('Rapat Mingguan'), findsNothing);
  });

  testWidgets('shows an empty state when search has no matches', (
    tester,
  ) async {
    await tester.pumpWidget(_appWithNotes([_note('Catatan Belanja')]));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'perjalanan');
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada catatan yang cocok.'), findsOneWidget);
    expect(find.text('Coba kata kunci lain.'), findsOneWidget);
  });

  testWidgets('shows an empty state when there are no notes', (tester) async {
    await tester.pumpWidget(_appWithNotes(const []));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada catatan.'), findsOneWidget);
  });
}
