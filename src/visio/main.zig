//! visio — full GPU UI tier.
//! WebGPU via mach-core, node graph, WASM export, all modules.

const std    = @import("std");
const config = @import("config");
const features = @import("../features.zig");
const ApiClient  = @import("../ipc/api_client.zig").ApiClient;
const ChatScreen = @import("../screens/chat.zig").ChatScreen;

// Visio-exclusive modules
const node_graph = if (config.node_graph) @import("../modules/node_graph.zig") else void;

// All figura modules also available
const animate   = if (config.animate)   @import("../modules/animate.zig")   else void;
const net_stats = if (config.net_stats) @import("../modules/net_stats.zig") else void;
const ping_mod  = if (config.ping)      @import("../modules/ping.zig")      else void;

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    // TODO: init mach-core window + WebGPU device
    // const app = try mach.core.init(.{ .title = "zigllm", .width = 1280, .height = 800 });

    var api  = ApiClient.init(allocator, "127.0.0.1", 8080);
    var chat = try ChatScreen.init(allocator, &api);
    defer chat.deinit();

    std.debug.print("zigllm-ui visio — WebGPU init pending mach integration\n", .{});

    // Main loop placeholder until mach is wired
    while (true) {
        chat.tick();
        std.time.sleep(16_666_667); // ~60fps
    }
}
