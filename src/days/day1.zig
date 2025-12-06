const std = @import("std");

const input = @embedFile("input1.txt");

pub fn solve() void {
    try_solve() catch |e| {
        std.debug.print("{}", .{e});
    };
}

fn count_zero_passes_right(cur: u32, step: u32, acc: *u32) u32 {
    const result = (cur + step) % 100;

    var raw_step = step;

    if (cur + raw_step >= 100) {
        raw_step -= (100 - cur);
        acc.* += 1;
    }

    acc.* += raw_step / 100;

    std.debug.print("R{} {}\n", .{ step, acc.* });

    return result;
}

fn count_zero_passes_left(cur: u32, step: u32, acc: *u32) u32 {
    const result = (cur + 100 - (step % 100)) % 100;

    var raw_step = step;

    if (cur > 0 and  raw_step >= cur) {
        acc.* += 1;
        raw_step -= cur;
    }

    acc.* += raw_step / 100;

    std.debug.print("L{} {}\n", .{ step, acc.* });

    return result;
}

fn try_solve() !void {
    var lines = std.mem.splitScalar(u8, input, '\n');

    var current: u32 = 50;
    var answer: u32 = 0;

    while (lines.next()) |line| {
        if (line.len == 0) {
            continue;
        }
        const direction = line[0];
        const step = try std.fmt.parseInt(u32, line[1..], 10);
        switch (direction) {
            'L' => {
                current = count_zero_passes_left(current, step, &answer);
            },
            'R' => {
                current = count_zero_passes_right(current, step, &answer);
            },
            else => {
                std.debug.print("something wrong with line: {s}\n", .{line});
            },
        }
        // if (current == 0) {
        //     answer += 1;
        // }
    }

    std.debug.print("{}\n", .{answer});
}
