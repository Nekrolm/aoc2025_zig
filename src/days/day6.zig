const std = @import("std");

const input = @embedFile("input6.txt");

pub fn solve() void {
    try_solve() catch |e| {
        std.debug.print("{}", .{e});
    };
}

fn count_lines(in: []const u8) usize {
    var lines = std.mem.splitScalar(u8, in, '\n');

    var count: usize = 0;

    while (lines.next()) |line| {
        if (line.len == 0) continue;
        count += 1;
    }

    return count;
}

fn apply_op_for_col(m: []const u64, rows: usize, col: usize, op: *const fn (u64, u64) u64, init: u64) u64 {
    const cols_no = m.len / rows;
    var result = init;
    for (0..rows) |r| {
        result = op(result, m[r * cols_no + col]);
    }
    return result;
}

fn add(a: u64, b: u64) u64 {
    return a + b;
}

fn mul(a: u64, b: u64) u64 {
    return a * b;
}

fn process_ops_line(m: []const u64, rows: usize, ops: []const u8) u64 {
    var result: u64 = 0;

    var op_no: usize = 0;
    var op_iter = std.mem.splitScalar(u8, ops, ' ');
    while (op_iter.next()) |op| {
        if (op.len == 0) {
            continue;
        }

        switch (op[0]) {
            '+' => {
                result += apply_op_for_col(m, rows, op_no, add, 0);
            },
            '*' => {
                result += apply_op_for_col(m, rows, op_no, mul, 1);
            },
            else => {},
        }
        op_no += 1;
    }

    return result;
}

fn try_solve() !void {
    const ops_line_no = count_lines(input) - 1;

    var lines = std.mem.splitScalar(u8, input, '\n');
    var current_line: usize = 0;

    const allocator = std.heap.page_allocator;

    var flat_matrix = try std.ArrayList(u64).initCapacity(allocator, ops_line_no);
    defer flat_matrix.deinit(allocator);

    var answer: u64 = 0;

    while (lines.next()) |line| {
        if (line.len == 0) continue;

        if (current_line == ops_line_no) {
            answer = process_ops_line(flat_matrix.items, ops_line_no, line);
            break;
        }

        var numbers = std.mem.splitScalar(u8, line, ' ');
        while (numbers.next()) |num| {
            if (num.len == 0) continue;
            const parsed = try std.fmt.parseInt(u64, num, 10);
            try flat_matrix.append(allocator, parsed);
        }
        current_line += 1;
    }

    std.debug.print("{}\n", .{answer});
}
