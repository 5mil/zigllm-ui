//! arcis_nav.zig — Arcis screen navigator
//! Tracks the active screen and dispatches render/input per tier.
//! Forma:  Chat, Search
//! Figura: + Workflow, Workbench
//! Visio:  + Library, Terms, Naming

const std        = @import("std");
const ApiClient  = @import("../ipc/api_client.zig").ApiClient;
const features   = @import("../features.zig");

const ChatScreen     = @import("../screens/chat.zig").ChatScreen;
const WorkbenchScreen = @import("../screens/workbench.zig").WorkbenchScreen;
const LibraryScreen  = @import("../screens/library.zig").LibraryScreen;
const TermsScreen    = @import("../screens/terms.zig").TermsScreen;
const NamingScreen   = @import("../screens/naming.zig").NamingScreen;
const WorkflowScreen = @import("../screens/workflow.zig").WorkflowScreen;

pub const ScreenId = enum {
    chat, workbench, library, terms, naming, workflow,
};

pub const Nav = struct {
    active:    ScreenId = .chat,
    tier:      features.Tier,
    allocator: std.mem.Allocator,
    client:    *ApiClient,

    // Screens (lazy init on first visit)
    chat:      ?ChatScreen     = null,
    workbench: ?WorkbenchScreen = null,
    library:   ?LibraryScreen  = null,
    terms:     ?TermsScreen    = null,
    naming:    ?NamingScreen   = null,
    workflow:  ?WorkflowScreen = null,

    pub fn init(allocator: std.mem.Allocator, client: *ApiClient, tier: features.Tier) Nav {
        return .{ .allocator = allocator, .client = client, .tier = tier };
    }

    pub fn deinit(self: *Nav) void {
        if (self.library)  |*s| s.deinit();
        if (self.terms)    |*s| s.deinit();
        if (self.naming)   |*s| s.deinit();
        if (self.workflow) |*s| s.deinit();
    }

    /// Navigate to screen (no-op if tier doesn’t permit).
    pub fn goTo(self: *Nav, id: ScreenId) void {
        switch (id) {
            .workflow => if (self.tier == .forma) return,
            .library, .terms, .naming => if (self.tier != .visio) return,
            else => {},
        }
        self.active = id;
        // Lazy init.
        switch (id) {
            .library  => if (self.library  == null) self.library  = LibraryScreen.init(self.allocator, self.client),
            .terms    => if (self.terms    == null) self.terms    = TermsScreen.init(self.allocator, self.client),
            .naming   => if (self.naming   == null) self.naming   = NamingScreen.init(self.allocator, self.client),
            .workflow => if (self.workflow == null) self.workflow = WorkflowScreen.init(self.allocator, self.client),
            else => {},
        }
    }

    /// Cycle to next available screen for this tier.
    pub fn cycleNext(self: *Nav) void {
        const order: []const ScreenId = switch (self.tier) {
            .forma   => &.{ .chat },
            .figura  => &.{ .chat, .workbench, .workflow },
            .visio   => &.{ .chat, .workbench, .workflow, .library, .terms, .naming },
        };
        for (order, 0..) |id, i| {
            if (id == self.active) {
                self.goTo(order[(i + 1) % order.len]);
                return;
            }
        }
    }

    /// Render active screen. Caller owns returned slice.
    pub fn render(self: *Nav) ![]const u8 {
        return switch (self.active) {
            .chat      => if (self.chat)     |*s| s.render() else self.placeholder("Chat"),
            .workbench => if (self.workbench)|*s| s.render() else self.placeholder("Workbench"),
            .library   => if (self.library)  |*s| s.render() else self.placeholder("Library"),
            .terms     => if (self.terms)    |*s| s.render() else self.placeholder("Terms"),
            .naming    => if (self.naming)   |*s| s.render() else self.placeholder("Naming"),
            .workflow  => if (self.workflow) |*s| s.render() else self.placeholder("Workflow"),
        };
    }

    fn placeholder(self: *Nav, name: []const u8) ![]const u8 {
        return std.fmt.allocPrint(self.allocator, "[ {s} screen loading... ]", .{name});
    }

    /// Tab bar string for status line.
    pub fn tabBar(self: *Nav) []const u8 {
        return switch (self.tier) {
            .forma  => "[Chat]",
            .figura => "[Chat] [Workbench] [Workflow]",
            .visio  => "[Chat] [Workbench] [Workflow] [Library] [Terms] [Naming]",
        };
    }
};
