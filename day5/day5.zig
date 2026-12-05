const std = @import("std");

const Rules = struct {
    max_presses: ?u64 = null,
    max_display: ?u64 = null,
};

const Button = union(enum) {
    append: u64,
    mul: u64,
    div: u64,
    replace: struct { from: []const u8, to: []const u8 },
    oct,
    bksp,

    fn apply(self: Button, val: u64, max_display: ?u64, alloc: std.mem.Allocator) !u64 {
        var next: u64 = undefined;

        switch (self) {
            .append => |a| {
                var mult: u64 = 10;
                var tmp = a;
                while (tmp >= 10) : (tmp /= 10) {
                    mult *= 10;
                }
                next = val * mult + a;
            },
            .mul => |a| next = val * a,
            .div => |a| next = val / a,
            .replace => |r| {
                const as_str = try std.fmt.allocPrint(alloc, "{d}", .{val});
                const replaced = try std.mem.replaceOwned(u8, alloc, as_str, r.from, r.to);
                next = try std.fmt.parseInt(u64, replaced, 10);
            },
            .oct => {
                const oct_str = try std.fmt.allocPrint(alloc, "{o}", .{val});
                next = try std.fmt.parseInt(u64, oct_str, 10);
            },
            .bksp => next = val / 10,
        }

        if (max_display) |cap| {
            if (next > cap) return val;
        }
        return next;
    }
};

fn parseButton(inst: []const u8) !Button {
    if (std.mem.eql(u8, inst, "oct")) {
        return .oct;
    } else if (std.mem.eql(u8, inst, "bksp")) {
        return .bksp;
    } else if (std.mem.startsWith(u8, inst, "*")) {
        return .{ .mul = try std.fmt.parseInt(u64, inst[1..], 10) };
    } else if (std.mem.startsWith(u8, inst, "/")) {
        return .{ .div = try std.fmt.parseInt(u64, inst[1..], 10) };
    } else if (std.mem.find(u8, inst, "->")) |arrow_idx| {
        return .{ .replace = .{
            .from = inst[0..arrow_idx],
            .to = inst[arrow_idx + 2 ..],
        } };
    } else {
        return .{ .append = try std.fmt.parseInt(u64, inst, 10) };
    }
}

fn parseButtons(alloc: std.mem.Allocator, content: []const u8) ![]const Button {
    var buttons: std.ArrayList(Button) = .empty;

    var head = content;
    while (std.mem.findScalar(u8, head, '[')) |start| {
        const tail = head[start + 1 ..];
        const end = std.mem.findScalar(u8, tail, ']').?;

        const inst = std.mem.trim(u8, tail[0..end], " \n");
        try buttons.append(alloc, try parseButton(inst));

        head = tail[end + 1 ..];
    }

    return buttons.toOwnedSlice(alloc);
}

fn sumKeys(map: *const std.AutoHashMap(u64, void)) u64 {
    var sum: u64 = 0;
    var key_it = map.keyIterator();
    while (key_it.next()) |key| {
        sum += key.*;
    }
    return sum;
}

fn solve(alloc: std.mem.Allocator, buttons: []const Button, rules: Rules) !u64 {
    var seen = std.AutoHashMap(u64, void).init(alloc);
    try seen.put(0, {});

    var current_values: std.ArrayList(u64) = .empty;
    try current_values.append(alloc, 0);

    var presses: usize = 0;
    while (current_values.items.len > 0) : (presses += 1) {
        if (rules.max_presses) |limit| {
            if (presses >= limit) break;
        }

        var next_values: std.ArrayList(u64) = .empty;

        for (current_values.items) |current_val| {
            for (buttons) |btn| {
                const next_val = try btn.apply(current_val, rules.max_display, alloc);
                const entry = try seen.getOrPut(next_val);
                if (!entry.found_existing) {
                    try next_values.append(alloc, next_val);
                }
            }
        }

        current_values = next_values;
    }

    return sumKeys(&seen);
}

pub fn main(init: std.process.Init) !void {
    const alloc = init.arena.allocator();
    const io = init.io;

    const args = try init.minimal.args.toSlice(alloc);
    if (args.len < 2) {
        std.debug.print("Provide filepath", .{});
        std.process.exit(1);
    }

    const cwd = std.Io.Dir.cwd();
    const content = try cwd.readFileAlloc(io, args[1], alloc, .unlimited);

    const buttons = try parseButtons(alloc, content);

    const part1 = try solve(alloc, buttons, .{ .max_presses = 3 });
    std.debug.print("Part 1 solution is {d}\n", .{part1});

    const part2 = try solve(alloc, buttons, .{ .max_display = 9999 });
    std.debug.print("Part 2 solution is {d}\n", .{part2});
}
