# Задача 4.1. Файловый сервер

Клиент передаёт файл, а сервер сохраняет его под исходным именем и возвращает размер в байтах. Клиент также может запросить список файлов и скачать выбранный файл. Каждый запрос идёт по отдельному TCP-соединению, которое обслуживает отдельный процесс Erlang. Размер файла вместе с заголовком запроса ограничен 64 МиБ.

## Запуск

В первом терминале из папки задания запустите сервер.

```powershell
escript main.erl server 4101 uploads
```

Во втором терминале выполните команды клиента. Файл `example.txt` должен существовать перед загрузкой.

```powershell
escript main.erl client 127.0.0.1 4101 upload example.txt
escript main.erl client 127.0.0.1 4101 list
escript main.erl client 127.0.0.1 4101 download example.txt copy.txt
```

## Тесты

```powershell
erlc main.erl test_main.erl
erl -noshell -eval 'case eunit:test(test_main, [verbose]) of ok -> halt(0); _ -> halt(1) end.'
```
