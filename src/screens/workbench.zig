//! Workbench screen — figura and visio exclusive.
//! Shows compiled module matrix and runtime hardware caps.

const std = @import("std");
const config  = @import("config");
const features = @import("../features.zig");

comptime {
    if (config.tier == .forma) {
        @compileError("WorkbenchScreen is not available in tier 'forma'");
    }
}

pub const WorkbenchScreen = struct {
    caps: features.HardwareCaps,

    pub fn init() WorkbenchScreen {
        return .{ .caps = features.HardwareCaps.probe() };
    }

    pub fn moduleRows() []const ModuleRow {
        return &.{
            .{ .name = "Bitmap Font",       .compiled = true,               .note = "Always present" },
            .{ .name = "TTF Font",           .compiled = config.ttf,         .note = "stb_truetype" },
            .{ .name = "Vector Render",      .compiled = config.vector,      .note = "bezier, rounded rects" },
            .{ .name = "Animations",         .compiled = config.animate,     .note = "lerp, easing" },
            .{ .name = "Alpha Composite",    .compiled = config.composite,   .note = "dirty rect tracking" },
            .{ .name = "GPU Composite",      .compiled = config.gpu,         .note = "Vulkan/OpenGL ES" },
            .{ .name = "Blur / FX",          .compiled = config.blur,        .note = "gaussian, bloom" },
            .{ .name = "Image Decode",       .compiled = config.images,      .note = "stb_image PNG/JPEG" },
            .{ .name = "Audio Visualizer",   .compiled = config.audio_viz,   .note = "waveform/spectrogram" },
            .{ .name = "Multitouch",         .compiled = config.touch,       .note = "evdev gesture" },
            .{ .name = "Node Graph",         .compiled = config.node_graph,  .note = "visio only" },
            .{ .name = "WASM Export",        .compiled = config.wasm,        .note = "visio only" },
            .{ .name = "Diffusion Preview",  .compiled = config.diffusion,   .note = "visio only" },
        };
    }
};

pub const ModuleRow = struct {
    name:     []const u8,
    compiled: bool,
    note:     []const u8,
};
