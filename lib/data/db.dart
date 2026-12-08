import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'db.g.dart';

class Skills extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();

  /// ARGB colour value.
  IntColumn get color => integer()();

  /// Archived skills are hidden from pickers but keep colouring old clips.
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

@DataClassName('DiaryClip')
@TableIndex(name: 'clips_day', columns: {#day})
class Clips extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get skillId => integer().references(Skills, #id)();

  /// Local calendar day, `YYYY-MM-DD` (see day_key.dart).
  TextColumn get day => text()();

  /// File name relative to the storage folder, so moving the folder is cheap.
  TextColumn get fileName => text()();
  DateTimeColumn get recordedAt => dateTime()();
  IntColumn get durationMs => integer()();
  IntColumn get trimStartMs => integer().withDefault(const Constant(0))();

  /// Null means "until the end of the file".
  IntColumn get trimEndMs => integer().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get thumbName => text().nullable()();

  /// Order within the day.
  IntColumn get position => integer().withDefault(const Constant(0))();
}

class ClipWithSkill {
  const ClipWithSkill(this.clip, this.skill);
  final DiaryClip clip;
  final Skill skill;
}

extension DiaryClipX on DiaryClip {
  /// Length of the trimmed range that the player shows.
  int get playMs => (trimEndMs ?? durationMs) - trimStartMs;
}

const defaultSkillColor = 0xFF1E88E5;

@DriftDatabase(tables: [Skills, Clips])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'practice_diary'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(skills).insert(
        SkillsCompanion.insert(name: 'Guitar', color: defaultSkillColor),
      );
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  // --- Skills ---------------------------------------------------------------

  Stream<List<Skill>> watchSkills({bool includeArchived = false}) {
    final q = select(skills)..orderBy([(s) => OrderingTerm.asc(s.id)]);
    if (!includeArchived) q.where((s) => s.archived.equals(false));
    return q.watch();
  }

  Future<int> addSkill(String name, int color) =>
      into(skills).insert(SkillsCompanion.insert(name: name, color: color));

  Future<void> updateSkill(Skill skill) => update(skills).replace(skill);

  // --- Clips ----------------------------------------------------------------

  /// Day key → ids of the skills practised that day, for days in [from, to].
  ///
  /// Reads only the database, never the video files, so month scrolling stays
  /// cheap.
  Stream<Map<String, List<int>>> watchDaySkills(String from, String to) {
    final q = selectOnly(clips, distinct: true)
      ..addColumns([clips.day, clips.skillId])
      ..where(clips.day.isBetweenValues(from, to))
      ..orderBy([OrderingTerm.asc(clips.skillId)]);
    return q.watch().map((rows) {
      final result = <String, List<int>>{};
      for (final r in rows) {
        result
            .putIfAbsent(r.read(clips.day)!, () => [])
            .add(r.read(clips.skillId)!);
      }
      return result;
    });
  }

  Stream<List<ClipWithSkill>> watchDay(String day) {
    final q =
        select(clips)
            .join([innerJoin(skills, skills.id.equalsExp(clips.skillId))])
          ..where(clips.day.equals(day))
          ..orderBy([
            OrderingTerm.asc(clips.position),
            OrderingTerm.asc(clips.recordedAt),
          ]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          ClipWithSkill(r.readTable(clips), r.readTable(skills)),
      ],
    );
  }

  /// Inserts a clip at the end of its day.
  Future<int> addClip({
    required int skillId,
    required String day,
    required String fileName,
    required DateTime recordedAt,
    required int durationMs,
    int trimStartMs = 0,
    int? trimEndMs,
    String? note,
    String? thumbName,
  }) {
    return transaction(() async {
      final maxPos = clips.position.max();
      final last =
          await (selectOnly(clips)
                ..addColumns([maxPos])
                ..where(clips.day.equals(day)))
              .map((r) => r.read(maxPos))
              .getSingle();
      return into(clips).insert(
        ClipsCompanion.insert(
          skillId: skillId,
          day: day,
          fileName: fileName,
          recordedAt: recordedAt,
          durationMs: durationMs,
          trimStartMs: Value(trimStartMs),
          trimEndMs: Value(trimEndMs),
          note: Value(note),
          thumbName: Value(thumbName),
          position: Value(last == null ? 0 : last + 1),
        ),
      );
    });
  }

  Future<void> deleteClip(int id) =>
      (delete(clips)..where((c) => c.id.equals(id))).go();
}
