import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/logic/rules.dart';
import 'package:pocket_pantry/models/item.dart';

void main() {
  // A fixed "today" so the tests give the same result every day.
  final today = DateTime(2026, 12, 3);

  // Helper: an item that expires in [days] days from today.
  Item itemIn(String name, int days) => Item(
        id: name,
        name: name,
        expiry: today.add(Duration(days: days)),
        storage: 'Fridge',
      );

  group('Status rule (threshold = 2 days)', () {
    test('-1 day → Expired', () {
      expect(statusFor(-1), Status.expired);
    });

    test('0 days (today) → Soon', () {
      expect(statusFor(0), Status.soon);
    });

    test('2 days (my threshold) → Soon', () {
      expect(statusFor(soonThreshold), Status.soon);
      expect(soonThreshold, 2);
    });

    test('3 days (threshold + 1) → OK', () {
      expect(statusFor(3), Status.ok);
    });

    test('daysLeft ignores the time of day', () {
      final lateToday = DateTime(2026, 12, 3, 23, 59);
      final earlyTomorrow = DateTime(2026, 12, 4, 0, 1);
      expect(daysLeft(earlyTomorrow, lateToday), 1);
      expect(daysLeft(DateTime(2026, 12, 2), today), -1);
    });
  });

  group('Days text', () {
    test('today, in X days, X days ago', () {
      expect(daysText(0), 'today');
      expect(daysText(1), 'in 1 day');
      expect(daysText(3), 'in 3 days');
      expect(daysText(-1), '1 day ago');
      expect(daysText(-2), '2 days ago');
    });
  });

  group('Sort rule (by expiry date)', () {
    test('fewest days left comes first', () {
      final sorted = sortItems(
        [itemIn('Milk', 5), itemIn('Eggs', -1), itemIn('Bread', 1)],
        today,
      );
      expect(sorted.map((i) => i.name).toList(), ['Eggs', 'Bread', 'Milk']);
    });

    test('tie-break: same days left → A–Z by name', () {
      final sorted = sortItems(
        [itemIn('banana', 2), itemIn('Cheese', 2), itemIn('Apple', 2), itemIn('Yogurt', 0)],
        today,
      );
      expect(sorted.map((i) => i.name).toList(),
          ['Yogurt', 'Apple', 'banana', 'Cheese']);
    });
  });
}
