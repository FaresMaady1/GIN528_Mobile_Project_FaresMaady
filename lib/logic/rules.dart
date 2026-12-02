import '../models/item.dart';

/// Rule A: my soon threshold (last digit of my ID is 0 → 2 days).
const int soonThreshold = 2;

enum Status { expired, soon, ok }

/// Number of calendar days from [today] to [expiry].
/// Hours and minutes are ignored, only the date counts.
/// UTC dates are used so daylight saving time cannot give 23 or 25 hour days.
int daysLeft(DateTime expiry, DateTime today) {
  final e = DateTime.utc(expiry.year, expiry.month, expiry.day);
  final t = DateTime.utc(today.year, today.month, today.day);
  return e.difference(t).inDays;
}

/// Status rule: < 0 → Expired, 0..threshold → Soon, above threshold → OK.
Status statusFor(int days) {
  if (days < 0) return Status.expired;
  if (days <= soonThreshold) return Status.soon;
  return Status.ok;
}

/// The word shown in the status label.
String statusLabel(Status status) {
  switch (status) {
    case Status.expired:
      return 'Expired';
    case Status.soon:
      return 'Soon';
    case Status.ok:
      return 'OK';
  }
}

/// The days text: "today", "in 3 days", "2 days ago"...
String daysText(int days) {
  if (days == 0) return 'today';
  if (days == 1) return 'in 1 day';
  if (days > 1) return 'in $days days';
  if (days == -1) return '1 day ago';
  return '${-days} days ago';
}

/// Shows a date as YYYY-MM-DD, e.g. 2026-12-03.
String formatDate(DateTime d) {
  final mm = d.month.toString().padLeft(2, '0');
  final dd = d.day.toString().padLeft(2, '0');
  return '${d.year}-$mm-$dd';
}

/// Rule B: sort by expiry date.
/// Fewest days left first; if two items have the same days left, A–Z by name.
/// Returns a new sorted list (the original list is not changed).
List<Item> sortItems(List<Item> items, DateTime today) {
  final sorted = List<Item>.from(items);
  sorted.sort((a, b) {
    final byDays = daysLeft(a.expiry, today).compareTo(daysLeft(b.expiry, today));
    if (byDays != 0) return byDays;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return sorted;
}
