//! DRM/KMS display backend.
//! Used by figura (primary) and visio.
//! Supports atomic modesetting for tearfree rendering.

const std = @import("std");

pub const DrmDisplay = struct {
    fd:     std.posix.fd_t,
    width:  u32,
    height: u32,
    pixels: []u32,

    pub fn open() !DrmDisplay {
        const fd = try std.posix.open("/dev/dri/card0", .{ .ACCMODE = .RDWR }, 0);
        // TODO: enumerate connectors, find active display
        // TODO: set preferred mode via drmModeSetCrtc or atomic commit
        // TODO: allocate dumb buffer, mmap
        return .{
            .fd     = fd,
            .width  = 1920,
            .height = 1080,
            .pixels = try std.heap.page_allocator.alloc(u32, 1920 * 1080),
        };
    }

    pub fn close(self: *DrmDisplay) void {
        std.posix.close(self.fd);
        std.heap.page_allocator.free(self.pixels);
    }

    pub fn clear(self: *DrmDisplay, color: u32) void {
        @memset(self.pixels, color);
    }

    pub fn flip(self: *DrmDisplay) void {
        // TODO: drmModePageFlip or atomic commit
        _ = self;
    }
};
