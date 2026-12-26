import 'package:timezone/timezone.dart' as tz;

const int mondayReminderHour = 8;
const Duration inactivityNudgeDelay = Duration(days: 3);
const Duration postEngagementFollowUpDelay = Duration(days: 5);

tz.TZDateTime nextMondayMorning(tz.TZDateTime now) {
  var scheduled = tz.TZDateTime(
    now.location,
    now.year,
    now.month,
    now.day,
    mondayReminderHour,
  );
  while (scheduled.weekday != DateTime.monday || !scheduled.isAfter(now)) {
    scheduled = scheduled.add(const Duration(days: 1));
    scheduled = tz.TZDateTime(
      scheduled.location,
      scheduled.year,
      scheduled.month,
      scheduled.day,
      mondayReminderHour,
    );
  }
  return scheduled;
}

tz.TZDateTime inactivityNudgeTime(tz.TZDateTime now) {
  return now.add(inactivityNudgeDelay);
}

tz.TZDateTime postEngagementFollowUpTime(tz.TZDateTime now) {
  return now.add(postEngagementFollowUpDelay);
}
