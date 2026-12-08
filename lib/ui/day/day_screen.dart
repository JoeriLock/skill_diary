import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/day_key.dart';
import '../../data/db.dart';
import '../../data/providers.dart';
import '../common/format.dart';

class DayScreen extends ConsumerWidget {
  const DayScreen({super.key, required this.day});

  /// Day key, `YYYY-MM-DD`.
  final String day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = parseDayKey(day);
    final clips = ref.watch(dayClipsProvider(day));

    void notYet(String what) =>
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$what is not built yet')));

    return Scaffold(
      appBar: AppBar(title: Text(dayTitle.format(date))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                for (final weeks in const [1, 4]) ...[
                  OutlinedButton.icon(
                    icon: const Icon(Icons.history, size: 18),
                    label: Text(weeks == 1 ? '1 week ago' : '$weeks weeks ago'),
                    onPressed: () => context.push(
                      '/day/${dayKey(addDays(date, -7 * weeks))}',
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: switch (clips) {
              AsyncData(:final value) when value.isEmpty => const _EmptyDay(),
              AsyncData(:final value) => ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: value.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) => _ClipTile(
                  item: value[i],
                  onTrim: () => notYet('Trimming'),
                  onDelete: () => _confirmDelete(context, ref, value[i].clip),
                ),
              ),
              AsyncError(:final error) => Center(child: Text('$error')),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Import'),
                  onPressed: () => notYet('Import'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.videocam),
                  label: const Text('Record'),
                  onPressed: () => notYet('Recording'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    DiaryClip clip,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete clip?'),
        content: const Text('The video file is removed from the phone too.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    // TODO(storage step): delete the video and thumbnail files as well.
    if (ok == true) await ref.read(databaseProvider).deleteClip(clip.id);
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay();

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      'No clips this day',
      style: Theme.of(context).textTheme.bodyLarge,
    ),
  );
}

class _ClipTile extends StatelessWidget {
  const _ClipTile({
    required this.item,
    required this.onTrim,
    required this.onDelete,
  });

  final ClipWithSkill item;
  final VoidCallback onTrim;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final clip = item.clip;
    final color = Color(item.skill.color);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {}, // Player comes with the storage step.
        child: Row(
          children: [
            Container(
              width: 112,
              height: 72,
              color: color.withValues(alpha: 0.25),
              child: Icon(Icons.play_arrow, color: color, size: 32),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.skill.name} · ${timeOfDay.format(clip.recordedAt)}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(formatDuration(clip.playMs)),
                  if (clip.note case final note?)
                    Text(
                      note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            PopupMenuButton<VoidCallback>(
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                PopupMenuItem(value: onTrim, child: const Text('Trim')),
                PopupMenuItem(value: onDelete, child: const Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
