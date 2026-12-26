import 'package:flutter_test/flutter_test.dart';
import 'package:shiv_wallpaper/new/notification_schedule.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
  });

  test('schedules the next Monday 8:00 AM after a Saturday afternoon', () {
    final now = tz.TZDateTime.utc(2026, 12, 26, 15, 30);
    final scheduled = nextMondayMorning(now);

    expect(scheduled.weekday, DateTime.monday);
    expect(scheduled.hour, 8);
    expect(scheduled.minute, 0);
    expect(scheduled.isAfter(now), isTrue);
    expect(scheduled.day, 28);
  });

  test('rolls Monday 8:00 AM forward a week once that time has passed', () {
    final now = tz.TZDateTime.utc(2026, 12, 28, 8, 0);
    final scheduled = nextMondayMorning(now);

    expect(scheduled.weekday, DateTime.monday);
    expect(scheduled.hour, 8);
    expect(scheduled.day, 4);
    expect(scheduled.month, 1);
    expect(scheduled.year, 2027);
  });

  test('keeps Monday 8:00 AM when it is still later the same morning', () {
    final now = tz.TZDateTime.utc(2026, 12, 28, 7, 15);
    final scheduled = nextMondayMorning(now);

    expect(scheduled.day, 28);
    expect(scheduled.hour, 8);
  });

  test('places the inactivity nudge three days after the last app open', () {
    final now = tz.TZDateTime.utc(2026, 12, 26, 12);
    final scheduled = inactivityNudgeTime(now);

    expect(scheduled.difference(now), const Duration(days: 3));
  });

  test('places the post-engagement follow-up five days later', () {
    final now = tz.TZDateTime.utc(2026, 12, 26, 12);
    final scheduled = postEngagementFollowUpTime(now);

    expect(scheduled.difference(now), const Duration(days: 5));
  });
}
