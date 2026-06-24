//! library.zig — Ancient Text Library screen (Visio tier)
//! Displays the Arcis Catalog: browse by tag, language, tradition.
//! Ingests new texts via POST /ingest. Paginated Viewer via keyword search.

const std    = @import("std");
const ApiClient = @import("../ipc/api_client.zig").ApiClient;

pub const LibraryScreen = struct {
    client:    *ApiClient,
    allocator: std.mem.Allocator,
    /// Current search query string
    query:     [256]u8 = std.mem.zeroes([256]u8),
    query_len: usize   = 0,
    /// Last response from /search
    results:   []const u8 = "",
    results_owned: bool   = false,
    /// Status line
    status:    [128]u8 = std.mem.zeroes([128]u8),

    pub fn init(allocator: std.mem.Allocator, client: *ApiClient) LibraryScreen {
        return .{ .client = client, .allocator = allocator };
    }

    pub fn deinit(self: *LibraryScreen) void {
        if (self.results_owned) self.allocator.free(self.results);
    }

    /// Called on Enter in search box.
    pub fn submitSearch(self: *LibraryScreen) void {
        if (self.results_owned) {
            self.allocator.free(self.results);
            self.results_owned = false;
        }
        const q = self.query[0..self.query_len];
        const resp = self.client.search(q) catch |err| {
            const msg = std.fmt.bufPrint(&self.status,
                "search error: {}", .{err}) catch return;
            _ = msg;
            return;
        };
        self.results       = resp;
        self.results_owned = true;
        _ = std.fmt.bufPrint(&self.status, "search ok", .{}) catch {};
    }

    /// Render: returns a text-mode frame buffer string. Caller owns slice.
    pub fn render(self: *LibraryScreen) ![]const u8 {
        return std.fmt.allocPrint(self.allocator,
            \\+────────────── ARCIS LIBRARY ──────────────+
            \\| Search: {s:<40} |
            \\+────────────────────────────────────────────+
            \\| Results: {s:<40} |
            \\+────────────────────────────────────────────+
            \\| Status:  {s:<40} |
            \\+────────────────────────────────────────────+
            ,
            .{
                self.query[0..self.query_len],
                self.results,
                self.status[0..std.mem.indexOfScalar(u8, &self.status, 0) orelse 0],
            },
        );
    }
};
