/// The exit plan (step 7 of the work order; Enrique, 29-11-2026): before
/// heading out, the person leaves a plan with their contacts by SMS: "I'm
/// heading out at 14:40 and will be back by 18:00; if you haven't heard from
/// me by 18:30, call 112". The plan is then in the contacts' hands, so it
/// also covers a phone with no battery or no signal.
///
/// While the phone is alive it also keeps the plan: at the return time it
/// asks "Are you back?"; at the deadline it raises the alarm, with its 30 s,
/// and then the SOS. "I'm back" tells the contacts and ends the plan; "I'll
/// be late" moves both times and tells them the new ones.
library;

/// Margins between the return time and the deadline offered when making the
/// plan, in minutes; [defaultPlanMarginMin] is preselected.
const List<int> planMarginsMin = [15, 30, 60, 120];
const int defaultPlanMarginMin = 30;

/// "I'll be late" moves the plan by one of these, in minutes.
const List<int> planLateStepsMin = [30, 60, 120];

/// After an overdue alarm cancelled with "I'm OK", the contacts still expect
/// news: the plan stays, and the alarm comes back this much later unless the
/// person says "I'm back" or "I'll be late" first.
const Duration planSnooze = Duration(minutes: 15);

/// The longest note that goes in the SMS ("Teide by Montaña Blanca").
const int planNoteMaxChars = 60;

/// The return time offered by default: three hours from now, rounded up to
/// the next quarter of an hour.
DateTime defaultPlanReturn(DateTime now) {
  final DateTime t = now.add(const Duration(hours: 3));
  final int over = t.minute % 15;
  final DateTime floor = DateTime(t.year, t.month, t.day, t.hour, t.minute - over);
  return over == 0 && t.second == 0 && t.millisecond == 0
      ? floor
      : floor.add(const Duration(minutes: 15));
}

/// What the plan asks for at [now].
enum PlanStep {
  /// Nothing yet: before the return time, or already reminded and before the
  /// deadline.
  wait,

  /// The return time has come: "Are you back?", once.
  remind,

  /// The deadline has come: the alarm.
  alarm,
}

PlanStep planStepAt({
  required DateTime now,
  required DateTime back,
  required DateTime deadline,
  required bool reminded,
}) {
  if (!now.isBefore(deadline)) return PlanStep.alarm;
  if (!now.isBefore(back) && !reminded) return PlanStep.remind;
  return PlanStep.wait;
}

/// The times after "I'll be late" by [minutes]: from the planned return
/// time, or from now (to the next 5 min) once it is more than 5 min gone, so
/// the new time is never well in the past. Within those 5 min, still from
/// the planned time: "+30 min" tapped on the reminder that came at 16:00
/// means 16:30, not 16:35 (Pixel, 29-11). The margin stays what it was
/// (DESIGN.md §4).
(DateTime, DateTime) planLateTimes({
  required DateTime back,
  required DateTime now,
  required int minutes,
  required int marginMin,
}) {
  DateTime base = back;
  if (now.difference(back) > const Duration(minutes: 5)) {
    final int over = now.minute % 5;
    base = DateTime(now.year, now.month, now.day, now.hour, now.minute - over)
        .add(Duration(minutes: over == 0 && now.second == 0 ? 0 : 5));
  }
  final DateTime newBack = base.add(Duration(minutes: minutes));
  return (newBack, newBack.add(Duration(minutes: marginMin)));
}
