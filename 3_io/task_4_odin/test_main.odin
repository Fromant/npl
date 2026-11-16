// Тесты к задаче 3.4: проверяем внутренние функции main.odin
// собственными средствами (без внешних библиотек): последовательные
// проверки OK/FAIL и ненулевой код выхода при провале.
// Запуск: odin run . -define:TEST_MODE=true [флаги сборки - см. README.md].
// Флаг TEST_MODE переключает main.odin из режима меню в режим тестов.
package main

import "core:fmt"
import "core:os"

// Число проваленных проверок; увеличивается функцией check.
failed: int

// Сравнивает строковое представление полученного и ожидаемого значения.
check :: proc(name: string, got, want: string) {
	if got == want {
		fmt.printfln("OK   %s: %s", name, got)
	} else {
		failed += 1
		fmt.printfln("FAIL %s: got %s, want %s", name, got, want)
	}
}

// Проверка логического значения.
check_bool :: proc(name: string, got, want: bool) {
	check(name, fmt.tprintf("%v", got), fmt.tprintf("%v", want))
}

// Проверка целого числа.
check_int :: proc(name: string, got, want: int) {
	check(name, fmt.tprintf("%d", got), fmt.tprintf("%d", want))
}

// Последовательно сверяет список с ожидаемым: длина и каждая позиция.
check_items :: proc(name: string, got, want: []string) {
	if len(got) != len(want) {
		failed += 1
		fmt.printfln("FAIL %s: got %d item(s), want %d", name, len(got), len(want))
		return
	}
	for item, i in got {
		if item != want[i] {
			failed += 1
			fmt.printfln("FAIL %s: item %d = %q, want %q", name, i + 1, item, want[i])
			return
		}
	}
	fmt.printfln("OK   %s: %d item(s)", name, len(got))
}

// Запускает все проверки; возвращает число проваленных.
run_tests :: proc() -> int {
	fmt.println("=== Tests for task 3.4 ===")

	// Разбор команд меню: распознаются только пункты "1".."4".
	check("command 1 is add", fmt.tprintf("%v", parse_command("1")), fmt.tprintf("%v", Command.add))
	check("command 2 is show", fmt.tprintf("%v", parse_command("2")), fmt.tprintf("%v", Command.show))
	check("command 3 is remove", fmt.tprintf("%v", parse_command("3")), fmt.tprintf("%v", Command.remove))
	check("command 4 is quit", fmt.tprintf("%v", parse_command("4")), fmt.tprintf("%v", Command.quit))
	check("empty command", fmt.tprintf("%v", parse_command("")), fmt.tprintf("%v", Command.invalid))
	check("unknown command", fmt.tprintf("%v", parse_command("x")), fmt.tprintf("%v", Command.invalid))
	check("out of range command", fmt.tprintf("%v", parse_command("5")), fmt.tprintf("%v", Command.invalid))
	check("command with space", fmt.tprintf("%v", parse_command(" 1")), fmt.tprintf("%v", Command.invalid))
	check("leading zero command", fmt.tprintf("%v", parse_command("01")), fmt.tprintf("%v", Command.invalid))

	// Разбор номера позиции: десятичные целые, включая отрицательные.
	index, ok := parse_index("3")
	check_int("parse 3", index, 3)
	check_bool("parse 3 ok", ok, true)

	index, ok = parse_index("12")
	check_int("parse 12", index, 12)
	check_bool("parse 12 ok", ok, true)

	index, ok = parse_index("-5")
	check_int("parse -5", index, -5)
	check_bool("parse -5 ok", ok, true)

	index, ok = parse_index(" 7 ")
	check_int("parse padded 7", index, 7)
	check_bool("parse padded 7 ok", ok, true)

	_, ok = parse_index("abc")
	check_bool("parse abc fails", ok, false)

	_, ok = parse_index("")
	check_bool("parse empty fails", ok, false)

	// Добавление позиций: обрезка пробелов, отказ от пустых имён.
	items: [dynamic]string
	defer delete(items)

	check_bool("add bread", add_item(&items, "bread"), true)
	check_bool("add milk with spaces", add_item(&items, "  milk  "), true)
	check_bool("add tea", add_item(&items, "tea"), true)
	check_bool("empty name rejected", add_item(&items, ""), false)
	check_bool("blank name rejected", add_item(&items, "   "), false)
	check_bool("whitespace name rejected", add_item(&items, "\t\r"), false)
	check_items("items after adds", items[:], {"bread", "milk", "tea"})

	// Удаление позиции по номеру (нумерация с 1), порядок сохраняется.
	name: string
	name, ok = remove_item(&items, 2)
	check_bool("remove 2 ok", ok, true)
	check("remove 2 name", name, "milk")
	check_items("items after remove", items[:], {"bread", "tea"})

	_, ok = remove_item(&items, 0)
	check_bool("remove 0 fails", ok, false)
	_, ok = remove_item(&items, -1)
	check_bool("remove -1 fails", ok, false)
	_, ok = remove_item(&items, 3)
	check_bool("remove 3 out of range fails", ok, false)

	name, ok = remove_item(&items, 2)
	check_bool("remove last ok", ok, true)
	check("remove last name", name, "tea")
	name, ok = remove_item(&items, 1)
	check_bool("remove final item ok", ok, true)
	check("remove final item name", name, "bread")
	check_int("list empty at the end", len(items), 0)

	_, ok = remove_item(&items, 1)
	check_bool("remove from empty fails", ok, false)

	// Сохранение и чтение списка: файл переживает перезапуск.
	path := "test_list.tmp"
	defer os.remove(path)

	stored: [dynamic]string
	defer delete(stored)
	append(&stored, "bread")
	append(&stored, "milk & honey")
	append(&stored, "green tea")

	check_bool("save list", save_items(path, stored[:]), true)
	loaded, load_ok := load_items(path)
	defer delete(loaded)
	check_bool("load saved list", load_ok, true)
	check_items("save/load roundtrip", loaded[:], stored[:])

	// Пустой список: файл создаётся, чтение возвращает ноль позиций.
	empty_path := "test_empty.tmp"
	defer os.remove(empty_path)
	no_items: []string
	check_bool("save empty list", save_items(empty_path, no_items), true)
	empty_loaded, empty_ok := load_items(empty_path)
	defer delete(empty_loaded)
	check_bool("load empty file", empty_ok, true)
	check_int("empty file items", len(empty_loaded), 0)

	// Отсутствующий файл - не ошибка, просто пустой список.
	missing, missing_ok := load_items("definitely_missing_list_12345.txt")
	defer delete(missing)
	check_bool("missing file not ok", missing_ok, false)
	check_int("missing file items", len(missing), 0)

	if failed == 0 {
		fmt.println("All tests passed")
	}
	return failed
}
