//! Single/multi-line text input widget.
//! Shared across all tiers.

const std = @import("std");

pub const InputBox = struct {
    buf:    [4096]u8 = [_]u8{0} ** 4096,
    len:    usize    = 0,
    cursor: usize    = 0,

    pub fn insert(self: *InputBox, ch: u8) void {
        if (self.len >= self.buf.len - 1) return;
        std.mem.copyBackwards(
            u8,
            self.buf[self.cursor + 1 .. self.len + 1],
            self.buf[self.cursor .. self.len]
        );
        self.buf[self.cursor] = ch;
        self.len    += 1;
        self.cursor += 1;
    }

    pub fn backspace(self: *InputBox) void {
        if (self.cursor == 0) return;
        std.mem.copyForwards(
            u8,
            self.buf[self.cursor - 1 .. self.len - 1],
            self.buf[self.cursor .. self.len]
        );
        self.len    -= 1;
        self.cursor -= 1;
    }

    pub fn submit(self: *InputBox) []const u8 {
        const s = self.buf[0..self.len];
        self.len    = 0;
        self.cursor = 0;
        return s;
    }

    pub fn text(self: *const InputBox) []const u8 {
        return self.buf[0..self.len];
    }
};
