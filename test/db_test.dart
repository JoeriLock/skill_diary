import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practice_diary/data/db.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() => db.close());

  Future<int> clip(int skill, String day, {int ms = 60000}) => db.addClip(
    skillId: skill,
    day: day,
    fileName: '$day.mp4',
    recordedAt: DateTime.now(),
    durationMs: ms,
  );

  test('seeds Guitar on first open', () async {
    final skills = await db.watchSkills().first;
    expect(skills.map((s) => s.name), ['Guitar']);
  });

  test('day dots are distinct skills within the range', () async {
    final guitar = (await db.watchSkills().first).single.id;
    final juggling = await db.addSkill('Juggling', 0xFFE53935);
    await clip(guitar, '2026-12-01');
    await clip(guitar, '2026-12-01');
    await clip(juggling, '2026-12-01');
    await clip(juggling, '2026-12-15');
    await clip(guitar, '2027-01-02'); // outside range

    final dots = await db.watchDaySkills('2026-11-30', '2027-01-01').first;
    expect(dots, {
      '2026-12-01': [guitar, juggling],
      '2026-12-15': [juggling],
    });
  });

  test('clips keep insertion order within a day', () async {
    final guitar = (await db.watchSkills().first).single.id;
    final a = await clip(guitar, '2026-12-08');
    final b = await clip(guitar, '2026-12-08');
    await clip(guitar, '2026-12-09');

    final day = await db.watchDay('2026-12-08').first;
    expect(day.map((c) => c.clip.id), [a, b]);
    expect(day.map((c) => c.clip.position), [0, 1]);
    expect(day.first.skill.name, 'Guitar');
  });

  test('playMs uses the trim range', () async {
    final guitar = (await db.watchSkills().first).single.id;
    await db.addClip(
      skillId: guitar,
      day: '2026-12-08',
      fileName: 'x.mp4',
      recordedAt: DateTime.now(),
      durationMs: 60000,
      trimStartMs: 5000,
      trimEndMs: 50000,
    );
    final c = (await db.watchDay('2026-12-08').first).single.clip;
    expect(c.playMs, 45000);
  });

  test('delete removes the clip', () async {
    final guitar = (await db.watchSkills().first).single.id;
    final id = await clip(guitar, '2026-12-08');
    await db.deleteClip(id);
    expect(await db.watchDay('2026-12-08').first, isEmpty);
  });
}
