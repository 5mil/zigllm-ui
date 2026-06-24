//! Bottom-line event notification flash.
//! Renders a single line at screen bottom for N frames.
//! Available at all tiers with -Dnotify=true.

const std = @import("std");

pub const Notification = struct {
    message:    [256]u8 = [_]u8{0} ** 256,
    len:        usize = 0,
    frames_rem: u32   = 0,

    pub fn post(self: *Notification, msg: []const u8, frames: u32) void {
        const n = @min(msg.len, self.message.len);
        @memcpy(self.message[0..n], msg[0..n]);
        self.len = n;
        self.frames_rem = frames;
    }

    pub fn tick(self: *Notification) void {
        if (self.frames_rem > 0) self.frames_rem -= 1;
    }

    pub fn active(self: *const Notification) bool {
        return self.frames_rem > 0;
    }

    pub fn text(self: *const Notification) []const u8 {
        return self.message[0..self.len];
    }
};
