import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'day_key.dart';
import 'db.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// All skills, archived included, keyed by id (old clips still need colours).
final skillsByIdProvider = StreamProvider<Map<int, Skill>>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSkills(includeArchived: true)
      .map((list) => {for (final s in list) s.id: s}),
);

final activeSkillsProvider = StreamProvider<List<Skill>>(
  (ref) => ref.watch(databaseProvider).watchSkills(),
);

/// Skill ids per day for the 6-week grid of a month.
final monthDotsProvider = StreamProvider.autoDispose
    .family<Map<String, List<int>>, DateTime>((ref, month) {
      final grid = monthGridDays(month);
      return ref
          .watch(databaseProvider)
          .watchDaySkills(dayKey(grid.first), dayKey(grid.last));
    });

final dayClipsProvider = StreamProvider.autoDispose
    .family<List<ClipWithSkill>, String>(
      (ref, day) => ref.watch(databaseProvider).watchDay(day),
    );
