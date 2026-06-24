//! visio/main.zig — Arcis Visio tier entry point
//! Full engine UI: Chat + Workbench + Workflow + Library + Terms + Naming
//! Connects to Arcis server on 127.0.0.1:8080

const std       = @import("std");
const ApiClient = @import("../ipc/api_client.zig").ApiClient;
const Nav       = @import("../modules/arcis_nav.zig").Nav;
const features  = @import("../features.zig");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var client = ApiClient.init(allocator, "127.0.0.1", 8080);
    var nav    = Nav.init(allocator, &client, .visio);
    defer nav.deinit();

    std.debug.print("Arcis UI — Visio tier\n", .{});
    std.debug.print("Tabs: {s}\n", .{nav.tabBar()});
    std.debug.print("Arcis server reachable: {}\n", .{client.ping()});

    // Initial render.
    nav.goTo(.chat);
    const frame = try nav.render();
    defer allocator.free(frame);
    std.debug.print("{s}\n", .{frame});

    // Demo: cycle through all screens.
    const screens = [_]@import("../modules/arcis_nav.zig").ScreenId{
        .workbench, .workflow, .library, .terms, .naming,
    };
    for (screens) |s| {
        nav.goTo(s);
        const f = try nav.render();
        defer allocator.free(f);
        std.debug.print("{s}\n", .{f});
    }
}
