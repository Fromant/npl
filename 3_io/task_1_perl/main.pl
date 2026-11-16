#!/usr/bin/perl
use strict;
use warnings;
use utf8;
use open qw(:std :utf8);

# Задача 3.1. Поиск подстроки в файле (grep).
# Читаем входной файл построчно и записываем в выходной только те строки,
# где встретилось искомое слово. В конце считаем совпадения и прочитанные строки.
# Язык: Perl 5.42. Запуск: perl main.pl [слово] [входной_файл] [выходной_файл]

# Образец входного файла, если файла ещё нет - программа создаст его сама.
sub sample_text {
    return "the quick brown fox\n"
         . "hello world\n"
         . "foo bar baz\n"
         . "world peace\n"
         . "a world of words\n"
         . "nothing here\n"
         . "the end\n";
}

# Возвращает (ссылка на список совпавших строк, число совпадений, число прочитанных строк).
# Пустое слово не считается совпадением - так же, как и в настоящем grep без шаблонов.
sub grep_lines {
    my ($text, $pattern) = @_;
    my @matched;
    my $matches = 0;
    my $lines   = 0;

    for my $line (split /\n/, $text) {
        $lines++;
        if (defined $pattern && $pattern ne '' && index($line, $pattern) >= 0) {
            push @matched, $line;
            $matches++;
        }
    }
    return (\@matched, $matches, $lines);
}

# Читает файл целиком; при отсутствии файла создаёт его с образцом.
sub read_input {
    my ($path) = @_;
    if (!-e $path) {
        open my $out, '>', $path or die "Cannot create $path: $!";
        print {$out} sample_text();
        close $out;
        return (sample_text(), 1);
    }
    open my $in, '<', $path or die "Cannot open $path: $!";
    local $/;
    my $text = <$in>;
    close $in;
    return (defined $text ? $text : '', 0);
}

# Печатает приглашение и читает строку; пустой ввод подставляет значение по умолчанию.
sub prompt {
    my ($label, $default) = @_;
    print "$label [$default]: ";
    my $line = <STDIN>;
    if (!defined $line || $line =~ /^\s*$/) {
        return $default;
    }
    chomp $line;
    $line =~ s/\r$//;
    return $line;
}

sub main {
    print "=== Task 3.1: grep-like line search ===\n";

    my ($pattern, $input_path, $output_path);
    if (@ARGV >= 1) {
        ($pattern, $input_path, $output_path) = (@ARGV, 'input.txt', 'output.txt');
    } else {
        $pattern     = prompt('Pattern to search', 'world');
        $input_path  = prompt('Input file',        'input.txt');
        $output_path = prompt('Output file',       'output.txt');
    }

    my ($text, $created) = read_input($input_path);
    if ($created) {
        print "Sample input file created: $input_path\n";
    }

    my ($matched, $matches, $lines) = grep_lines($text, $pattern);

    open my $out, '>', $output_path or die "Cannot create $output_path: $!";
    print {$out} join('', map { "$_\n" } @$matched);
    close $out;

    # Проверяем, что выходной файл действительно содержит ровно найденные строки.
    my ($check_text) = read_input($output_path);
    my ($check_matched) = grep_lines($check_text, $pattern);
    my $ok = (@$check_matched == @$matched && @$check_matched == $matches);

    print "Pattern: $pattern\n";
    print "Input file: $input_path\n";
    print "Lines read: $lines\n";
    print "Matching lines: $matches\n";
    print "Output file: $output_path\n";
    print "Check passed: " . ($ok ? 'true' : 'false') . "\n";
}

# При подключении из тестов (require) программа не запускается,
# тесты обращаются только к внутренним функциям.
main() unless caller;
