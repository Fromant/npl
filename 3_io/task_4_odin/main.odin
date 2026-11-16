// Задача 3.4. Меню со списком покупок в текстовом файле.
// Программа работает как консольное приложение: читает команды меню,
// добавляет позиции, показывает список, удаляет позиции и выходит.
// Список хранится в файле между запусками: при старте файл читается,
// после каждого изменения список сохраняется заново. Ошибочный ввод
// (не число, номер вне списка, пустая строка) не приводит к аварии.
// Язык: ODIN dev-2026-09-nightly. Запуск описан в README.md.
package main

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

// Имя файла, в котором хранится список между запусками.
SAVE_FILE :: "shopping_list.txt"

// Режим тестов включается флагом сборки -define:TEST_MODE=true;
// в этом случае main запускает проверки из test_main.odin, а не меню.
TEST_MODE :: #config(TEST_MODE, false)

// Команды меню: распознаются по номеру пункта, иначе ввод считается ошибкой.
Command :: enum u8 {
	invalid,
	add,
	show,
	remove,
	quit,
}

// Преобразует строку ввода в команду меню; всё, кроме "1".."4", неверно.
parse_command :: proc(line: string) -> Command {
	switch line {
	case "1":
		return .add
	case "2":
		return .show
	case "3":
		return .remove
	case "4":
		return .quit
	case:
		return .invalid
	}
}

// Разбирает строку как десятичное целое (для номера позиции в списке).
parse_index :: proc(text: string) -> (index: int, ok: bool) {
	return strconv.parse_int(strings.trim(text, " \t\r"), 10)
}

// Добавляет позицию в конец списка. Пустое имя (или имя из пробелов)
// отклоняется; в список кладётся копия строки, чтобы та не зависела
// от буфера ввода. Возвращает true, если позиция добавлена.
add_item :: proc(items: ^[dynamic]string, name: string) -> bool {
	trimmed := strings.trim(name, " \t\r")
	if trimmed == "" {
		return false
	}
	append(&items^, strings.clone(trimmed))
	return true
}

// Удаляет позицию по номеру, начиная с 1 (как показывает меню).
// Порядок остальных позиций сохраняется. Номер вне списка - ошибка.
remove_item :: proc(items: ^[dynamic]string, one_based: int) -> (name: string, ok: bool) {
	index := one_based - 1
	if index < 0 || index >= len(items^) {
		return "", false
	}
	name = items^[index]
	ordered_remove(items, index)
	return name, true
}

// Читает файл списка; если файла нет, возвращает пустой список и ok=false.
// Пустые строки файла в список не попадают.
load_items :: proc(path: string) -> (items: [dynamic]string, ok: bool) {
	data, err := os.read_entire_file(path, context.allocator)
	if err != os.ERROR_NONE {
		return nil, false
	}
	for line in strings.split_lines(string(data)) {
		trimmed := strings.trim(line, " \t\r")
		if trimmed != "" {
			append(&items, trimmed)
		}
	}
	return items, true
}

// Сохраняет список в файл: одна позиция на строку.
save_items :: proc(path: string, items: []string) -> bool {
	text := strings.join(items, "\n")
	err := os.write_entire_file(path, text)
	return err == os.ERROR_NONE
}

// Читает одну непустую строку из сканера; пустые строки пропускаются
// (нажатый Enter без текста). false - вход закрыт (конец ввода).
read_line :: proc(scanner: ^bufio.Scanner) -> (line: string, ok: bool) {
	for bufio.scan(scanner) {
		text := strings.trim_right(bufio.scanner_text(scanner), " \t\r")
		if text == "" {
			continue
		}
		return text, true
	}
	return "", false
}

// Печатает главное меню.
print_menu :: proc() {
	fmt.println("--- Shopping list menu ---")
	fmt.println("1) add item")
	fmt.println("2) show list")
	fmt.println("3) remove item")
	fmt.println("4) quit")
}

// Печатает список построчно с номерами, начиная с 1.
show_list :: proc(items: []string) {
	if len(items) == 0 {
		fmt.println("The list is empty")
		return
	}
	for item, i in items {
		fmt.printfln("  %d. %s", i + 1, item)
	}
}

main :: proc() {
	when TEST_MODE {
		// Режим тестов: см. test_main.odin; код выхода 1 при провале.
		if run_tests() > 0 {
			os.exit(1)
		}
		return
	}

	items, loaded := load_items(SAVE_FILE)
	if loaded {
		fmt.printfln("Loaded %d item(s) from %s", len(items), SAVE_FILE)
	} else {
		fmt.println("No list file yet, starting with an empty list")
	}

	in_scanner: bufio.Scanner
	bufio.scanner_init(&in_scanner, os.to_stream(os.stdin))

	for {
		print_menu()
		command_text, ok := read_line(&in_scanner)
		if !ok {
			fmt.println("End of input, exiting")
			return
		}

		switch parse_command(command_text) {
		case .add:
			fmt.print("Item name: ")
			name, name_ok := read_line(&in_scanner)
			if !name_ok {
				fmt.println("End of input, exiting")
				return
			}
			if add_item(&items, name) {
				save_items(SAVE_FILE, items[:])
				fmt.printfln("Added: %s", items[len(items) - 1])
			} else {
				fmt.println("Error: empty item name")
			}

		case .show:
			show_list(items[:])

		case .remove:
			fmt.print("Item number: ")
			number_text, number_ok := read_line(&in_scanner)
			if !number_ok {
				fmt.println("End of input, exiting")
				return
			}
			if number, valid := parse_index(number_text); valid {
				if removed, removed_ok := remove_item(&items, number); removed_ok {
					save_items(SAVE_FILE, items[:])
					fmt.printfln("Removed: %s", removed)
				} else {
					fmt.println("Error: no such item")
				}
			} else {
				fmt.println("Error: invalid item number")
			}

		case .quit:
			fmt.println("Goodbye")
			return

		case .invalid:
			fmt.println("Error: invalid input, type 1..4")
		}
	}
}
