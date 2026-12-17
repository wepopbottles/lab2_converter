import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_converter/models/currency_rate.dart';
import 'package:lab2_converter/repository/currency_repository.dart';
import 'package:lab2_converter/state/converter_state.dart';

class PendingRatesRepository extends CurrencyRepository {
  final response = Completer<CurrencyRate>();
  final requestedCurrencies = <String>[];

  @override
  Future<CurrencyRate> getRates(String baseCurrency) {
    requestedCurrencies.add(baseCurrency);
    return response.future;
  }
}

class TestConverterState extends ConverterState {
  TestConverterState(this._repository);

  final PendingRatesRepository _repository;

  @override
  PendingRatesRepository get repository => _repository;
}

void main() {
  test(
    'conversion uses the original pair when selectors change in flight',
    () async {
      final repository = PendingRatesRepository();
      final state = TestConverterState(repository);
      addTearDown(state.dispose);

      final conversion = state.convert('2');
      expect(repository.requestedCurrencies, ['EUR']);
      expect(state.isLoading, isTrue);

      state.setFrom('USD');
      state.setTo('GBP');
      repository.response.complete(
        CurrencyRate(
          rates: {'RUB': 90, 'GBP': 0.8},
          updated: DateTime.utc(2026, 11, 1),
        ),
      );
      await conversion;

      expect(state.rate, 90);
      expect(state.result, 180);
      expect(state.history, ['2.00 EUR → 180.00 RUB']);
      expect(state.from, 'USD');
      expect(state.to, 'GBP');
      expect(state.isLoading, isFalse);
      expect(state.errorMessage, isNull);
    },
  );
}
