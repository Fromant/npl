# Задача 5.2. Markdown в простой текст

Программа построчно читает файл UTF-8 или стандартный ввод и печатает текст. Убирает решётки заголовков, маркеры списков, выделение и обратные кавычки вокруг кода. От ссылок остаётся подпись. Сложная вложенная и многострочная разметка не поддерживается.

## Запуск

Выполните команду из папки задания в PowerShell.

```powershell
~/langs/scala/scala-cli.exe run main.scala --server=false -- input.md
```

## Тесты

```powershell
~/langs/scala/scala-cli.exe run main.scala test_main.scala --server=false -M Tests
```
