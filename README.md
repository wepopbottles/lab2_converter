# Конвертер валют

> **Лабораторная работа по дисциплине «Рефакторинг программного обеспечения»**

## Описание проекта

Flutter-приложение получает курсы валют по HTTP, пересчитывает введённую сумму и показывает курс, дату обновления и историю расчётов. Часто используемые валюты можно добавить в избранное.

**Цель работы** — восстановить исходную архитектуру, выявить запахи кода и подтвердить тестами сохранение поведения после рефакторинга.

## Диаграммы классов

### Было

Диаграмма охватывает все классы приложения в `lib/` на первом коммите `1686d0b`. Точка входа и базовые классы Flutter показаны для контекста.

```mermaid
classDiagram
    class EntryPoint {
        <<function>>
        main()
    }
    class StatelessWidget {
        <<Flutter>>
    }
    class StatefulWidget {
        <<Flutter>>
    }
    class State {
        <<Flutter>>
    }
    class ChangeNotifier {
        <<Flutter>>
    }
    class MyApp {
        +build(context)
    }
    class ConverterPage {
        +createState()
    }
    class ConverterPageState["_ConverterPageState"] {
        +TextEditingController amountController
        +ConverterState state
        +formatDate(date)
        +buildDropdown(value, onChanged)
        +buildResultCard()
        +buildFavorites()
        +build(context)
        +dispose()
    }
    class ConverterState {
        +CurrencyRepository repository
        +List~String~ currencies
        +Set~String~ favorites
        +String from
        +String to
        +bool isLoading
        +String? errorMessage
        +double? amount
        +double? result
        +double? rate
        +DateTime? updated
        +List~String~ history
        +toggleFavorite(currency)
        +isFavorite(currency)
        +setFrom(value)
        +setTo(value)
        +swap()
        +clearHistory()
        +convert(text)
    }
    class CurrencyRepository {
        +ApiClient apiClient
        +getRates(baseCurrency)
    }
    class ApiClient {
        +get(url)
    }
    class CurrencyRate {
        +rates
        +DateTime updated
        +fromJson(json)
    }
    EntryPoint ..> MyApp : запускает
    StatelessWidget <|-- MyApp
    StatefulWidget <|-- ConverterPage
    State <|-- ConverterPageState
    ChangeNotifier <|-- ConverterState
    MyApp ..> ConverterPage : открывает
    ConverterPage ..> ConverterPageState : создаёт
    ConverterPageState *-- ConverterState : хранит состояние экрана
    ConverterState *-- CurrencyRepository : запрашивает курсы
    CurrencyRepository *-- ApiClient : выполняет HTTP-запрос
    CurrencyRepository ..> CurrencyRate : создаёт из JSON
    ConverterState ..> CurrencyRate : читает курсы и дату
```

Экран передаёт сумму и выбранные валюты в `ConverterState`. Состояние запрашивает курс у `CurrencyRepository` и рассчитывает результат. Репозиторий использует `ApiClient` и преобразует ответ в `CurrencyRate`.

[Все исходники диаграммы](https://github.com/wepopbottles/lab2_converter/tree/1686d0b88ad3b7f990114b8611a13062f932fe36/lib)

### Стало

Диаграмма охватывает все классы, перечисление, расширение и функции верхнего уровня в `lib/` на коммите `b5e509c` ветки `final/refactored`. Связи между компонентами приложения показаны слева направо.

```mermaid
classDiagram
    direction LR
    class EntryPoint {
        <<function>>
        main()
    }
    class MyApp
    class ConverterPage
    class ConverterPageState["_ConverterPageState"]
    class ConverterState
    class Currency {
        <<enumeration>>
    }
    class CurrencyCode {
        <<extension>>
    }
    class ConversionResult
    class ConversionHistoryEntry
    class ConversionFormat["conversion_format.dart"] {
        <<module>>
        formatAmount()
    }
    class ConversionCalculation["conversion_calculation.dart"] {
        <<module>>
        calculateConversion()
    }
    class CurrencyRepository
    class ApiClient
    class CurrencyRate

    EntryPoint ..> MyApp
    MyApp ..> ConverterPage
    ConverterPage ..> ConverterPageState
    ConverterPageState *-- ConverterState
    ConverterPageState ..> ConversionFormat
    ConverterState --> Currency
    ConverterState --> ConversionHistoryEntry
    ConverterPageState ..> ConversionResult
    ConversionResult --> Currency : пара расчёта
    ConverterState --> ConversionResult
    CurrencyCode ..> Currency
    ConversionHistoryEntry --> Currency
    ConversionHistoryEntry --> ConversionResult
    ConversionHistoryEntry ..> ConversionFormat
    ConverterState *-- CurrencyRepository
    CurrencyRepository *-- ApiClient
    CurrencyRepository ..> CurrencyRate
    ConverterState ..> ConversionCalculation : делегирует расчёт
    ConversionCalculation ..> CurrencyRepository : запрашивает курс
    ConversionCalculation ..> ConversionResult : создаёт
```

Экран передаёт типизированные валюты и читает текущий результат и историю. `ConverterState` проверяет сумму и передаёт её вместе с зафиксированной валютной парой в `calculateConversion()` из `conversion_calculation.dart`. Функция запрашивает курс через `CurrencyRepository` и возвращает готовый `ConversionResult`. Состояние экрана публикует результат и добавляет запись в историю. Карточка и история используют одну функцию форматирования суммы.

[Исходники итоговой системы](https://github.com/wepopbottles/lab2_converter/tree/b5e509c7d4768c7d10c7c5ffb9146bba96f49d99/lib)

## Инструкция по запуску

### Требования

- Flutter SDK с Dart 3.13.7 или совместимой версией Dart 3
- Устройство, эмулятор или браузер из списка `flutter devices`

### Запуск

```bash
git clone https://github.com/wepopbottles/lab2_converter.git
cd lab2_converter
git switch final/refactored
flutter pub get
flutter run
```

### Проверка

```bash
flutter test
flutter analyze
```
