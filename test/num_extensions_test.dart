import 'package:flutter_test/flutter_test.dart';
import 'package:trade_021_watchlist/core/extensions/num_extensions.dart';

void main() {
  group('toIndianFormatted', () {
    test('groups large numbers with the Indian (lakh) convention', () {
      expect((147625.00).toIndianFormatted(), '1,47,625.00');
      expect((10000000).toIndianFormatted(), '1,00,00,000.00');
    });

    test('returns small numbers unchanged (no grouping)', () {
      expect((0).toIndianFormatted(), '0.00');
      expect((9.5).toIndianFormatted(), '9.50');
      expect((123).toIndianFormatted(), '123.00');
    });

    test('keeps the leading sign on negatives', () {
      expect((-1374.50).toIndianFormatted(), '-1,374.50');
      expect((-147625).toIndianFormatted(), '-1,47,625.00');
    });

    test('respects custom decimal precision', () {
      expect((1234).toIndianFormatted(decimals: 0), '1,234');
      // Half-away-from-zero rounding inherited from `toStringAsFixed`.
      expect((1234.5).toIndianFormatted(decimals: 0), '1,235');
      expect((1234.5678).toIndianFormatted(decimals: 3), '1,234.568');
    });
  });

  group('toPercentString', () {
    test('appends a percent sign and preserves sign', () {
      expect((0.26).toPercentString(), '0.26%');
      expect((-0.33).toPercentString(), '-0.33%');
      expect((0).toPercentString(), '0.00%');
    });
  });
}
