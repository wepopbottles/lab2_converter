import '../conversion_precision.dart';
import 'conversion_result.dart';
import 'currency.dart';

class ConversionHistoryEntry {
  const ConversionHistoryEntry({
    required this.from,
    required this.to,
    required this.result,
  });

  final Currency from;
  final Currency to;
  final ConversionResult result;

  String format() =>
      '${result.amount.toStringAsFixed(amountDecimalPlaces)} ${from.code} → '
      '${result.convertedAmount.toStringAsFixed(amountDecimalPlaces)} ${to.code}';
}
