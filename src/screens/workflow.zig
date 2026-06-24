//! workflow.zig — Workflow Runner screen (Figura + Visio tiers)
//! Enter a workflow ID and payload, run via POST /workflow/run,
//! display job_id and status.

const std       = @import("std");
const ApiClient = @import("../ipc/api_client.zig").ApiClient;

pub const WorkflowScreen = struct {
    client:       *ApiClient,
    allocator:    std.mem.Allocator,
    wf_id_buf:    [20]u8  = std.mem.zeroes([20]u8),
    wf_id_len:    usize   = 0,
    payload_buf:  [512]u8 = std.mem.zeroes([512]u8),
    payload_len:  usize   = 0,
    output:       []const u8 = "",
    output_owned: bool       = false,
    status:       [128]u8 = std.mem.zeroes([128]u8),

    pub fn init(allocator: std.mem.Allocator, client: *ApiClient) WorkflowScreen {
        return .{ .client = client, .allocator = allocator };
    }

    pub fn deinit(self: *WorkflowScreen) void {
        if (self.output_owned) self.allocator.free(self.output);
    }

    pub fn submit(self: *WorkflowScreen) void {
        if (self.output_owned) { self.allocator.free(self.output); self.output_owned = false; }
        const id = std.fmt.parseInt(u64, self.wf_id_buf[0..self.wf_id_len], 10) catch {
            _ = std.fmt.bufPrint(&self.status, "invalid workflow_id", .{}) catch {};
            return;
        };
        const resp = self.client.workflowRun(id, self.payload_buf[0..self.payload_len]) catch |err| {
            _ = std.fmt.bufPrint(&self.status, "run error: {}", .{err}) catch {};
            return;
        };
        self.output = resp; self.output_owned = true;
        _ = std.fmt.bufPrint(&self.status, "submitted", .{}) catch {};
    }

    pub fn render(self: *WorkflowScreen) ![]const u8 {
        return std.fmt.allocPrint(self.allocator,
            \\+──────── ARCIS WORKFLOW RUNNER ────────+
            \\| Workflow ID: {s:<32} |
            \\| Payload:     {s:<32} |
            \\|────────────────────────────────────────────|
            \\| Output:  {s:<36} |
            \\| Status:  {s:<36} |
            \\+────────────────────────────────────────────+
            ,
            .{
                self.wf_id_buf[0..self.wf_id_len],
                self.payload_buf[0..self.payload_len],
                self.output,
                self.status[0..std.mem.indexOfScalar(u8, &self.status, 0) orelse 0],
            },
        );
    }
};
