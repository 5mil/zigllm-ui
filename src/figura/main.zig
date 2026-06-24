//! figura — modular workbench UI tier.
//! DRM/KMS display, TTF fonts, opt-in GPU, fully modular.

const std    = @import("std");
const config = @import("config");
const Drm    = @import("../display/drm.zig").DrmDisplay;
const Evdev  = @import("../input/evdev.zig").EvdevReader;
const keymap = @import("../input/keymap.zig");
const features = @import("../features.zig");
const ApiClient    = @import("../ipc/api_client.zig").ApiClient;
const ChatScreen   = @import("../screens/chat.zig").ChatScreen;
const WorkbenchScreen = @import("../screens/workbench.zig").WorkbenchScreen;

// Opt-in modules
const animate   = if (config.animate)   @import("../modules/animate.zig")   else void;
const net_stats = if (config.net_stats) @import("../modules/net_stats.zig") else void;
const ping_mod  = if (config.ping)      @import("../modules/ping.zig")      else void;
const notify    = if (config.notify)    @import("../modules/notify.zig")    else void;

pub const Screen = enum { chat, workbench, models, rag, settings };

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const caps = features.HardwareCaps.probe();
    _ = caps;

    var drm = try Drm.open();
    defer drm.close();

    var kbd = try Evdev.open(try @import("../input/evdev.zig").detectKeyboard());
    defer kbd.close();

    var api    = ApiClient.init(allocator, "127.0.0.1", 8080);
    var chat   = try ChatScreen.init(allocator, &api);
    defer chat.deinit();
    var bench  = WorkbenchScreen.init();
    _ = bench;

    var current_screen: Screen = .chat;
    var shift_held = false;

    while (true) {
        const ev = kbd.read() catch continue;
        if (ev.type == 0x01) {
            if (ev.code == 42 or ev.code == 54) shift_held = ev.value != 0;
            if (ev.code == 59 and ev.value == 1) { // F1 — workbench
                current_screen = if (current_screen == .workbench) .chat else .workbench;
            }
            if (ev.value == 1 or ev.value == 2) {
                if (current_screen == .chat) {
                    if (keymap.scancodeToChar(ev.code, shift_held)) |ch| {
                        try chat.onKey(ch);
                    }
                }
            }
        }

        chat.tick();
        drm.clear(0xFF181820);
        // TODO: dispatch render to current screen
        drm.flip();
    }
}
