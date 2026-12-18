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

Диаграмма охватывает все классы, перечисление, расширение и функции верхнего уровня в `lib/` на коммите `32aa761` ветки `final/refactored`. Общие элементы Flutter показаны в том же объёме, что и на исходной диаграмме.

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
        +buildDropdown(Currency value, onChanged)
        +buildResultCard(ConversionResult result)
        +buildFavorites()
        +build(context)
        +dispose()
    }
    class ConverterState {
        +CurrencyRepository repository
        +List~Currency~ currencies
        -Set~Currency~ _favorites
        -Currency _from
        -Currency _to
        -List~ConversionHistoryEntry~ _history
        +Set~Currency~ favorites
        +Currency from
        +Currency to
        +List~ConversionHistoryEntry~ history
        +bool isLoading
        +String? errorMessage
        +ConversionResult? result
        +toggleFavorite(Currency currency)
        +isFavorite(Currency currency)
        +setFrom(Currency value)
        +setTo(Currency value)
        +swap()
        +clearHistory()
        +convert(text)
        -_validateAmount(text)
    }
    class Currency {
        <<enumeration>>
        usd, eur, rub, gbp, cny, jpy, kzt, byn, tryCurrency
    }
    class CurrencyCode {
        <<extension>>
        +String code
    }
    class ConversionResult {
        +double amount
        +double rate
        +double convertedAmount
        +DateTime updated
    }
    class ConversionHistoryEntry {
        +Currency from
        +Currency to
        +ConversionResult result
        +format()
    }
    class ConversionFormat["conversion_format.dart"] {
        <<module>>
        -int _amountDecimalPlaces
        +int exchangeRateDecimalPlaces
        +formatAmount(double amount)
    }
    class CurrencyRepository {
        +ApiClient apiClient
        +getRates(String baseCurrency)
    }
    class ApiClient {
        -Duration _requestTimeout
        +get(String url)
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
    ConverterPageState ..> Currency : показывает и выбирает
    ConverterPageState ..> ConversionResult : отображает
    ConverterPageState ..> ConversionHistoryEntry : выводит историю
    ConverterPageState ..> ConversionFormat : форматирует сумму
    ConverterState --> Currency : хранит выбор и избранное
    ConverterState --> ConversionHistoryEntry : хранит историю
    ConverterState --> ConversionResult : хранит текущий результат
    CurrencyCode ..> Currency : предоставляет код
    ConversionHistoryEntry --> Currency : хранит валютную пару
    ConversionHistoryEntry --> ConversionResult : хранит данные расчёта
    ConversionHistoryEntry ..> ConversionFormat : форматирует суммы
    ConverterState *-- CurrencyRepository : запрашивает курсы
    CurrencyRepository *-- ApiClient : выполняет HTTP-запрос
    CurrencyRepository ..> CurrencyRate : создаёт из JSON
    ConverterState ..> CurrencyRate : читает курсы и дату
```

Экран передаёт типизированные валюты и читает текущий результат и историю. `ConverterState` проверяет сумму отдельным методом, обращается к репозиторию за курсом и публикует результат целиком. Карточка и история используют одну функцию форматирования суммы.

[Исходники итоговой системы](https://github.com/wepopbottles/lab2_converter/tree/32aa76117dfe3fd48018161034f3cc5020d8c8e6/lib)

## Запахи кода в исходной версии

Каждая строка — отдельный кандидат на Issue. Если запах проявляется в нескольких местах, их стоит показать в одном Issue отдельными блоками «До» и «После».

| № | Запах | Где проявляется и что можно изменить |
| --- | --- | --- |
| 1 | Группа данных | Сумма, курс, вычисленная сумма и дата обновления хранятся в отдельных nullable-полях `ConverterState`, хотя описывают один расчёт. Карточка читает их по отдельности. Объединить поля в `ConversionResult`, чтобы публиковать результат целиком. |
| 2 | Длинный метод | `ConverterState.convert()` нормализует и проверяет ввод, управляет загрузкой, получает курс, рассчитывает сумму, формирует историю и преобразует ошибку. Выделить проверку суммы и оставить в `convert()` последовательность действий. |
| 3 | Одержимость элементарными типами | Код валюты передаётся произвольной строкой, а запись истории сразу превращается в форматированный текст. Тип валюты может ограничить выбор поддерживаемым набором, а структурированная запись истории позволит менять представление без разбора текста. |
| 4 | Нарушение инкапсуляции | Экран может напрямую изменить `favorites`, `history`, `from` или `to`, обойдя методы с `notifyListeners()`. Закрыть запись и выдавать коллекции для чтения. |
| 5 | Магические константы | `10` задаёт тайм-аут HTTP-запроса, а `2` и `4` задают точность отображения суммы и курса. Именованные константы сделают их назначение явным. Множитель `1000` в разборе даты можно заменить использованием единиц времени Dart. |
| 6 | Повторяющийся код | Точность и формат денежных сумм задаются отдельно в истории и карточке результата через `toStringAsFixed(2)`. Если оба места должны следовать одному правилу отображения, вынести это правило в общий форматтер. Замену литерала `2` и объединение форматирования можно выполнить одной правкой. |

[Исходное состояние конвертера](https://github.com/wepopbottles/lab2_converter/blob/1686d0b88ad3b7f990114b8611a13062f932fe36/lib/state/converter_state.dart) · [Исходный экран](https://github.com/wepopbottles/lab2_converter/blob/1686d0b88ad3b7f990114b8611a13062f932fe36/lib/converter_page.dart) · [HTTP-клиент](https://github.com/wepopbottles/lab2_converter/blob/1686d0b88ad3b7f990114b8611a13062f932fe36/lib/api/api_client.dart)

При смене валют во время запроса исходная версия могла использовать курс для одной пары, а подписать результат другой. Это дефект поведения. Его исправление и выделение `ConversionResult` уже присутствуют в истории `main` от предыдущего цикла. Диаграмма «Было» показывает первый коммит, до этих изменений.

[Исправление валютной пары](https://github.com/wepopbottles/lab2_converter/commit/96ca31d) · [Выделение ConversionResult](https://github.com/wepopbottles/lab2_converter/commit/4fe5b2b)

## Запуск и проверка

Нужен Flutter SDK и настроенное устройство, эмулятор или браузер.

```bash
flutter pub get
flutter run
flutter test
flutter analyze
```
