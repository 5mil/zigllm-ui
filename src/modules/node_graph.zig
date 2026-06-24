//! ComfyUI-style node graph canvas.
//! Visio-only module. Enabled by -Dnode_graph=true.

const std = @import("std");
const config = @import("config");

comptime {
    if (config.node_graph and config.tier != .visio) {
        @compileError("Module 'node_graph' requires tier 'visio'");
    }
}

pub const Vec2 = struct { x: f32, y: f32 };

pub const Port = struct {
    name:    []const u8,
    kind:    enum { input, output },
    pos:     Vec2 = .{ .x = 0, .y = 0 },
    connected: bool = false,
};

pub const Node = struct {
    id:      u32,
    title:   []const u8,
    pos:     Vec2,
    size:    Vec2 = .{ .x = 180, .y = 120 },
    inputs:  []Port,
    outputs: []Port,
    dragging: bool = false,
};

pub const Edge = struct {
    from_node: u32,
    from_port: u32,
    to_node:   u32,
    to_port:   u32,
};

pub const Graph = struct {
    nodes: std.ArrayList(Node),
    edges: std.ArrayList(Edge),
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator) Graph {
        return .{
            .nodes = std.ArrayList(Node).init(allocator),
            .edges = std.ArrayList(Edge).init(allocator),
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *Graph) void {
        self.nodes.deinit();
        self.edges.deinit();
    }

    pub fn addNode(self: *Graph, node: Node) !void {
        try self.nodes.append(node);
    }

    pub fn addEdge(self: *Graph, edge: Edge) !void {
        try self.edges.append(edge);
    }
};
