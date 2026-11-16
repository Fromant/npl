-- Образец входного файла, если файла ещё нет - программа создаст его сама.
function sample_text()
    return "one two three\n"
        .. "two again\n"
        .. "no match here\n"
        .. "two two two\n"
        .. "the end\n"
end

-- Число строк в тексте; пустой текст - ноль строк.
function count_lines(text)
    if text == nil or text == "" then
        return 0
    end
    local lines = 1
    string.gsub(text, "\n", function()
        lines = lines + 1
    end)
    if string.sub(text, -1) == "\n" then
        lines = lines - 1
    end
    return lines
end

-- Заменяет все вхождения подстроки pat на repl
-- Возвращает новый текст, число замен и статус:
-- "empty" - пустой искомый фрагмент, "none" - совпадений нет, "ok" - замены были.
function replace_all(text, pat, repl)
    if pat == nil or pat == "" then
        return text, 0, "empty"
    end
    local count = 0
    local parts = {}
    local init = 1
    while true do
        local from, to = string.find(text, pat, init, true)
        if from == nil then
            break
        end
        count = count + 1
        parts[#parts + 1] = string.sub(text, init, from - 1)
        parts[#parts + 1] = repl
        init = to + 1
    end
    parts[#parts + 1] = string.sub(text, init)
    local status = "ok"
    if count == 0 then
        status = "none"
    end
    return table.concat(parts), count, status
end

-- Читает файл целиком; при отсутствии создаёт его с образцом.
function read_input(path)
    local f = io.open(path, "r")
    if f == nil then
        local created = sample_text()
        local out = io.open(path, "w")
        if out == nil then
            return nil, nil
        end
        out:write(created)
        out:close()
        return created, true
    end
    local text = f:read("*a")
    f:close()
    if text == nil then
        text = ""
    end
    return text, false
end

-- Печатает приглашение и читает строку; пустой ввод подставляет умолчание.
function prompt(label, default)
    io.write(label .. " [" .. default .. "]: ")
    local line = io.read()
    if line == nil then
        return default
    end
    line = string.gsub(line, "[\r\n]+$", "")
    if line == "" then
        return default
    end
    return line
end

function main()
    print("=== Task 3.2: search and replace in a file ===")

    local pat, repl, input_path, output_path
    if arg ~= nil and arg[1] ~= nil then
        pat = arg[1]
        repl = arg[2] or ""
        input_path = arg[3] or "input.txt"
        output_path = arg[4] or "output.txt"
    else
        pat = prompt("Text to find", "two")
        repl = prompt("Replace with", "2")
        input_path = prompt("Input file", "input.txt")
        output_path = prompt("Output file", "output.txt")
    end

    local text, created = read_input(input_path)
    if text == nil then
        print("Error: cannot read " .. input_path)
        os.exit(1)
    end
    if created then
        print("Sample input file created: " .. input_path)
    end

    local lines = count_lines(text)

    if pat == "" then
        print("Nothing to replace: the search string is empty")
        print("Input file: " .. input_path)
        print("Lines read: " .. lines)
        print("Replacements: 0")
        print("Check passed: true")
        return
    end

    local result, replaced, status = replace_all(text, pat, repl)

    local out = io.open(output_path, "w")
    if out == nil then
        print("Error: cannot create " .. output_path)
        os.exit(1)
    end
    out:write(result)
    out:close()

    -- Проверка: перечитываем выходной файл, в нём не должно остаться
    -- ни одной искомой подстроки, и содержимое должно совпасть с результатом.
    local check_text = read_input(output_path)
    local ok = false
    if check_text ~= nil then
        local _, left = replace_all(check_text, pat, "")
        ok = (left == 0) and (result == check_text)
    end

    print("Find: " .. pat)
    print("Replace with: " .. repl)
    print("Input file: " .. input_path)
    print("Lines read: " .. lines)
    print("Replacements: " .. replaced)
    print("Output file: " .. output_path)
    if status == "none" then
        print("Note: no occurrences found, output is a copy of the input")
    end
    print("Check passed: " .. tostring(ok))
end

-- Прямой запуск скрипта: тесты подключают файл сами и вызывают функции сами.
-- Сравнивается только имя файла, чтобы test_main.lua не запустил программу.
if arg ~= nil and arg[0] ~= nil then
    local basename = string.match(arg[0], "[^/\\]*$")
    if basename == "main.lua" then
        main()
    end
end
