import 'package:equatable/equatable.dart';

import 'exchange.dart';
import 'instrument_type.dart';

/// Immutable representation of a tradable instrument shown in a watchlist.
class Stock extends Equatable {
  const Stock({
    required this.id,
    required this.symbol,
    required this.exchange,
    required this.instrumentType,
    required this.lastPrice,
    required this.change,
    required this.changePercent,
  });

  final String id;
  final String symbol;
  final Exchange exchange;
  final InstrumentType instrumentType;
  final double lastPrice;
  final double change;
  final double changePercent;

  bool get isPositive => change >= 0;

  /// Subtitle shown under the symbol, e.g. "NSE | EQ" or "IDX".
  String get subtitle {
    if (instrumentType == InstrumentType.marketIndex) {
      return InstrumentType.marketIndex.label;
    }
    return '${exchange.label} | ${instrumentType.label}';
  }

  Stock copyWith({
    String? id,
    String? symbol,
    Exchange? exchange,
    InstrumentType? instrumentType,
    double? lastPrice,
    double? change,
    double? changePercent,
  }) {
    return Stock(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      exchange: exchange ?? this.exchange,
      instrumentType: instrumentType ?? this.instrumentType,
      lastPrice: lastPrice ?? this.lastPrice,
      change: change ?? this.change,
      changePercent: changePercent ?? this.changePercent,
    );
  }

  @override
  List<Object?> get props => [
    id,
    symbol,
    exchange,
    instrumentType,
    lastPrice,
    change,
    changePercent,
  ];
}
