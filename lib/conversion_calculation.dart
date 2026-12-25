import 'models/conversion_result.dart';
import 'models/currency.dart';
import 'repository/currency_repository.dart';

Future<ConversionResult> calculateConversion(
  CurrencyRepository repository, {
  required double amount,
  required Currency from,
  required Currency to,
}) async {
  final data = await repository.getRates(from.code);
  final rate = data.rates[to.code];
  if (rate == null) {
    throw Exception('Нет курса для валюты ${to.code}');
  }

  return ConversionResult(
    from: from,
    to: to,
    amount: amount,
    rate: rate,
    convertedAmount: amount * rate,
    updated: data.updated,
  );
}
