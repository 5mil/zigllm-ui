//! evdev input reader — keyboard, mouse, touch.
//! Shared across all tiers.

const std = @import("std");

pub const EventType = enum(u16) {
    sync  = 0x00,
    key   = 0x01,
    rel   = 0x02,
    abs   = 0x03,
    _,
};

pub const InputEvent = extern struct {
    sec:   i64,
    usec:  i64,
    type:  u16,
    code:  u16,
    value: i32,
};

pub const EvdevReader = struct {
    fd: std.posix.fd_t,

    pub fn open(path: []const u8) !EvdevReader {
        const fd = try std.posix.open(path, .{ .ACCMODE = .RDONLY }, 0);
        return .{ .fd = fd };
    }

    pub fn close(self: *EvdevReader) void {
        std.posix.close(self.fd);
    }

    pub fn read(self: *EvdevReader) !InputEvent {
        var ev: InputEvent = undefined;
        _ = try std.posix.read(self.fd, std.mem.asBytes(&ev));
        return ev;
    }
};

/// Auto-detect first keyboard device
pub fn detectKeyboard() ![]const u8 {
    // TODO: scan /dev/input/by-id/ for kbd devices
    return "/dev/input/event0";
}

/// Auto-detect first mouse device
pub fn detectMouse() ![]const u8 {
    return "/dev/input/event1";
}

/// Auto-detect multitouch device
pub fn detectTouch() !bool {
    const f = std.fs.openFileAbsolute("/dev/input/touchscreen0", .{}) catch return false;
    f.close();
    return true;
}
