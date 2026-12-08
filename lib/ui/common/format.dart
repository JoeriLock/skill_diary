import 'package:intl/intl.dart';

String formatDuration(int ms) {
  final s = (ms / 1000).round();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

final monthTitle = DateFormat('MMMM yyyy');
final dayTitle = DateFormat('EEE d MMM yyyy');
final timeOfDay = DateFormat('HH:mm');
