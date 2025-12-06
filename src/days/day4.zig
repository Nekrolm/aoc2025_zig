const std = @import("std");

const input = @embedFile("input4.txt");

pub fn solve() void {
    try_solve() catch |e| {
        std.debug.print("{}", .{e});
    };
}

fn try_solve() !void {
    // TODO: part 2

    var lines = std.mem.splitScalar(u8, input, '\n');

    const allocator = std.heap.page_allocator;
    var rows = try std.ArrayList([]const u8).initCapacity(allocator, 3000);
    defer rows.deinit(allocator);

    while (lines.next()) |line| {
        if (line.len == 0) continue;
        try rows.append(allocator, line);
    }

    const h = rows.items.len;
    if (h == 0) {
        std.debug.print("0\n", .{});
        return;
    }
    const w = rows.items[0].len;

    var result: usize = 0;
    const offs: [3]i32 = .{ -1, 0, 1 };

    const h_i32: i32 = @intCast(h);
    const w_i32: i32 = @intCast(w);

    for (0..h) |r| {
        const row = rows.items[r];
        for (0..w) |c| {
            if (row[c] != '@') continue;
            var neigh: usize = 0;
            const r_i32: i32 = @intCast(r);
            const c_i32: i32 = @intCast(c);
            for (offs) |dr| {
                for (offs) |dc| {
                    if (dr == 0 and dc == 0) continue;
                    const nr = r_i32 + dr;
                    const nc = c_i32 + dc;
                    if (nr < 0 or nc < 0) continue;
                    if (nr >= h_i32 or nc >= w_i32) continue;
                    const nr_idx: usize = @intCast(nr);
                    const nc_idx: usize = @intCast(nc);
                    if (rows.items[nr_idx][nc_idx] == '@') {
                        neigh += 1;
                    }
                }
                if (neigh >= 4) break;
            }
            if (neigh < 4) {
                // std.debug.print("{} {} \n", .{r, c});
                result += 1;
            }
        }
    }

    std.debug.print("{}\n", .{result});
}
