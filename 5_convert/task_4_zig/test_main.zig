const std = @import("std");
const convert = @import("main.zig").convert;
const a = std.testing.allocator;

test "quoted fields, apostrophe, newline and empty value" {
    const sql = try convert(a, "name,note\r\n\"O'Brien, A\",\"a\"\"b\"\r\n\"c\nd\",", "people");
    defer a.free(sql);
    try std.testing.expectEqualStrings("INSERT INTO \"people\" (\"name\", \"note\") VALUES ('O''Brien, A', 'a\"b');\n" ++
        "INSERT INTO \"people\" (\"name\", \"note\") VALUES ('c\nd', '');\n", sql);
}

test "invalid CSV" {
    try std.testing.expectError(error.ColumnCount, convert(a, "a,b\n1", "t"));
    try std.testing.expectError(error.UnclosedQuote, convert(a, "a\n\"x", "t"));
}
