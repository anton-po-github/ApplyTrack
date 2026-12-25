import 'package:apply_track/features/proposals/ui/status_bars.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('statusBarFractions', () {
    test('all zeros give zero widths and no division by 0', () {
      final result = statusBarFractions(const <int>[0, 0, 0, 0, 0, 0]);

      expect(result, orderedEquals(List<double>.filled(6, 0)));
      expect(result.every((value) => value.isFinite), isTrue);
    });

    test('the biggest count is full, the others follow it', () {
      final result = statusBarFractions(const <int>[1, 2, 4, 0, -3]);

      expect(result, orderedEquals(<double>[0.25, 0.5, 1, 0, 0]));
    });
  });
}
