//! forma — minimal framebuffer UI tier.
//! Direct /dev/fb0 access, PSF2 bitmap font, zero external deps.
//! Hard binary ceiling: 2MB.

const std     = @import("std");
const config  = @import("config");
const Fb      = @import("../display/fb.zig").Framebuffer;
const Evdev   = @import("../input/evdev.zig").EvdevReader;
const keymap  = @import("../input/keymap.zig");
const ApiClient = @import("../ipc/api_client.zig").ApiClient;
const ChatScreen = @import("../screens/chat.zig").ChatScreen;
const StatusBar  = @import("../widgets/status_bar.zig").StatusBar;

// Conditional module imports
const notify    = if (config.notify)    @import("../modules/notify.zig")    else void;
const net_stats = if (config.net_stats) @import("../modules/net_stats.zig") else void;
const ping_mod  = if (config.ping)      @import("../modules/ping.zig")      else void;

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var fb = try Fb.open();
    defer fb.close();

    var kbd = try Evdev.open(try @import("../input/evdev.zig").detectKeyboard());
    defer kbd.close();

    var api = ApiClient.init(allocator, "127.0.0.1", 8080);
    var screen = try ChatScreen.init(allocator, &api);
    defer screen.deinit();

    var shift_held = false;

    // Main render loop
    while (true) {
        // Input
        const ev = kbd.read() catch continue;
        if (ev.type == 0x01) { // EV_KEY
            if (ev.code == 42 or ev.code == 54) shift_held = ev.value != 0; // LSHIFT/RSHIFT
            if (ev.value == 1 or ev.value == 2) { // key down or repeat
                if (keymap.scancodeToChar(ev.code, shift_held)) |ch| {
                    try screen.onKey(ch);
                }
            }
        }

        // Tick
        screen.tick();

        // Render
        fb.clear(0xFF181820); // surface color
        // TODO: render chat widget, status bar, input box to fb.pixels
        // using bitmap font glyph blitting
        fb.flip();
    }
}
