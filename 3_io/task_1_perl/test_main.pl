#!/usr/bin/perl
use strict;
use warnings;
use utf8;
use open qw(:std :utf8);
use File::Temp qw(tempdir);

# Тесты к задаче 3.1: проверяем внутренние функции main.pl.
# Язык: Perl 5.42. Запуск: perl test_main.pl

require './main.pl';

my $failed = 0;
print "=== Tests for task 3.1 ===\n";

# Сравнивает полученное с ожидаемым: печатает OK или FAIL.
sub check {
    my ($name, $got, $want) = @_;
    my $got_str  = defined $got ? $got : '(undef)';
    my $want_str = defined $want ? $want : '(undef)';
    if (defined $got && defined $want && $got eq $want) {
        print "OK   $name: $got_str\n";
    } else {
        $failed++;
        print "FAIL $name: got $got_str, want $want_str\n";
    }
}

my ($matched, $matches, $lines);

# Обычный случай: слово есть в нескольких строках.
($matched, $matches, $lines) = grep_lines("alpha\nbeta\ngamma beta\n", 'beta');
check('beta matches lines', $matches, 2);
check('beta lines read',    $lines,    3);
check('beta first line',    $matched->[0], 'beta');

# Слово встречается дважды в одной строке - строка считается один раз.
($matched, $matches, $lines) = grep_lines("a world of words\n", 'world');
check('two hits in one line', $matches, 1);

# Совпадений нет - выходной список пустой.
($matched, $matches, $lines) = grep_lines("one\ntwo\n", 'zzz');
check('no match count',  $matches, 0);
check('no match lines',  scalar(@$matched), 0);
check('no match read',   $lines, 2);

# Пустой образец вообще не читает строк.
($matched, $matches, $lines) = grep_lines('', 'world');
check('empty text lines',  $lines, 0);
check('empty text match',  $matches, 0);

# Пустое слово не считается совпадением.
($matched, $matches, $lines) = grep_lines("one\ntwo\n", '');
check('empty pattern count', $matches, 0);

# Последняя строка без перевода строки тоже обрабатывается.
($matched, $matches, $lines) = grep_lines("hello", 'hello');
check('no trailing newline', $matches, 1);
check('no trailing newline lines', $lines, 1);

# Образец входного файла содержит ровно три строки со словом world.
($matched, $matches, $lines) = grep_lines(sample_text(), 'world');
check('sample matches', $matches, 3);
check('sample lines',   $lines,   7);

# Полный прогон через файлы: пишем вход, читаем через grep_lines, пишем выход.
my $dir = tempdir(CLEANUP => 1);
my $in_path  = "$dir/in.txt";
my $out_path = "$dir/out.txt";
open my $fh, '>', $in_path or die $!;
print {$fh} "keep me\nskip me\nkeep me too\n";
close $fh;

open my $in, '<', $in_path or die $!;
local $/;
my $text = <$in>;
close $in;
($matched, $matches, $lines) = grep_lines($text, 'keep');
open my $out, '>', $out_path or die $!;
print {$out} join('', map { "$_\n" } @$matched);
close $out;

open my $check, '<', $out_path or die $!;
my $check_text = <$check>;
close $check;
check('file round-trip lines', $lines, 3);
check('file round-trip match', $matches, 2);
check('file round-trip text',  $check_text, "keep me\nkeep me too\n");

if ($failed == 0) {
    print "All tests passed\n";
    exit 0;
}
print "$failed test(s) FAILED\n";
exit 1;
