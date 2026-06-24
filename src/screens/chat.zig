//! Chat screen — primary screen for all tiers.

const std = @import("std");
const config = @import("config");
const ChatWidget  = @import("../widgets/chat.zig").ChatWidget;
const InputBox    = @import("../widgets/input_box.zig").InputBox;
const StatusBar   = @import("../widgets/status_bar.zig").StatusBar;
const ApiClient   = @import("../ipc/api_client.zig").ApiClient;

pub const ChatScreen = struct {
    chat:       ChatWidget,
    input:      InputBox,
    status_bar: StatusBar,
    api:        *ApiClient,

    pub fn init(allocator: std.mem.Allocator, api: *ApiClient) !ChatScreen {
        return .{
            .chat       = ChatWidget.init(allocator),
            .input      = InputBox{},
            .status_bar = StatusBar{},
            .api        = api,
        };
    }

    pub fn deinit(self: *ChatScreen) void {
        self.chat.deinit();
    }

    pub fn onKey(self: *ChatScreen, ch: u8) !void {
        switch (ch) {
            '\n' => {
                const prompt = self.input.submit();
                try self.chat.append(.user, prompt);
                // TODO: send to api, stream response tokens back
            },
            8 => self.input.backspace(),
            else => self.input.insert(ch),
        }
    }

    pub fn tick(self: *ChatScreen) void {
        self.status_bar.update();
    }
};
