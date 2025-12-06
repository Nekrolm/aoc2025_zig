const std = @import("std");

const input = @embedFile("input2.txt");

pub fn solve() void {
    try_solve() catch |e| {
        std.debug.print("{}", .{e});
    };
}

const IntervalError = error{InvalidInterval};

fn repeat_digits(x: u64, pow: u64, n: usize) u64 {
    var result: u64 = 0;
    for (0..n) |_| {
        result *= pow;
        result += x;
    }
    return result;
}

const IdSet = std.hash_map.AutoHashMap(u64, void);

fn find_invalids_n(left: []const u8, right: []const u8, n: usize, ids: *IdSet) !void {
    const right_int: u64 = try std.fmt.parseInt(u64, right, 10);
    const left_int: u64 = try std.fmt.parseInt(u64, left, 10);

    var pow = @max(10, std.math.pow(u64, 10, (left.len / n)));
    const max_pow = std.math.pow(u64, 10, (right.len + n - 1) / n);

    // std.debug.print("{} {} {}", .{n, pow, max_pow});

    while (pow <= max_pow) {
        var x: u64 = pow / 10;
        while (x < pow) {
            const id = repeat_digits(x, pow, n);

            // std.debug.print("try n={} {}\n", .{n, id});

            if (id > right_int) {
                break;
            }
            if (id >= left_int) {
                try ids.put(id, {});
            }
            x += 1;
        }
        pow *= 10;
    }
}

fn process_raw_interval(interval: []const u8) !u64 {
    var bounds = std.mem.splitScalar(u8, interval, '-');

    const left = bounds.next() orelse {
        return IntervalError.InvalidInterval;
    };
    const right = bounds.next() orelse {
        return IntervalError.InvalidInterval;
    };

    // const right_int: u64 = try std.fmt.parseInt(u64, right, 10);
    // const left_int: u64 = try std.fmt.parseInt(u64, left, 10);

    // var pow = @max(10, std.math.pow(u64, 10, left.len / 2));
    // const max_pow = std.math.pow(u64, 10, right.len / 2);

    // var answer: u64 = 0;

    // while (pow <= max_pow) {
    //     var x: u64 = pow / 10;
    //     while (x < pow) {
    //         const id = x * pow + x;

    //         if (id > right_int) {
    //             break;
    //         }
    //         if (id >= left_int) {
    //             answer += id;
    //         }
    //         x += 1;
    //     }
    //     pow *= 10;
    // }

    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    var ids = IdSet.init(allocator);
    defer ids.deinit();

    for (2..right.len + 1) |n| {
        try find_invalids_n(left, right, n, &ids);
    }

    var answer: u64 = 0;
    var ids_iter = ids.keyIterator();
    // std.debug.print("{s}\n", .{interval});
    while (ids_iter.next()) |id| {
        // std.debug.print("{}, ", .{id.*});
        answer += id.*;
    }
    // std.debug.print("\n", .{});

    return answer;
}

fn try_solve() !void {
    var intervals = std.mem.splitScalar(u8, input, ',');

    var answer: u64 = 0;

    while (intervals.next()) |interval| {
        if (interval.len == 0) {
            continue;
        }
        answer += try process_raw_interval(interval);
    }

    std.debug.print("{}\n", .{answer});
}
