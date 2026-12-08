import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'data/day_key.dart';
import 'ui/calendar/calendar_screen.dart';
import 'ui/day/day_screen.dart';

GoRouter buildRouter() => GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const CalendarScreen(),
      routes: [
        GoRoute(
          path: 'day/:day',
          redirect: (context, state) =>
              tryParseDayKey(state.pathParameters['day']!) == null ? '/' : null,
          builder: (context, state) =>
              DayScreen(day: state.pathParameters['day']!),
        ),
      ],
    ),
  ],
);

class PracticeDiaryApp extends StatefulWidget {
  const PracticeDiaryApp({super.key});

  @override
  State<PracticeDiaryApp> createState() => _PracticeDiaryAppState();
}

class _PracticeDiaryAppState extends State<PracticeDiaryApp> {
  final _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF1E88E5);
    return MaterialApp.router(
      title: 'Practice Diary',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed)),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      ),
      routerConfig: _router,
    );
  }
}
