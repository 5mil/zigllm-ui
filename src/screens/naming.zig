//! naming.zig — Name Generator screen (Visio tier)
//! Select tradition (all 10), rank, kind — calls POST /name.
//! Displays generated name with id, tradition, rank.

const std       = @import("std");
const ApiClient = @import("../ipc/api_client.zig").ApiClient;

pub const TRADITIONS = [_][]const u8{
    "greek", "latin", "sumerian", "arabic", "norse",
    "sanskrit", "akkadian", "hebrew", "celtic", "egyptian",
};

pub const RANKS = [_][]const u8{
    "initiate", "adept", "scholar", "sage", "archon", "sovereign",
};

pub const KINDS = [_][]const u8{ "wizard", "space" };

pub const NamingScreen = struct {
    client:          *ApiClient,
    allocator:       std.mem.Allocator,
    tradition_idx:   usize = 0,
    rank_idx:        usize = 0,
    kind_idx:        usize = 0,
    /// Last generated name response JSON
    result:          []const u8 = "",
    result_owned:    bool       = false,
    status:          [128]u8 = std.mem.zeroes([128]u8),

    pub fn init(allocator: std.mem.Allocator, client: *ApiClient) NamingScreen {
        return .{ .client = client, .allocator = allocator };
    }

    pub fn deinit(self: *NamingScreen) void {
        if (self.result_owned) self.allocator.free(self.result);
    }

    pub fn cycleTradition(self: *NamingScreen) void {
        self.tradition_idx = (self.tradition_idx + 1) % TRADITIONS.len;
    }

    pub fn cycleRank(self: *NamingScreen) void {
        self.rank_idx = (self.rank_idx + 1) % RANKS.len;
    }

    pub fn cycleKind(self: *NamingScreen) void {
        self.kind_idx = (self.kind_idx + 1) % KINDS.len;
    }

    pub fn generate(self: *NamingScreen) void {
        if (self.result_owned) { self.allocator.free(self.result); self.result_owned = false; }
        const resp = self.client.generateName(
            KINDS[self.kind_idx],
            TRADITIONS[self.tradition_idx],
            RANKS[self.rank_idx],
        ) catch |err| {
            _ = std.fmt.bufPrint(&self.status, "error: {}", .{err}) catch {};
            return;
        };
        self.result = resp; self.result_owned = true;
        _ = std.fmt.bufPrint(&self.status, "generated", .{}) catch {};
    }

    pub fn render(self: *NamingScreen) ![]const u8 {
        return std.fmt.allocPrint(self.allocator,
            \\+──────── ARCIS NAME GENERATOR ────────+
            \\| Kind:      [{s:<10}]  [Tab to cycle]  |
            \\| Tradition: [{s:<10}]  [Tab to cycle]  |
            \\| Rank:      [{s:<10}]  [Tab to cycle]  |
            \\|────────────────────────────────────────────|
            \\| Result:  {s:<36} |
            \\| Status:  {s:<36} |
            \\+────────────────────────────────────────────+
            ,
            .{
                KINDS[self.kind_idx],
                TRADITIONS[self.tradition_idx],
                RANKS[self.rank_idx],
                self.result,
                self.status[0..std.mem.indexOfScalar(u8, &self.status, 0) orelse 0],
            },
        );
    }
};
