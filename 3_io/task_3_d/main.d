// Задача 3.3. Шифр Цезаря: файл в файл.
// Программа читает входной файл, шифрует все буквы со сдвигом по модулю 26
// и пишет результат в выходной файл. Расшифровка - тот же шифр с обратным
// знаком сдвига; в конце программа проверяет, что decrypt(encrypt(x)) == x.
// Язык: D 2.113.0. Запуск: dmd main.d && main.exe
module main;

import std.array : appender;
import std.conv : ConvException, to;
import std.file : exists, readText, write;
import std.stdio : readln, stdout, writef, writeln;
import std.string : chomp, splitLines;

// Образец входного файла, если файла ещё нет - программа создаст его сама.
string sampleText()
{
    return "Hello, Caesar cipher!\n"
        ~ "The quick brown fox jumps over the lazy dog.\n"
        ~ "ABC XYZ abc xyz 123\n"
        ~ "Defend the crown\n";
}

// Сдвиг буквы по модулю 26 (работает и для отрицательных сдвигов).
int normalizedShift(int shift)
{
    return ((shift % 26) + 26) % 26;
}

// Шифрует (или расшифровывает при отрицательном сдвиге) один символ.
dchar shiftChar(dchar c, int shift)
{
    if (c >= 'A' && c <= 'Z')
        return cast(dchar)('A' + (c - 'A' + shift) % 26);
    if (c >= 'a' && c <= 'z')
        return cast(dchar)('a' + (c - 'a' + shift) % 26);
    return c; // цифры, пробелы, знаки и не-ASCII остаются как есть
}

// Шифр Цезаря: возвращает новый текст, сдвиг берётся по модулю 26.
string caesarEncrypt(string text, int shift)
{
    int s = normalizedShift(shift);
    auto result = appender!string();
    foreach (dchar c; text)
        result.put(shiftChar(c, s));
    return result.data;
}

// Расшифровка - тот же шифр с обратным сдвигом.
string caesarDecrypt(string text, int shift)
{
    return caesarEncrypt(text, -normalizedShift(shift));
}

// Число строк в тексте; пустой текст - ноль строк.
size_t countLines(string text)
{
    if (text.length == 0)
        return 0;
    return splitLines(text).length;
}

// Читает файл целиком; при отсутствии создаёт его с образцом.
string readInput(string path, out bool created)
{
    if (!exists(path))
    {
        auto text = sampleText();
        write(path, text);
        created = true;
        return text;
    }
    created = false;
    return readText(path);
}

// Печатает приглашение и читает строку; пустой ввод подставляет умолчание.
string prompt(string label, string defaultValue)
{
    writef("%s [%s]: ", label, defaultValue);
    stdout.flush();
    auto line = readln();
    if (line is null)
        return defaultValue;
    line = chomp(line);
    if (line.length == 0)
        return defaultValue;
    return line;
}

// Первая строка текста - для наглядного примера в выводе.
string firstLine(string text)
{
    auto lines = splitLines(text);
    if (lines.length == 0)
        return "";
    return lines[0];
}

// При сборке тестов (-unittest) функция main исключается, чтобы тестовый
// драйвер (-main) мог подставить собственную точку входа.
version (unittest)
{
}
else
    void main(string[] args)
{
    writeln("=== Task 3.3: Caesar cipher file to file ===");

    string shiftText, inputPath, outputPath;
    if (args.length >= 2)
    {
        shiftText = args[1];
        inputPath = args.length >= 3 ? args[2] : "input.txt";
        outputPath = args.length >= 4 ? args[3] : "encrypted.txt";
    }
    else
    {
        shiftText = prompt("Shift", "3");
        inputPath = prompt("Input file", "input.txt");
        outputPath = prompt("Output file", "encrypted.txt");
    }

    int shift = 0;
    try
        shift = to!int(shiftText);
    catch (ConvException e)
        writeln("Invalid shift value: ", shiftText, " (using 0)");

    bool created;
    auto original = readInput(inputPath, created);
    if (created)
        writeln("Sample input file created: ", inputPath);

    auto encrypted = caesarEncrypt(original, shift);
    write(outputPath, encrypted);

    // Обратное преобразование: читаем выходной файл и расшифровываем его.
    auto checkText = readText(outputPath);
    auto decrypted = caesarDecrypt(checkText, shift);
    bool ok = decrypted == original;

    writeln("Shift: ", shift);
    writeln("Input file: ", inputPath);
    writeln("Lines read: ", countLines(original));
    writeln("Output file: ", outputPath);
    writeln("Original : ", firstLine(original));
    writeln("Encrypted: ", firstLine(encrypted));
    writeln("Decrypted: ", firstLine(decrypted));
    writeln("Check passed: ", ok ? "true" : "false");
}
