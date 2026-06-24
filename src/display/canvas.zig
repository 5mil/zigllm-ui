//! Shared pixel canvas primitives.
//! Works over any pixel buffer (fb or DRM).

const std = @import("std");

pub const Color = struct {
    r: u8, g: u8, b: u8, a: u8 = 255,

    pub fn toU32(self: Color) u32 {
        return (@as(u32, self.a) << 24) |
               (@as(u32, self.r) << 16) |
               (@as(u32, self.g) <<  8) |
               @as(u32, self.b);
    }

    pub const black   = Color{ .r=0,   .g=0,   .b=0   };
    pub const white   = Color{ .r=255, .g=255, .b=255 };
    pub const accent  = Color{ .r=100, .g=180, .b=255 };
    pub const surface = Color{ .r=24,  .g=24,  .b=32  };
    pub const ok      = Color{ .r=80,  .g=200, .b=120 };
    pub const warn    = Color{ .r=255, .g=200, .b=50  };
    pub const err     = Color{ .r=220, .g=60,  .b=60  };
    pub const dim     = Color{ .r=120, .g=120, .b=140 };
};

pub fn alphaBlend(dst: u32, src: u32) u32 {
    const sa: u32 = (src >> 24) & 0xFF;
    if (sa == 255) return src;
    if (sa == 0)   return dst;
    const inv = 255 - sa;
    const dr: u32 = (dst >> 16) & 0xFF;
    const dg: u32 = (dst >>  8) & 0xFF;
    const db: u32 =  dst        & 0xFF;
    const sr: u32 = (src >> 16) & 0xFF;
    const sg: u32 = (src >>  8) & 0xFF;
    const sb: u32 =  src        & 0xFF;
    return (255 << 24) |
           (((sr * sa + dr * inv) / 255) << 16) |
           (((sg * sa + dg * inv) / 255) <<  8) |
            ((sb * sa + db * inv) / 255);
}
