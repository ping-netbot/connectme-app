import 'package:connectme_app/core/utils/date_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 17, 12);

  test('a moment ago reads as just now', () {
    expect(
      DateFormatter.relative(
        now.subtract(const Duration(seconds: 20)),
        now: now,
      ),
      'Just now',
    );
  });

  test('minutes and hours are counted', () {
    expect(
      DateFormatter.relative(
        now.subtract(const Duration(minutes: 1)),
        now: now,
      ),
      '1 minute ago',
    );
    expect(
      DateFormatter.relative(
        now.subtract(const Duration(minutes: 42)),
        now: now,
      ),
      '42 minutes ago',
    );
    expect(
      DateFormatter.relative(now.subtract(const Duration(hours: 5)), now: now),
      '5 hours ago',
    );
  });

  test('yesterday and older days are named', () {
    expect(
      DateFormatter.relative(now.subtract(const Duration(days: 1)), now: now),
      'Yesterday',
    );
    expect(
      DateFormatter.relative(now.subtract(const Duration(days: 4)), now: now),
      '4 days ago',
    );
  });

  test('anything older than a week shows the date', () {
    expect(
      DateFormatter.relative(DateTime(2026, 11, 2), now: now),
      '2 Nov 2026',
    );
  });
}
