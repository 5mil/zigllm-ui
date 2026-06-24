//! forma/main.zig — Arcis Forma tier entry point
//! Minimal UI: Chat only

const std       = @import("std");
const ApiClient = @import("../ipc/api_client.zig").ApiClient;
const Nav       = @import("../modules/arcis_nav.zig").Nav;

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var client = ApiClient.init(allocator, "127.0.0.1", 8080);
    var nav    = Nav.init(allocator, &client, .forma);
    defer nav.deinit();

    std.debug.print("Arcis UI — Forma tier\n", .{});
    std.debug.print("Tabs: {s}\n", .{nav.tabBar()});
    std.debug.print("Arcis server reachable: {}\n", .{client.ping()});

    nav.goTo(.chat);
    const frame = try nav.render();
    defer allocator.free(frame);
    std.debug.print("{s}\n", .{frame});
}
