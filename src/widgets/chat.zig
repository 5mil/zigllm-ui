//! Chat message list widget — shared across all tiers.
//! Renders with bitmap font on forma, TTF on figura/visio.

const std = @import("std");
const config = @import("config");

pub const Role = enum { user, assistant, system };

pub const Message = struct {
    role:    Role,
    content: []const u8,
};

pub const ChatWidget = struct {
    messages:   std.ArrayList(Message),
    scroll_off: usize = 0,
    allocator:  std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator) ChatWidget {
        return .{
            .messages  = std.ArrayList(Message).init(allocator),
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *ChatWidget) void {
        self.messages.deinit();
    }

    pub fn append(self: *ChatWidget, role: Role, content: []const u8) !void {
        try self.messages.append(.{ .role = role, .content = content });
    }

    pub fn scrollDown(self: *ChatWidget, lines: usize) void {
        self.scroll_off +|= lines;
    }

    pub fn scrollUp(self: *ChatWidget, lines: usize) void {
        self.scroll_off -|= lines;
    }

    pub fn visibleMessages(self: *const ChatWidget, max: usize) []const Message {
        const start = @min(self.scroll_off, self.messages.items.len);
        const end   = @min(start + max, self.messages.items.len);
        return self.messages.items[start..end];
    }
};
