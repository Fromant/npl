const std = @import("std");
const Buffer = std.ArrayList(u8);
const Allocator = std.mem.Allocator;

fn quoted(a: Allocator, out: *Buffer, text: []const u8, q: u8) !void {
    try out.append(a, q);
    for (text) |c| {
        if (c == q) try out.append(a, q);
        try out.append(a, c);
    }
    try out.append(a, q);
}

pub fn convert(a: Allocator, csv: []const u8, table: []const u8) ![]u8 {
    var out: Buffer = .empty;
    errdefer out.deinit(a);
    var prefix: Buffer = .empty;
    defer prefix.deinit(a);
    var field: Buffer = .empty;
    defer field.deinit(a);
    try prefix.appendSlice(a, "INSERT INTO ");
    try quoted(a, &prefix, table, '"');
    try prefix.appendSlice(a, " (");

    var i: usize = if (std.mem.startsWith(u8, csv, "\xef\xbb\xbf")) 3 else 0;
    var columns: usize = 0;
    while (i < csv.len) {
        const header = columns == 0;
        if (!header) try out.appendSlice(a, prefix.items);
        var count: usize = 0;
        while (true) {
            field.clearRetainingCapacity();
            if (i < csv.len and csv[i] == '"') {
                i += 1;
                while (true) {
                    if (i == csv.len) return error.UnclosedQuote;
                    const c = csv[i];
                    i += 1;
                    if (c == '"') {
                        if (i == csv.len or csv[i] != '"') break;
                        i += 1;
                    }
                    try field.append(a, c);
                }
            } else {
                while (i < csv.len and std.mem.indexOfScalar(u8, ",\r\n", csv[i]) == null) : (i += 1) {
                    if (csv[i] == '"') return error.InvalidQuote;
                    try field.append(a, csv[i]);
                }
            }
            if (header and field.items.len == 0) return error.EmptyColumn;
            const dest = if (header) &prefix else &out;
            if (count > 0) try dest.appendSlice(a, ", ");
            try quoted(a, dest, field.items, if (header) '"' else '\'');
            count += 1;
            if (i == csv.len) break;
            const sep = csv[i];
            i += 1;
            if (sep == ',') continue;
            if (sep != '\r' and sep != '\n') return error.InvalidSeparator;
            if (sep == '\r' and i < csv.len and csv[i] == '\n') i += 1;
            break;
        }
        if (header) {
            columns = count;
            try prefix.appendSlice(a, ") VALUES (");
        } else {
            if (count != columns) return error.ColumnCount;
            try out.appendSlice(a, ");\n");
        }
    }
    if (columns == 0) return error.MissingHeader;
    return out.toOwnedSlice(a);
}

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const a = arena.allocator();
    const args = try std.process.argsAlloc(a);
    if (args.len != 3) return error.ExpectedCsvPathAndTable;
    const input = try std.fs.cwd().readFileAlloc(a, args[1], std.math.maxInt(usize));
    try std.fs.File.stdout().writeAll(try convert(a, input, args[2]));
}
