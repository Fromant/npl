# Задача 5.1. JSON Lines в CSV

Программа разбирает JSON самостоятельно. Столбцы идут в порядке первого появления ключей. Пропущенные поля остаются пустыми, вложенные объекты и массивы сохраняются как JSON. Оба файла используют UTF-8.

## Запуск

Выполните команду из папки задания в PowerShell.

```powershell
java -cp "$HOME/langs/ClojureTools/*" clojure.main main.clj input.jsonl output.csv
```

## Тесты

```powershell
java -cp "$HOME/langs/ClojureTools/*" clojure.main test_main.clj
```
