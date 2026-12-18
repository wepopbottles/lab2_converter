import 'package:flutter/foundation.dart';

import '../models/conversion_result.dart';
import '../repository/currency_repository.dart';

// Хранит все данные экрана и логику конвертации.
// ChangeNotifier нужен, чтобы после notifyListeners() экран перерисовался.
class ConverterState extends ChangeNotifier {
  final repository = CurrencyRepository();

  final currencies = [
    'USD',
    'EUR',
    'RUB',
    'GBP',
    'CNY',
    'JPY',
    'KZT',
    'BYN',
    'TRY',
  ];

  Set<String> favorites = {};

  void toggleFavorite(String currency) {
    if (favorites.contains(currency)) {
      favorites.remove(currency);
    } else {
      favorites.add(currency);
    }

    notifyListeners();
  }

  bool isFavorite(String currency) {
    return favorites.contains(currency);
  }

  String from = 'EUR';
  String to = 'RUB';

  bool isLoading = false;
  String? errorMessage; // null - ошибки нет

  ConversionResult? result;

  // дополнительное задание: история конвертаций
  List<String> history = [];

  void setFrom(String value) {
    from = value;
    notifyListeners();
  }

  void setTo(String value) {
    to = value;
    notifyListeners();
  }

  void swap() {
    final temp = from;
    from = to;
    to = temp;
    notifyListeners();
  }

  void clearHistory() {
    history = [];
    notifyListeners();
  }

  Future<void> convert(String text) async {
    errorMessage = null;
    result = null;

    final (value, validationError) = _validateAmount(text);
    if (value == null) {
      errorMessage = validationError;
      notifyListeners();
      return;
    }

    // Показываем индикатор загрузки
    isLoading = true;
    notifyListeners();

    // Загружаем курс и считаем результат
    try {
      final data = await repository.getRates(from);
      final currentRate = data.rates[to];

      if (currentRate == null) {
        throw Exception('Нет курса для валюты $to');
      }

      final conversion = ConversionResult(
        amount: value,
        rate: currentRate,
        convertedAmount: value * currentRate,
        updated: data.updated,
      );
      result = conversion;

      history.insert(
        0,
        '${conversion.amount.toStringAsFixed(2)} $from → '
        '${conversion.convertedAmount.toStringAsFixed(2)} $to',
      );
    } catch (e) {
      // у Exception в тексте есть приставка "Exception: ", убираем её
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    }

    // Прячем индикатор и обновляем экран
    isLoading = false;
    notifyListeners();
  }

  (double?, String?) _validateAmount(String text) {
    final normalized = text.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return (null, 'Введите сумму');

    final value = double.tryParse(normalized);
    if (value == null) return (null, 'Сумма должна быть числом');
    if (value < 0) return (null, 'Сумма не может быть отрицательной');

    return (value, null);
  }
}
