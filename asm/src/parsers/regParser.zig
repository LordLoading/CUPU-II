const std = @import("std");
const utils = @import("../utils.zig");

pub fn parse(regStr: []const u8) u5 {
    if (!std.mem.containsAtLeast(u8, regStr, 1, "$")) {
        std.log.err("expected register, found: {s}", .{regStr});
        std.process.exit(1);
    }

    const trimmed = std.mem.trim(u8, regStr, " \t$");
    if (utils.isNumeric(trimmed)) {
        return std.fmt.parseInt(u5, trimmed, 10) catch |err| {
            std.log.err("parse reg error: {any}", .{err});
            std.process.exit(1);
        };
    }

    if (getRegByName(trimmed)) |reg| {
        return reg.number;
    }

    std.log.err("unknown register: {s}", .{regStr});
    std.process.exit(1);
}

pub const Reg = struct {
    name: []const u8,
    number: u5,
    purpose: []const u8,

    pub fn init(name: []const u8, number: u5, purpose: []const u8) Reg {
        return Reg{
            .name = name,
            .number = number,
            .purpose = purpose,
        };
    }
};

const regTable: []const Reg = &[_]Reg{
    Reg.init("z", 0, "zero register (always 0)"),
    Reg.init("ra", 28, "link/return address register"),
    Reg.init("address", 29, "scratch address register"),
    Reg.init("fp", 30, "frame pointer"),
    Reg.init("sp", 31, "stack pointer"),
};

pub fn getRegByName(name: []const u8) ?Reg {
    for (regTable) |reg| {
        if (std.mem.eql(u8, reg.name, name)) {
            return reg;
        }
    }
    return null;
}
