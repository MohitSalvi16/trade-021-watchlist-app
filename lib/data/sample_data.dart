import 'models/exchange.dart';
import 'models/instrument_type.dart';
import 'models/market_index.dart';
import 'models/stock.dart';
import 'models/watchlist.dart';

/// Static seed data — mirrors the instruments shown in the demo video.
class SampleData {
  static const List<MarketIndex> marketIndices = [
    MarketIndex(
      id: 'idx_sensex',
      name: 'SENSEX 18TH SEP 8...',
      exchange: Exchange.bse,
      value: 1225.55,
      change: 144.50,
      changePercent: 13.37,
    ),
    MarketIndex(
      id: 'idx_nifty_bank',
      name: 'NIFTY BANK',
      exchange: Exchange.nse,
      value: 54172.85,
      change: -14.05,
      changePercent: -0.03,
    ),
  ];

  static const Stock _reliance = Stock(
    id: 'nse_reliance_eq',
    symbol: 'RELIANCE',
    exchange: Exchange.nse,
    instrumentType: InstrumentType.equity,
    lastPrice: 1374.00,
    change: -4.50,
    changePercent: -0.33,
  );

  static const Stock _hdfcBank = Stock(
    id: 'nse_hdfcbank_eq',
    symbol: 'HDFCBANK',
    exchange: Exchange.nse,
    instrumentType: InstrumentType.equity,
    lastPrice: 966.85,
    change: 0.85,
    changePercent: 0.09,
  );

  static const Stock _asianPaint = Stock(
    id: 'nse_asianpaint_eq',
    symbol: 'ASIANPAINT',
    exchange: Exchange.nse,
    instrumentType: InstrumentType.equity,
    lastPrice: 2537.40,
    change: 6.60,
    changePercent: 0.26,
  );

  static const Stock _niftyIt = Stock(
    id: 'idx_nifty_it',
    symbol: 'NIFTY IT',
    exchange: Exchange.idx,
    instrumentType: InstrumentType.marketIndex,
    lastPrice: 35187.55,
    change: 877.11,
    changePercent: 2.56,
  );

  static const Stock _relianceCe = Stock(
    id: 'nse_reliance_sep_1880_ce',
    symbol: 'RELIANCE SEP 1880 CE',
    exchange: Exchange.nse,
    instrumentType: InstrumentType.monthly,
    lastPrice: 0.00,
    change: 0.00,
    changePercent: 0.00,
  );

  static const Stock _reliancePe = Stock(
    id: 'nse_reliance_sep_1370_pe',
    symbol: 'RELIANCE SEP 1370 PE',
    exchange: Exchange.nse,
    instrumentType: InstrumentType.monthly,
    lastPrice: 19.20,
    change: 1.00,
    changePercent: 5.49,
  );

  static const Stock _mrfNse = Stock(
    id: 'nse_mrf_eq',
    symbol: 'MRF',
    exchange: Exchange.nse,
    instrumentType: InstrumentType.equity,
    lastPrice: 147625.00,
    change: 550.00,
    changePercent: 0.37,
  );

  static const Stock _mrfBse = Stock(
    id: 'bse_mrf_eq',
    symbol: 'MRF',
    exchange: Exchange.bse,
    instrumentType: InstrumentType.equity,
    lastPrice: 147439.45,
    change: 463.80,
    changePercent: 0.32,
  );

  static const List<Stock> _watchlist1Stocks = [
    _reliance,
    _hdfcBank,
    _asianPaint,
    _niftyIt,
    _relianceCe,
    _reliancePe,
    _mrfNse,
    _mrfBse,
  ];

  static const List<Watchlist> watchlists = [
    Watchlist(id: 'wl_1', name: 'Watchlist 1', stocks: _watchlist1Stocks),
    Watchlist(id: 'wl_5', name: 'Watchlist 5', stocks: []),
    Watchlist(id: 'wl_6', name: 'Watchlist 6', stocks: []),
  ];
}
