import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/conversion_history_entry.dart';
import '../models/conversion_result.dart';
import '../models/currency.dart';
import '../repository/currency_repository.dart';

// Хранит все данные экрана и логику конвертации.
// ChangeNotifier нужен, чтобы после notifyListeners() экран перерисовался.
class ConverterState extends ChangeNotifier {
  final repository = CurrencyRepository();

  final currencies = Currency.values;

  final Set<Currency> _favorites = {};

  Set<Currency> get favorites => UnmodifiableSetView(_favorites);

  void toggleFavorite(Currency currency) {
    if (_favorites.contains(currency)) {
      _favorites.remove(currency);
    } else {
      _favorites.add(currency);
    }

    notifyListeners();
  }

  bool isFavorite(Currency currency) {
    return _favorites.contains(currency);
  }

  Currency _from = Currency.eur;
  Currency _to = Currency.rub;

  Currency get from => _from;
  Currency get to => _to;

  bool isLoading = false;
  String? errorMessage; // null - ошибки нет

  ConversionResult? result;

  // дополнительное задание: история конвертаций
  final List<ConversionHistoryEntry> _history = [];

  List<ConversionHistoryEntry> get history => UnmodifiableListView(_history);

  void setFrom(Currency value) {
    _from = value;
    notifyListeners();
  }

  void setTo(Currency value) {
    _to = value;
    notifyListeners();
  }

  void swap() {
    final temp = _from;
    _from = _to;
    _to = temp;
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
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

    final pair = (from: from, to: to);

    // Показываем индикатор загрузки
    isLoading = true;
    notifyListeners();

    // Загружаем курс и считаем результат
    try {
      final data = await repository.getRates(pair.from.code);
      final currentRate = data.rates[pair.to.code];

      if (currentRate == null) {
        throw Exception('Нет курса для валюты ${pair.to.code}');
      }

      final conversion = ConversionResult(
        from: pair.from,
        to: pair.to,
        amount: value,
        rate: currentRate,
        convertedAmount: value * currentRate,
        updated: data.updated,
      );
      result = conversion;

      _history.insert(
        0,
        ConversionHistoryEntry(
          from: conversion.from,
          to: conversion.to,
          result: conversion,
        ),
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
