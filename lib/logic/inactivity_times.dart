/// The inactivity times the user can choose, shortest first: nothing under
/// 30 min (decision of 17-12-2026; the 30 s test lives only in settings).
const List<int> inactivityChoicesSeconds = [1800, 2700, 3600, 7200];

/// The next longer choice after [currentSeconds], for "Switch to…" after
/// "I'm OK"; null when there is none (2 h).
int? nextInactivityLimit(int currentSeconds) {
  for (final int s in inactivityChoicesSeconds) {
    if (s > currentSeconds) return s;
  }
  return null;
}
