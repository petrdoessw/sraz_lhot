/// Čas z bundlu (`2027-07-02T20:00:00+02:00`).
///
/// Appka zobrazuje čas akce tak, jak ho zadali organizátoři, bez ohledu na
/// časovou zónu telefonu – proto si vedle okamžiku (UTC, pro porovnání
/// s „teď“) drží i nástěnný čas (wall time) přesně z řetězce.
class EventTime implements Comparable<EventTime> {
  const EventTime({required this.utc, required this.wall});

  /// Skutečný okamžik – pro porovnání s [DateTime.now].
  final DateTime utc;

  /// Hodiny a minuty tak, jak je mají vidět návštěvníci (Kind = local, ale
  /// nikdy se nepřevádí – slouží jen k formátování).
  final DateTime wall;

  factory EventTime.parse(String iso) {
    final utc = DateTime.parse(iso).toUtc();
    // Prvních 19 znaků je „YYYY-MM-DDTHH:mm:ss“ bez offsetu → nástěnný čas.
    final wall = DateTime.parse(iso.length >= 19 ? iso.substring(0, 19) : iso);
    return EventTime(utc: utc, wall: wall);
  }

  /// Kalendářní den (pro seskupení programu).
  DateTime get day => DateTime(wall.year, wall.month, wall.day);

  bool isBefore(DateTime instant) => utc.isBefore(instant.toUtc());
  bool isAfter(DateTime instant) => utc.isAfter(instant.toUtc());

  @override
  int compareTo(EventTime other) => utc.compareTo(other.utc);

  @override
  bool operator ==(Object other) => other is EventTime && other.utc == utc;

  @override
  int get hashCode => utc.hashCode;
}
