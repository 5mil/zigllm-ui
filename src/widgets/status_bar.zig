//! Status bar widget — model name, tok/s, clock, ping dot.
//! Modules activate conditionally via config flags.

const std = @import("std");
const config = @import("config");

pub const StatusBar = struct {
    model_name:  [64]u8 = [_]u8{0} ** 64,
    model_len:   usize = 0,
    tokens_sec:  f32   = 0,
    ping_ok:     bool  = false,
    clock_buf:   [8]u8 = [_]u8{0} ** 8,

    pub fn update(self: *StatusBar) void {
        if (config.clock) self.updateClock();
    }

    fn updateClock(self: *StatusBar) void {
        const ts = std.time.timestamp();
        const secs_day = @mod(ts, 86400);
        const h: u64 = @intCast(@divTrunc(secs_day, 3600));
        const m: u64 = @intCast(@divTrunc(@mod(secs_day, 3600), 60));
        _ = std.fmt.bufPrint(&self.clock_buf, "{d:0>2}:{d:0>2}", .{ h, m }) catch {};
    }

    pub fn setModel(self: *StatusBar, name: []const u8) void {
        const n = @min(name.len, self.model_name.len);
        @memcpy(self.model_name[0..n], name[0..n]);
        self.model_len = n;
    }

    pub fn modelName(self: *const StatusBar) []const u8 {
        return self.model_name[0..self.model_len];
    }

    pub fn clock(self: *const StatusBar) []const u8 {
        return self.clock_buf[0..5];
    }
};
