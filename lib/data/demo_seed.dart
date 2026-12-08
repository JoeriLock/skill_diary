import 'dart:math';

import 'day_key.dart';
import 'db.dart';

/// Fills the last ~10 weeks with fake clips (no video files) so the calendar
/// and day view can be tried before recording works. Debug builds only.
Future<void> seedDemoData(AppDatabase db) async {
  final rnd = Random(42);
  final existing = await db.select(db.skills).get();
  int skillId(String name) {
    final s = existing.where((s) => s.name == name);
    return s.isEmpty ? -1 : s.first.id;
  }

  var guitar = skillId('Guitar');
  if (guitar < 0) guitar = await db.addSkill('Guitar', defaultSkillColor);
  var juggling = skillId('Juggling');
  if (juggling < 0) juggling = await db.addSkill('Juggling', 0xFFE53935);

  final today = dateOnly(DateTime.now());
  await db.transaction(() async {
    for (var i = 1; i <= 70; i++) {
      final day = addDays(today, -i);
      for (final (id, chance) in [(guitar, 0.6), (juggling, 0.25)]) {
        if (rnd.nextDouble() > chance) continue;
        final count = 1 + rnd.nextInt(2);
        for (var n = 0; n < count; n++) {
          final duration = 30000 + rnd.nextInt(150000);
          await db.addClip(
            skillId: id,
            day: dayKey(day),
            fileName: 'demo_${dayKey(day)}_${id}_$n.mp4',
            recordedAt: day.add(Duration(hours: 18, minutes: n * 20)),
            durationMs: duration,
            trimStartMs: 4000,
            trimEndMs: duration - 3000,
            note: n == 0 && rnd.nextBool() ? 'Demo clip' : null,
          );
        }
      }
    }
  });
}
