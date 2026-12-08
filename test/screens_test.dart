import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:practice_diary/app.dart';
import 'package:practice_diary/data/day_key.dart';
import 'package:practice_diary/data/db.dart';
import 'package:practice_diary/data/providers.dart';
import 'package:practice_diary/ui/common/skill_dot.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const PracticeDiaryApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('calendar shows a dot on a day with a clip, tap opens the day', (
    tester,
  ) async {
    final today = dayKey(DateTime.now());
    await tester.runAsync(() async {
      final guitar = (await db.watchSkills().first).single.id;
      await db.addClip(
        skillId: guitar,
        day: today,
        fileName: 'a.mp4',
        recordedAt: DateTime.now(),
        durationMs: 83000,
        note: 'Scales at 90 bpm',
      );
    });

    await pumpApp(tester);
    final cell = find.byKey(ValueKey('day-$today'));
    expect(cell, findsOneWidget);
    expect(
      find.descendant(of: cell, matching: find.byType(SkillDot)),
      findsOneWidget,
    );

    await tester.tap(cell);
    await tester.pumpAndSettle();
    expect(find.text('1:23'), findsOneWidget);
    expect(find.text('Scales at 90 bpm'), findsOneWidget);
    expect(find.text('4 weeks ago'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });
}
