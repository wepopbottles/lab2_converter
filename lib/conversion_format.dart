const _amountDecimalPlaces = 2;
const exchangeRateDecimalPlaces = 4;

String formatAmount(double amount) =>
    amount.toStringAsFixed(_amountDecimalPlaces);
