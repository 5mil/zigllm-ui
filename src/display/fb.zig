//! Linux framebuffer display backend (/dev/fb0).
//! Used by forma as primary display path.
//! figura and visio prefer drm.zig.

const std = @import("std");

pub const FBIOGET_VSCREENINFO: u32 = 0x4600;
pub const FBIOPAN_DISPLAY:     u32 = 0x4606;

pub const VScreenInfo = extern struct {
    xres:         u32 = 0,
    yres:         u32 = 0,
    xres_virtual: u32 = 0,
    yres_virtual: u32 = 0,
    xoffset:      u32 = 0,
    yoffset:      u32 = 0,
    bits_per_pixel: u32 = 0,
    // ... remaining fb_var_screeninfo fields
    _pad: [152]u8 = [_]u8{0} ** 152,
};

pub const Framebuffer = struct {
    fd:     std.posix.fd_t,
    width:  u32,
    height: u32,
    stride: u32,
    pixels: []u32, // RGBA8888 back buffer
    mapped: []u8,  // mmap'd fb memory

    pub fn open() !Framebuffer {
        const fd = try std.posix.open("/dev/fb0", .{ .ACCMODE = .RDWR }, 0);
        errdefer std.posix.close(fd);

        var info = VScreenInfo{};
        _ = std.os.linux.ioctl(fd, FBIOGET_VSCREENINFO, @intFromPtr(&info));

        const size = info.xres * info.yres * (info.bits_per_pixel / 8);
        const mapped = try std.posix.mmap(
            null, size,
            std.posix.PROT.READ | std.posix.PROT.WRITE,
            .{ .TYPE = .SHARED }, fd, 0
        );

        const back = try std.heap.page_allocator.alloc(u32, info.xres * info.yres);

        return .{
            .fd     = fd,
            .width  = info.xres,
            .height = info.yres,
            .stride = info.xres,
            .pixels = back,
            .mapped = mapped,
        };
    }

    pub fn close(self: *Framebuffer) void {
        std.posix.munmap(self.mapped);
        std.posix.close(self.fd);
        std.heap.page_allocator.free(self.pixels);
    }

    /// Clear back buffer to color
    pub fn clear(self: *Framebuffer, color: u32) void {
        @memset(self.pixels, color);
    }

    /// Draw filled rectangle
    pub fn rect(self: *Framebuffer, x: u32, y: u32, w: u32, h: u32, color: u32) void {
        var row: u32 = y;
        while (row < y + h and row < self.height) : (row += 1) {
            var col: u32 = x;
            while (col < x + w and col < self.width) : (col += 1) {
                self.pixels[row * self.stride + col] = color;
            }
        }
    }

    /// Blit back buffer to framebuffer
    pub fn flip(self: *Framebuffer) void {
        const dst: [*]u32 = @ptrCast(@alignCast(self.mapped.ptr));
        @memcpy(dst[0..self.pixels.len], self.pixels);
    }
};
