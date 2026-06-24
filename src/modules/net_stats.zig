//! Live hardware stats: CPU, RAM, VRAM, token rate.
//! Lightweight — reads /proc/stat and /proc/meminfo.
//! Available at all tiers with -Dnet_stats=true.

const std = @import("std");

pub const Stats = struct {
    cpu_pct:    f32 = 0,
    ram_used_mb: u32 = 0,
    ram_total_mb: u32 = 0,
    tokens_per_sec: f32 = 0,

    pub fn read() Stats {
        var s = Stats{};
        s.ram_used_mb  = readMemInfo("MemAvailable") catch 0;
        s.ram_total_mb = readMemInfo("MemTotal") catch 0;
        return s;
    }
};

fn readMemInfo(key: []const u8) !u32 {
    const f = try std.fs.openFileAbsolute("/proc/meminfo", .{});
    defer f.close();
    var buf: [4096]u8 = undefined;
    const n = try f.read(&buf);
    const text = buf[0..n];
    // Find key in text, parse value in kB, convert to MB
    const idx = std.mem.indexOf(u8, text, key) orelse return 0;
    const line = text[idx..];
    const colon = std.mem.indexOf(u8, line, ":") orelse return 0;
    const rest = std.mem.trim(u8, line[colon+1..], " \t\n");
    const space = std.mem.indexOf(u8, rest, " ") orelse rest.len;
    const kb = std.fmt.parseInt(u32, rest[0..space], 10) catch return 0;
    return kb / 1024;
}
