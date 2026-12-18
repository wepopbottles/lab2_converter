import '../conversion_format.dart';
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
      '${formatAmount(result.amount)} ${from.code} → '
      '${formatAmount(result.convertedAmount)} ${to.code}';
}
