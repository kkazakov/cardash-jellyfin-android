import 'package:cardash_jellyfin/core/theme/app_theme.dart';
import 'package:cardash_jellyfin/data/models/jellyfin_library.dart';
import 'package:cardash_jellyfin/data/services/jellyfin_library_service.dart';
import 'package:cardash_jellyfin/features/settings/jellyfin_genre_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'jellyfin_fakes.dart';

void main() {
  testWidgets('groups genres, caps at five and returns the selection', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1024, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final gateway = FakeJellyfinLibraryGateway()
      ..genres = const ['Metal', 'Rock', 'Jazz', 'Pop', 'Folk', 'Blues'];
    final library = JellyfinLibraryService(
      connectionProvider: () => testJellyfinConnection,
      gateway: gateway,
    );
    List<JellyfinGenreSelection>? result;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () async {
                  result = await showJellyfinGenreDialog(
                    context,
                    library: library,
                    selected: const [],
                  );
                },
                child: const Text('Open genres'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open genres'));
    await tester.pumpAndSettle();

    expect(find.text('Random genres'), findsOneWidget);
    expect(find.text('Choose up to five genre families'), findsOneWidget);
    expect(find.text('0 / 5'), findsOneWidget);
    expect(find.text('Metal'), findsOneWidget);
    expect(find.text('Rock'), findsOneWidget);
    expect(find.text('Jazz'), findsOneWidget);
    expect(find.text('Pop'), findsOneWidget);
    expect(find.text('Folk'), findsOneWidget);
    expect(find.text('Blues'), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.text('Search genres'), findsOneWidget);
    expect(tester.takeException(), isNull);

    for (final label in const ['Metal', 'Rock', 'Jazz', 'Pop', 'Folk']) {
      await tester.tap(find.text(label));
      await tester.pump();
    }

    expect(find.text('5 / 5'), findsOneWidget);
    expect(find.text('Deselect one to choose another.'), findsOneWidget);

    // The sixth family stays disabled while five are selected.
    await tester.tap(find.text('Blues'));
    await tester.pump();
    expect(find.text('5 / 5'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.length, 5);
    expect(result!.map((entry) => entry.label), [
      'Metal',
      'Rock',
      'Jazz',
      'Pop',
      'Folk',
    ]);
  });

  testWidgets('search filters the two-column genre cards', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final gateway = FakeJellyfinLibraryGateway()
      ..genres = const ['Metal', 'Rock', 'Jazz'];
    final library = JellyfinLibraryService(
      connectionProvider: () => testJellyfinConnection,
      gateway: gateway,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  await showJellyfinGenreDialog(
                    context,
                    library: library,
                    selected: const [],
                  );
                },
                child: const Text('Open genres'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open genres'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'met');
    await tester.pump();
    expect(find.text('Metal'), findsOneWidget);
    expect(find.text('Rock'), findsNothing);
    expect(find.text('Jazz'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('No genres match that search.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
