enum InstrumentType {
  equity('EQ'),
  marketIndex('IDX'),
  monthly('Monthly'),
  weekly('Weekly');

  const InstrumentType(this.label);

  final String label;
}
