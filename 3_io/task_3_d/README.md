# Задача 3.3. Шифр Цезаря: файл в файл

## Назначение

Программа читает входной текстовый файл, сдвигает в нём каждую букву английского алфавита
на заданное число позиций и записывает результат в другой файл. Обратное преобразование
делается тем же шифром с противоположным знаком сдвига: из зашифрованного файла получается
исходный текст. В конце выводятся первые строки исходного, зашифрованного и обратно
расшифрованного текстов, а также результат проверки. Сдвиг берётся по модулю 26, поэтому
27 равносильно 1, а величины от 1 до 25 покрывают весь набор шифров. Если входного файла
нет, программа сама создаёт его с образцом текста.

## Язык и запуск

- Язык: D 2.113.0 (dmd)
- Файл: `main.d`
- Компиляция и запуск:

```
dmd main.d
.\main.exe
```

- Или одной командой, сразу с аргументами (сдвиг, входной файл, выходной файл):

```
dmd -run main.d 7
```

- Без аргументов программа спрашивает сдвиг и имена файлов, Enter принимает значения по
  умолчанию.

## Пример вывода

```
=== Task 3.3: Caesar cipher file to file ===
Shift [3]: Input file [input.txt]: Output file [encrypted.txt]: Sample input file created: input.txt
Shift: 3
Input file: input.txt
Lines read: 4
Output file: encrypted.txt
Original : Hello, Caesar cipher!
Encrypted: Khoor, Fdhvdu flskhu!
Decrypted: Hello, Caesar cipher!
Check passed: true
```

Строка `Encrypted:` — результат прямого преобразования, `Decrypted:` — обратного:
зашифрованный файл прочитан заново и расшифрован с тем же сдвигом. `Check passed: true`
подтверждает, что обратное преобразование вернуло исходный текст целиком. Цифры, пробелы,
знаки и не-ASCII символы шифр не меняет. Приглашения в примере видны в одну строку, потому
что ввод подан не построчно с клавиатуры; при ручном вводе после каждого приглашения
нажимается Enter.

## Тесты

Файл `test_main.d` подключает `main.d` (`import main`) и проверяет внутренние функции:
известные векторы шифрования, перенос через границу алфавита, нулевой и кратный 26 сдвиги,
отрицательные сдвиги, обратный проход по образцу, нормализацию сдвига, неизменность цифр и
не-ASCII символов, подсчёт строк и длину шифротекста.

```
dmd -unittest -main -i -run test_main.d
```

```
=== Tests for task 3.3 ===
OK   shift 1 abc: bcd
OK   shift 1 XYZ: YZA
OK   shift 1 xyz: yza
OK   shift 0: Hello!
OK   shift 26: Hello!
OK   shift 27 = 1: bcd
OK   shift -1: abc
OK   decrypt roundtrip: The quick brown fox
OK   decrypt roundtrip sample: true
OK   negative is decrypt: abc
OK   normalized 27: 1
OK   normalized -3: 23
OK   normalized -26: 0
OK   digits unchanged: efg 123!?
OK   non-latin unchanged: привет мир
OK   countLines empty: 0
OK   countLines two: 2
OK   countLines no final newline: 2
OK   countLines sample: 4
OK   encrypted length: 104
OK   encrypted differs: true
OK   first line changed: true
All tests passed
1 modules passed unittests
```

При сборке тестов функция `main` исключается (`version (unittest)`), а `-main` подставляет
точку входа тестового драйвера; строка `1 modules passed unittests` — его сообщение об
успехе. Тест возвращает код 0, если все проверки прошли, и 1, если есть провалы.
