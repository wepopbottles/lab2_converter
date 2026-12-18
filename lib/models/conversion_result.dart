class ConversionResult {
  const ConversionResult({
    required this.amount,
    required this.rate,
    required this.convertedAmount,
    required this.updated,
  });

  final double amount;
  final double rate;
  final double convertedAmount;
  final DateTime updated;
}
