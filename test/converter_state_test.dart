import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_converter/models/currency_rate.dart';
import 'package:lab2_converter/repository/currency_repository.dart';
import 'package:lab2_converter/state/converter_state.dart';

class PendingRatesRepository extends CurrencyRepository {
  Completer<CurrencyRate> response = Completer<CurrencyRate>();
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

      expect(state.result?.amount, 2);
      expect(state.result?.rate, 90);
      expect(state.result?.convertedAmount, 180);
      expect(state.result?.updated, DateTime.utc(2026, 11, 1));
      expect(
        (from: state.result?.from, to: state.result?.to),
        (from: 'EUR', to: 'RUB'),
      );
      expect(state.history, ['2.00 EUR → 180.00 RUB']);
      expect(state.from, 'USD');
      expect(state.to, 'GBP');
      expect(state.isLoading, isFalse);
      expect(state.errorMessage, isNull);
    },
  );

  test('a new conversion clears the visible result while loading', () async {
    final repository = PendingRatesRepository();
    final state = TestConverterState(repository);
    addTearDown(state.dispose);

    final first = state.convert(' 2,5 ');
    final firstUpdate = DateTime.utc(2026, 11, 1);
    repository.response.complete(
      CurrencyRate(rates: {'RUB': 90}, updated: firstUpdate),
    );
    await first;
    expect(state.result?.amount, 2.5);
    expect(state.result?.rate, 90);
    expect(state.result?.convertedAmount, 225);
    expect(state.result?.updated, firstUpdate);

    state.setFrom('USD');
    state.setTo('GBP');
    repository.response = Completer<CurrencyRate>();
    final second = state.convert('4');
    expect(state.result, isNull);
    expect(state.isLoading, isTrue);
    expect(state.history, ['2.50 EUR → 225.00 RUB']);

    final secondUpdate = DateTime.utc(2026, 11, 2);
    repository.response.complete(
      CurrencyRate(rates: {'GBP': 0.75}, updated: secondUpdate),
    );
    await second;

    expect(state.result?.amount, 4);
    expect(state.result?.rate, 0.75);
    expect(state.result?.convertedAmount, 3);
    expect(state.result?.updated, secondUpdate);
    expect(
      (from: state.result?.from, to: state.result?.to),
      (from: 'USD', to: 'GBP'),
    );
    expect(state.history, ['4.00 USD → 3.00 GBP', '2.50 EUR → 225.00 RUB']);
  });

  for (final (input, message) in [
    (' ', 'Введите сумму'),
    ('abc', 'Сумма должна быть числом'),
    ('-1', 'Сумма не может быть отрицательной'),
  ]) {
    test(
      'invalid amount "$input" clears the visible result without a request',
      () async {
        final repository = PendingRatesRepository();
        final state = TestConverterState(repository);
        addTearDown(state.dispose);

        final first = state.convert('1');
        repository.response.complete(
          CurrencyRate(rates: {'RUB': 90}, updated: DateTime.utc(2026, 11, 1)),
        );
        await first;

        await state.convert(input);

        expect(state.result, isNull);
        expect(state.errorMessage, message);
        expect(state.isLoading, isFalse);
        expect(repository.requestedCurrencies, ['EUR']);
        expect(state.history, ['1.00 EUR → 90.00 RUB']);
      },
    );
  }

  test(
    'missing target rate reports the error without a result or history',
    () async {
      final repository = PendingRatesRepository();
      final state = TestConverterState(repository);
      addTearDown(state.dispose);

      final pending = state.convert('2');
      repository.response.complete(
        CurrencyRate(rates: {'GBP': 0.8}, updated: DateTime.utc(2026, 11, 1)),
      );
      await pending;

      expect(state.errorMessage, 'Нет курса для валюты RUB');
      expect(state.result, isNull);
      expect(state.isLoading, isFalse);
      expect(state.history, isEmpty);
    },
  );

  test(
    'repository failure reports the error without a result or history',
    () async {
      final repository = PendingRatesRepository();
      final state = TestConverterState(repository);
      addTearDown(state.dispose);

      final pending = state.convert('2');
      repository.response.completeError(Exception('Сервис недоступен'));
      await pending;

      expect(state.errorMessage, 'Сервис недоступен');
      expect(state.result, isNull);
      expect(state.isLoading, isFalse);
      expect(state.history, isEmpty);
    },
  );
}
