const std = @import("std");

const input = @embedFile("input5.txt");

pub fn solve() void {
    try_solve() catch |e| {
        std.debug.print("{}", .{e});
    };
}

fn try_solve() !void {

    var lines = std.mem.splitScalar(u8, input, '\n');

    const allocator = std.heap.page_allocator;
    var rows = try std.ArrayList([]const u8).initCapacity(allocator, 256);
    defer rows.deinit(allocator);

    while (lines.next()) |line| {
        // keep empty lines to detect separator
        try rows.append(allocator, line);
    }

    // find separator (first empty line)
    var sep_index: isize = -1;
    for (0..rows.items.len) |i| {
        if (rows.items[i].len == 0) {
            sep_index = @intCast(i);
            break;
        }
    }

    if (sep_index < 0) {
        return error.InvalidInput;
    }

    const Interval = struct { start: u64, end: u64 };

    const sep_usize: usize = @intCast(sep_index);
    var intervals = try std.ArrayList(Interval).initCapacity(allocator, sep_usize);
    defer intervals.deinit(allocator);

    // parse intervals
    for (0..sep_usize) |i| {
        const line = rows.items[i];
        if (line.len == 0) continue;
        var parts = std.mem.splitScalar(u8, line, '-');
        const left = parts.next() orelse return error.InvalidInput;
        const right = parts.next() orelse return error.InvalidInput;
        const s = try std.fmt.parseInt(u64, left, 10);
        const e = try std.fmt.parseInt(u64, right, 10);
        try intervals.append(allocator, Interval{ .start = s, .end = e });
    }

    // parse ids and count those that fall into any interval
    var count: usize = 0;
    const start_idx: usize = @intCast(sep_index + 1);
    for (start_idx .. rows.items.len) |idx| {
        const line = rows.items[idx];
        if (line.len == 0) continue;
        const id = try std.fmt.parseInt(u64, line, 10);
        var matched = false;
        for (intervals.items) |it| {
            if (id >= it.start and id <= it.end) {
                matched = true;
                break;
            }
        }
        if (matched) count += 1;
    }

    std.debug.print("{}\n", .{count});
}
