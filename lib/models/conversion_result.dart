import 'currency.dart';

class ConversionResult {
  const ConversionResult({
    required this.from,
    required this.to,
    required this.amount,
    required this.rate,
    required this.convertedAmount,
    required this.updated,
  });

  final Currency from;
  final Currency to;
  final double amount;
  final double rate;
  final double convertedAmount;
  final DateTime updated;
}
