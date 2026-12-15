import 'package:apply_track/features/proposals/domain/calendar_date.dart';
import 'package:apply_track/features/proposals/domain/proposal_validators.dart';
import 'package:apply_track/features/proposals/ui/proposal_formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatBudget', () {
    test('whole numbers have no decimals', () {
      expect(formatBudget(0), r'$0');
      expect(formatBudget(5), r'$5');
      expect(formatBudget(999), r'$999');
      expect(formatBudget(1200), r'$1,200');
    });

    test('other numbers have 2 decimals', () {
      expect(formatBudget(1234.5), r'$1,234.50');
      expect(formatBudget(0.99), r'$0.99');
      expect(formatBudget(12.05), r'$12.05');
    });

    test('groups of three digits', () {
      expect(formatBudget(1000), r'$1,000');
      expect(formatBudget(123456), r'$123,456');
      expect(formatBudget(1234567), r'$1,234,567');
      expect(formatBudget(9999999999.99), r'$9,999,999,999.99');
    });
  });

  group('formatCalendarDate', () {
    test('uses day, short month and year', () {
      expect(formatCalendarDate(CalendarDate(2026, 12, 31)), '31 Dec 2026');
      expect(formatCalendarDate(CalendarDate(2026, 1, 5)), '5 Jan 2026');
    });

    test('every month has its own name', () {
      final names = <String>[
        for (int m = 1; m <= 12; m++)
          formatCalendarDate(CalendarDate(2026, m, 1)).split(' ')[1],
      ];
      expect(names.toSet(), hasLength(12));
      expect(names.first, 'Jan');
      expect(names.last, 'Dec');
    });
  });

  group('formatBudgetInput', () {
    test('whole numbers have no decimals', () {
      expect(formatBudgetInput(0), '0');
      expect(formatBudgetInput(1500), '1500');
    });

    test('other numbers have 2 decimals and no commas', () {
      expect(formatBudgetInput(1234.5), '1234.50');
      expect(formatBudgetInput(99.99), '99.99');
    });

    test('the text passes the budget validator', () {
      for (final value in <double>[0, 1, 1500, 1234.5, 0.05]) {
        expect(ProposalValidators.budget(formatBudgetInput(value)), isNull);
      }
    });
  });

  group('formatWinRate', () {
    test('rounds to a whole percent', () {
      expect(formatWinRate(0), '0%');
      expect(formatWinRate(0.25), '25%');
      expect(formatWinRate(2 / 3), '67%');
      expect(formatWinRate(1), '100%');
    });

    test('null gives a dash', () {
      expect(formatWinRate(null), '\u2014');
    });

    test('never shows 0% or 100% while both won and lost exist', () {
      expect(formatWinRate(199 / 200), '99%');
      expect(formatWinRate(1 / 200), '1%');
    });
  });
}
