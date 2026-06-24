//! API health indicator.
//! Single TCP connect check — ~80 lines, zero overhead.
//! Available at all tiers with -Dping=true.

const std = @import("std");

pub const Status = enum { ok, warn, err };

var last_status: Status = .warn;
var last_check_ns: i128 = 0;
const CHECK_INTERVAL_NS: i128 = 1_000_000_000; // 1 second

pub fn check(allocator: std.mem.Allocator, host: []const u8, port: u16) Status {
    const now = std.time.nanoTimestamp();
    if (now - last_check_ns < CHECK_INTERVAL_NS) return last_status;
    last_check_ns = now;
    const stream = std.net.tcpConnectToHost(allocator, host, port) catch {
        last_status = .err;
        return .err;
    };
    stream.close();
    last_status = .ok;
    return .ok;
}

pub fn glyph(status: Status) u8 {
    return switch (status) {
        .ok   => 'G', // render as green dot in bitmap font layer
        .warn => 'Y',
        .err  => 'R',
    };
}
