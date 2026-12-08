import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/day_key.dart';
import '../../data/demo_seed.dart';
import '../../data/providers.dart';
import '../common/format.dart';
import '../common/skill_dot.dart';
import 'month_grid.dart';

/// Page index of the current month; leaves ~100 years either way.
const _basePage = 1200;

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  final _baseMonth = monthOf(DateTime.now());
  final _pages = PageController(initialPage: _basePage);
  late DateTime _month = _baseMonth;

  DateTime _monthForPage(int page) => addMonths(_baseMonth, page - _basePage);

  void _goToPage(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  int get _page => _pages.hasClients ? _pages.page!.round() : _basePage;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCurrentMonth = _month == _baseMonth;
    return Scaffold(
      appBar: AppBar(
        title: Text(monthTitle.format(_month)),
        actions: [
          IconButton(
            tooltip: 'Previous month',
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _goToPage(_page - 1),
          ),
          IconButton(
            tooltip: 'Next month',
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _goToPage(_page + 1),
          ),
          if (!isCurrentMonth)
            IconButton(
              tooltip: 'Today',
              icon: const Icon(Icons.today),
              onPressed: () => _goToPage(_basePage),
            ),
          if (kDebugMode)
            PopupMenuButton<void>(
              itemBuilder: (_) => [
                PopupMenuItem(
                  child: const Text('Add demo data'),
                  onTap: () => seedDemoData(ref.read(databaseProvider)),
                ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pages,
              onPageChanged: (p) => setState(() => _month = _monthForPage(p)),
              itemBuilder: (context, page) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: MonthGrid(
                  month: _monthForPage(page),
                  onDayTap: (d) => context.push('/day/${dayKey(d)}'),
                ),
              ),
            ),
          ),
          const _SkillLegend(),
          const SizedBox(height: 88), // room for the FAB
        ],
      ),
      floatingActionButton: FloatingActionButton.large(
        tooltip: 'Record',
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Recorder is not built yet')),
        ),
        child: const Icon(Icons.videocam),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class _SkillLegend extends ConsumerWidget {
  const _SkillLegend();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skills = ref.watch(activeSkillsProvider).value ?? const [];
    return Wrap(
      spacing: 16,
      children: [
        for (final s in skills)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SkillDot(color: Color(s.color), size: 10),
              const SizedBox(width: 6),
              Text(s.name),
            ],
          ),
      ],
    );
  }
}
