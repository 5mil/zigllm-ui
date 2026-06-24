//! Vector rendering primitives.
//! Bezier curves, rounded rectangles, circles.
//! Enabled by -Dvector=true. Requires figura or visio.

const std = @import("std");
const canvas = @import("../display/canvas.zig");

pub fn drawRoundedRect(
    pixels: []u32, stride: u32,
    x: i32, y: i32, w: i32, h: i32,
    radius: i32, color: u32
) void {
    // Fill center rect
    var row: i32 = y + radius;
    while (row < y + h - radius) : (row += 1) {
        var col: i32 = x;
        while (col < x + w) : (col += 1) {
            if (row >= 0 and col >= 0) {
                pixels[@intCast(row * @as(i32, @intCast(stride)) + col)] = color;
            }
        }
    }
    // TODO: rasterize corner arcs using midpoint circle algorithm
}

pub fn drawLine(
    pixels: []u32, stride: u32,
    x0: i32, y0: i32, x1: i32, y1: i32,
    color: u32
) void {
    // Bresenham line
    var x = x0; var y = y0;
    const dx: i32 = @intCast(@abs(x1 - x0));
    const dy: i32 = -@as(i32, @intCast(@abs(y1 - y0)));
    const sx: i32 = if (x0 < x1) 1 else -1;
    const sy: i32 = if (y0 < y1) 1 else -1;
    var err = dx + dy;
    while (true) {
        if (x >= 0 and y >= 0) {
            pixels[@intCast(y * @as(i32, @intCast(stride)) + x)] = color;
        }
        if (x == x1 and y == y1) break;
        const e2 = 2 * err;
        if (e2 >= dy) { err += dy; x += sx; }
        if (e2 <= dx) { err += dx; y += sy; }
    }
}
