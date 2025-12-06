const std = @import("std");

const days = [_](*const fn () void){
    day0,
    @import("days/day1.zig").solve,
    @import("days/day2.zig").solve,
    @import("days/day3.zig").solve,
    @import("days/day4.zig").solve,
    @import("days/day5.zig").solve,
    @import("days/day6.zig").solve,
};

fn day0() void {
    std.debug.print("Specify day between 1 and {}\n", .{days.len - 1});
}

pub fn solve(day: u32) void {
    const day_sanitized = if (day < days.len) day else 0;
    days[day_sanitized]();
}
