//! Shared API client — identical across forma, figura, visio.
//! Connects to zigllm-api over localhost HTTP/WebSocket.
//! Consumes SSE token streams for live inference output.

const std = @import("std");

pub const DEFAULT_HOST = "127.0.0.1";
pub const DEFAULT_PORT = 8080;

pub const ApiClient = struct {
    host: []const u8,
    port: u16,
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator, host: []const u8, port: u16) ApiClient {
        return .{ .allocator = allocator, .host = host, .port = port };
    }

    /// POST /v1/chat/completions — returns a token stream reader
    pub fn chat(self: *ApiClient, prompt: []const u8) !TokenStream {
        _ = self;
        _ = prompt;
        // TODO: open TCP connection, write HTTP request, return SSE reader
        return TokenStream{};
    }

    /// GET /v1/models — returns list of loaded models
    pub fn listModels(self: *ApiClient) ![]const u8 {
        _ = self;
        // TODO: HTTP GET, parse JSON response
        return "[]";
    }

    /// GET /health — returns true if api is reachable
    pub fn ping(self: *ApiClient) bool {
        const stream = std.net.tcpConnectToHost(
            self.allocator, self.host, self.port
        ) catch return false;
        stream.close();
        return true;
    }
};

pub const TokenStream = struct {
    buffer: [65536]u8 = undefined,
    len:    usize     = 0,
    done:   bool      = false,

    /// Append a token chunk from SSE stream
    pub fn append(self: *TokenStream, token: []const u8) void {
        const end = @min(self.len + token.len, self.buffer.len);
        @memcpy(self.buffer[self.len..end], token[0 .. end - self.len]);
        self.len = end;
    }

    pub fn text(self: *const TokenStream) []const u8 {
        return self.buffer[0..self.len];
    }
};
