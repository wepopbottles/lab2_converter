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
      '${result.amount.toStringAsFixed(2)} ${from.code} → '
      '${result.convertedAmount.toStringAsFixed(2)} ${to.code}';
}
