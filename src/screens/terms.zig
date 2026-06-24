//! terms.zig — Terminology Directory screen (Visio tier)
//! Propose, validate, and browse governed ontology terms.
//! Wraps POST /term/propose and POST /term/validate.

const std       = @import("std");
const ApiClient = @import("../ipc/api_client.zig").ApiClient;

pub const TermMode = enum { propose, validate, browse };

pub const TermsScreen = struct {
    client:     *ApiClient,
    allocator:  std.mem.Allocator,
    mode:       TermMode    = .propose,
    /// Propose form fields
    label:      [128]u8 = std.mem.zeroes([128]u8),
    label_len:  usize   = 0,
    defn:       [256]u8 = std.mem.zeroes([256]u8),
    defn_len:   usize   = 0,
    domain:     [64]u8  = std.mem.zeroes([64]u8),
    domain_len: usize   = 0,
    /// Validate form field
    id_buf:     [20]u8  = std.mem.zeroes([20]u8),
    id_len:     usize   = 0,
    /// Output
    output:     []const u8 = "",
    output_owned: bool     = false,
    status:     [128]u8 = std.mem.zeroes([128]u8),

    pub fn init(allocator: std.mem.Allocator, client: *ApiClient) TermsScreen {
        return .{ .client = client, .allocator = allocator };
    }

    pub fn deinit(self: *TermsScreen) void {
        if (self.output_owned) self.allocator.free(self.output);
    }

    pub fn submitPropose(self: *TermsScreen) void {
        if (self.output_owned) { self.allocator.free(self.output); self.output_owned = false; }
        const resp = self.client.termPropose(
            self.label[0..self.label_len],
            self.defn[0..self.defn_len],
            self.domain[0..self.domain_len],
        ) catch |err| {
            _ = std.fmt.bufPrint(&self.status, "propose error: {}", .{err}) catch {};
            return;
        };
        self.output = resp; self.output_owned = true;
        _ = std.fmt.bufPrint(&self.status, "proposed", .{}) catch {};
    }

    pub fn submitValidate(self: *TermsScreen) void {
        if (self.output_owned) { self.allocator.free(self.output); self.output_owned = false; }
        const id = std.fmt.parseInt(u64, self.id_buf[0..self.id_len], 10) catch {
            _ = std.fmt.bufPrint(&self.status, "invalid id", .{}) catch {};
            return;
        };
        const resp = self.client.termValidate(id) catch |err| {
            _ = std.fmt.bufPrint(&self.status, "validate error: {}", .{err}) catch {};
            return;
        };
        self.output = resp; self.output_owned = true;
        _ = std.fmt.bufPrint(&self.status, "validated", .{}) catch {};
    }

    pub fn render(self: *TermsScreen) ![]const u8 {
        return std.fmt.allocPrint(self.allocator,
            \\+─────── ARCIS TERMINOLOGY [{s}] ───────+
            \\| Label:      {s:<32} |
            \\| Definition: {s:<32} |
            \\| Domain:     {s:<32} |
            \\| ID (val):   {s:<32} |
            \\|────────────────────────────────────────────|
            \\| Output: {s:<36} |
            \\| Status: {s:<36} |
            \\+────────────────────────────────────────────+
            ,
            .{
                @tagName(self.mode),
                self.label[0..self.label_len],
                self.defn[0..self.defn_len],
                self.domain[0..self.domain_len],
                self.id_buf[0..self.id_len],
                self.output,
                self.status[0..std.mem.indexOfScalar(u8, &self.status, 0) orelse 0],
            },
        );
    }
};
