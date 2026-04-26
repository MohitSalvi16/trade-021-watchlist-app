import 'package:equatable/equatable.dart';

import 'exchange.dart';

/// Index card shown at the top of the watchlist screen
/// (e.g. SENSEX or NIFTY BANK).
class MarketIndex extends Equatable {
  const MarketIndex({
    required this.id,
    required this.name,
    required this.exchange,
    required this.value,
    required this.change,
    required this.changePercent,
  });

  final String id;
  final String name;
  final Exchange exchange;
  final double value;
  final double change;
  final double changePercent;

  bool get isPositive => change >= 0;

  @override
  List<Object?> get props => [id, name, exchange, value, change, changePercent];
}
