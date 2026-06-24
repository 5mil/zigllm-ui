//! TTF font rendering via stb_truetype (C header cimport).
//! Enabled by -Dttf=true. Requires figura or visio tier.
//! Falls back to bitmap font if not compiled in.

const std = @import("std");
const config = @import("config");

comptime {
    if (config.ttf and config.tier == .forma) {
        @compileError("Module 'ttf' requires tier 'figura' or higher");
    }
}

// const stb = @cImport(@cInclude("stb_truetype.h"));
// Uncomment above and add stb_truetype.h to include path in build.zig

pub const GlyphAtlas = struct {
    width:  u32,
    height: u32,
    bitmap: []u8,
    // glyph metrics, kerning table, UV coords...

    pub fn init(font_data: []const u8, size_px: f32, allocator: std.mem.Allocator) !GlyphAtlas {
        _ = font_data;
        _ = size_px;
        // TODO: stb_truetype BakeFontBitmap into atlas
        return .{
            .width  = 512,
            .height = 512,
            .bitmap = try allocator.alloc(u8, 512 * 512),
        };
    }

    pub fn deinit(self: *GlyphAtlas, allocator: std.mem.Allocator) void {
        allocator.free(self.bitmap);
    }
};
