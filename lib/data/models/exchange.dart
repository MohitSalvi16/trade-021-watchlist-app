enum Exchange {
  nse('NSE'),
  bse('BSE'),
  idx('IDX');

  const Exchange(this.label);

  final String label;
}
