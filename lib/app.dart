import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/watchlist_repository.dart';
import 'features/watchlist/bloc/watchlist_bloc.dart';
import 'features/watchlist/view/watchlist_page.dart';

class TradeApp extends StatelessWidget {
  const TradeApp({super.key, required this.repository});

  final WatchlistRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '021 Trade — Watchlist',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: BlocProvider<WatchlistBloc>(
        create: (_) =>
            WatchlistBloc(repository: repository)
              ..add(const WatchlistRequested()),
        child: const WatchlistPage(),
      ),
    );
  }
}
