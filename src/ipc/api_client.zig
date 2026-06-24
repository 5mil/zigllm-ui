//! api_client.zig — Arcis HTTP client for zigllm-ui
//! Updated: routes now match Arcis Phase 13 server exactly.
//! POST /infer · POST /rag · GET|POST /search · POST /name
//! POST /workflow/run · POST /term/propose · POST /term/validate
//! POST /ingest · GET /health

const std = @import("std");
const net = std.net;

pub const DEFAULT_HOST = "127.0.0.1";
pub const DEFAULT_PORT: u16 = 8080;

pub const ApiClient = struct {
    host:      []const u8,
    port:      u16,
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator, host: []const u8, port: u16) ApiClient {
        return .{ .allocator = allocator, .host = host, .port = port };
    }

    // -----------------------------------------------------------------------
    // Core HTTP primitive
    // -----------------------------------------------------------------------

    /// Send a raw HTTP/1.1 request. Caller owns returned slice.
    pub fn request(
        self: *ApiClient,
        method: []const u8,
        path:   []const u8,
        body:   []const u8,
    ) ![]const u8 {
        const stream = try net.tcpConnectToHost(self.allocator, self.host, self.port);
        defer stream.close();

        const req = try std.fmt.allocPrint(self.allocator,
            "{s} {s} HTTP/1.1\r\nHost: {s}:{d}\r\nContent-Type: application/json\r\nContent-Length: {d}\r\nConnection: close\r\n\r\n{s}",
            .{ method, path, self.host, self.port, body.len, body },
        );
        defer self.allocator.free(req);
        try stream.writeAll(req);

        var buf = std.ArrayList(u8).init(self.allocator);
        var tmp: [4096]u8 = undefined;
        while (true) {
            const n = stream.read(&tmp) catch break;
            if (n == 0) break;
            try buf.appendSlice(tmp[0..n]);
        }
        const raw = try buf.toOwnedSlice();
        // Strip HTTP headers — return body only.
        if (std.mem.indexOf(u8, raw, "\r\n\r\n")) |idx| {
            const resp_body = try self.allocator.dupe(u8, raw[idx + 4 ..]);
            self.allocator.free(raw);
            return resp_body;
        }
        return raw;
    }

    // -----------------------------------------------------------------------
    // Inference
    // -----------------------------------------------------------------------

    pub fn infer(self: *ApiClient, prompt: []const u8) ![]const u8 {
        const body = try std.fmt.allocPrint(self.allocator,
            "{{\"prompt\":\"{s}\"}}", .{prompt});
        defer self.allocator.free(body);
        return self.request("POST", "/infer", body);
    }

    pub fn rag(self: *ApiClient, query: []const u8) ![]const u8 {
        const body = try std.fmt.allocPrint(self.allocator,
            "{{\"query\":\"{s}\"}}", .{query});
        defer self.allocator.free(body);
        return self.request("POST", "/rag", body);
    }

    // -----------------------------------------------------------------------
    // Search
    // -----------------------------------------------------------------------

    pub fn search(self: *ApiClient, q: []const u8) ![]const u8 {
        const body = try std.fmt.allocPrint(self.allocator,
            "{{\"q\":\"{s}\"}}", .{q});
        defer self.allocator.free(body);
        return self.request("POST", "/search", body);
    }

    // -----------------------------------------------------------------------
    // Naming
    // -----------------------------------------------------------------------

    pub fn generateName(
        self: *ApiClient,
        kind:      []const u8,
        tradition: []const u8,
        rank:      []const u8,
    ) ![]const u8 {
        const body = try std.fmt.allocPrint(self.allocator,
            "{{\"kind\":\"{s}\",\"tradition\":\"{s}\",\"rank\":\"{s}\"}}",
            .{ kind, tradition, rank },
        );
        defer self.allocator.free(body);
        return self.request("POST", "/name", body);
    }

    // -----------------------------------------------------------------------
    // Workflow
    // -----------------------------------------------------------------------

    pub fn workflowRun(
        self:        *ApiClient,
        workflow_id: u64,
        payload:     []const u8,
    ) ![]const u8 {
        const body = try std.fmt.allocPrint(self.allocator,
            "{{\"workflow_id\":\"{d}\",\"payload\":\"{s}\"}}",
            .{ workflow_id, payload },
        );
        defer self.allocator.free(body);
        return self.request("POST", "/workflow/run", body);
    }

    // -----------------------------------------------------------------------
    // Terminology
    // -----------------------------------------------------------------------

    pub fn termPropose(
        self:       *ApiClient,
        label:      []const u8,
        definition: []const u8,
        domain:     []const u8,
    ) ![]const u8 {
        const body = try std.fmt.allocPrint(self.allocator,
            "{{\"label\":\"{s}\",\"definition\":\"{s}\",\"domain\":\"{s}\"}}",
            .{ label, definition, domain },
        );
        defer self.allocator.free(body);
        return self.request("POST", "/term/propose", body);
    }

    pub fn termValidate(self: *ApiClient, id: u64) ![]const u8 {
        const body = try std.fmt.allocPrint(self.allocator,
            "{{\"id\":\"{d}\"}}", .{id});
        defer self.allocator.free(body);
        return self.request("POST", "/term/validate", body);
    }

    // -----------------------------------------------------------------------
    // Health / utility
    // -----------------------------------------------------------------------

    pub fn ping(self: *ApiClient) bool {
        const stream = net.tcpConnectToHost(self.allocator, self.host, self.port)
            catch return false;
        stream.close();
        return true;
    }

    pub fn health(self: *ApiClient) ![]const u8 {
        return self.request("GET", "/health", "");
    }
};

/// Lightweight token accumulator for streaming inference output.
pub const TokenStream = struct {
    buffer: [65536]u8 = undefined,
    len:    usize     = 0,
    done:   bool      = false,

    pub fn append(self: *TokenStream, token: []const u8) void {
        const end = @min(self.len + token.len, self.buffer.len);
        @memcpy(self.buffer[self.len..end], token[0 .. end - self.len]);
        self.len = end;
    }

    pub fn text(self: *const TokenStream) []const u8 {
        return self.buffer[0..self.len];
    }

    pub fn reset(self: *TokenStream) void {
        self.len  = 0;
        self.done = false;
    }
};
