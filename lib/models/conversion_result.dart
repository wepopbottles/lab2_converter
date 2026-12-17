class ConversionResult {
  const ConversionResult({
    required this.amount,
    required this.rate,
    required this.convertedAmount,
    required this.updated,
    required this.from,
    required this.to,
  });

  final double amount;
  final double rate;
  final double convertedAmount;
  final DateTime updated;
  final String from;
  final String to;
}
