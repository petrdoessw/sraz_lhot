import 'package:intl/intl.dart';

import 'models/event_time.dart';

/// České formáty. Vyžaduje `initializeDateFormatting('cs')` v main().
abstract final class Fmt {
  static final _day = DateFormat('EEEE d. M.', 'cs');
  static final _dayShort = DateFormat('EEE d. M.', 'cs');
  static final _time = DateFormat('H:mm', 'cs');
  static final _dateTime = DateFormat('d. M. H:mm', 'cs');

  /// „čtvrtek 1. 7.“
  static String day(DateTime day) => _capitalize(_day.format(day));

  /// „ve čtvrtek 1. 7.“ – do věty, s předložkou.
  static String dayInSentence(DateTime day) {
    final s = _day.format(day);
    final preposition = s.startsWith('st') || s.startsWith('čt') ? 've' : 'v';
    return '$preposition $s';
  }

  /// „čt 1. 7.“
  static String dayShort(DateTime day) => _dayShort.format(day).replaceAll('.', '.').toLowerCase();

  /// „18:00“
  static String time(EventTime t) => _time.format(t.wall);

  /// „2. 7. 18:00“
  static String dateTime(EventTime t) => _dateTime.format(t.wall);

  static String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
