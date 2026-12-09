import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

// Every time in the app is HOSPITAL time (UK), whatever the phone's own
// clock is set to. The database stores UTC and its rules use Europe/London,
// so the app must use the same zone or "today" and "4pm" would disagree.

late final tz.Location _london;

void initHospitalTime() {
  tzdata.initializeTimeZones();
  _london = tz.getLocation('Europe/London');
}

/// Now, in hospital time.
tz.TZDateTime hospitalNow() => tz.TZDateTime.now(_london);

/// Any moment (e.g. a UTC time from the database) shown in hospital time.
tz.TZDateTime toHospital(DateTime moment) =>
    tz.TZDateTime.from(moment, _london);

/// Midnight at the start of a hospital day.
tz.TZDateTime hospitalDay(int year, int month, int day) =>
    tz.TZDateTime(_london, year, month, day);

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "4:30 PM"
String time12(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'AM' : 'PM'}';
}

/// "4:30 PM" from a database time "16:30:00".
String time12FromSql(String hhmmss) {
  final parts = hhmmss.split(':');
  return time12(DateTime(2000, 1, 1, int.parse(parts[0]), int.parse(parts[1])));
}

/// "Mon 14 Dec"
String dayLabel(DateTime d) =>
    '${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';

/// "Mon" for ISO weekday 1 (Monday) ... 7 (Sunday).
String weekdayShort(int isoWeekday) => _weekdays[isoWeekday - 1];

/// "2026-12-14": the date format the database expects.
String sqlDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
