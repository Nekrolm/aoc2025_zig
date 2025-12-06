const std = @import("std");

const input = @embedFile("input3.txt");

pub fn solve() void {
    try_solve() catch |e| {
        std.debug.print("{}", .{e});
    };
}

fn val_of(bat: []const u8, x: usize, y: usize) u64 {
    return @intCast((bat[x] - '0') * 10 + bat[y] - '0');
}

fn max_of(bat: []const u8, n: usize, acc: usize) u64 {
    if (n == 0) {
        return acc;
    }

    const keep = n - 1;

    const to_search = bat[0..(bat.len - keep)];

    const max_idx =  std.mem.findMax(u8, to_search);
    const max_val : u64 = @intCast(to_search[max_idx] - '0');

    return max_of(bat[max_idx + 1..], n - 1, acc * 10 + max_val);
}

fn try_solve() !void {
    var batteries = std.mem.splitScalar(u8, input, '\n');

    var answer: u64 = 0;

    while (batteries.next()) |bat| {
        if (bat.len == 0) {
            continue;
        }
        answer += max_of(bat, 12, 0);
    }

    std.debug.print("{}\n", .{answer});
}
