//! features.zig — Capability matrix for all three Arcis UI tiers.
//! Updated for Arcis Phase 13: added arcis_library, arcis_terms,
//! arcis_naming, arcis_workflow, arcis_search modules.

const std = @import("std");
const config = @import("config");

pub const Tier = enum { forma, figura, visio };

pub const Module = enum {
    // forma-level
    bitmap_font, a11y, net_stats, color_depth, evdev_mouse,
    scrollback, keymap, notify, border_style, theme, clock,
    scroll_indicator, keyboard_shortcuts, profile,
    mouse_select, wrap_mode, ping,
    // figura-level
    ttf_font, vector, animate, composite, images,
    gpu, blur, audio_viz, touch, custom_theme, workbench,
    arcis_workflow, arcis_search,
    // visio-only
    node_graph, wasm, diffusion_preview, multi_window,
    arcis_library, arcis_terms, arcis_naming,
};

pub fn isAvailable(comptime tier: Tier, comptime module: Module) bool {
    return switch (tier) {
        .forma => switch (module) {
            .bitmap_font, .a11y, .net_stats, .color_depth,
            .evdev_mouse, .scrollback, .keymap, .notify,
            .border_style, .theme, .clock, .scroll_indicator,
            .keyboard_shortcuts, .profile, .mouse_select,
            .wrap_mode, .ping => true,
            else => false,
        },
        .figura => switch (module) {
            .node_graph, .wasm, .diffusion_preview, .multi_window,
            .arcis_library, .arcis_terms, .arcis_naming => false,
            else => true,
        },
        .visio => true,
    };
}

pub fn isEnabled(comptime module: Module) bool {
    return switch (module) {
        .bitmap_font        => true,
        .a11y               => config.a11y,
        .net_stats          => config.net_stats,
        .color_depth        => config.color_depth,
        .evdev_mouse        => config.evdev_mouse,
        .scrollback         => config.scrollback,
        .keymap             => true,
        .notify             => config.notify,
        .border_style       => config.border_style,
        .theme              => config.theme,
        .clock              => config.clock,
        .scroll_indicator   => config.scroll_indicator,
        .keyboard_shortcuts => config.keyboard_shortcuts,
        .profile            => config.profile,
        .mouse_select       => config.mouse_select,
        .wrap_mode          => config.wrap_mode,
        .ping               => config.ping,
        .ttf_font           => config.ttf,
        .vector             => config.vector,
        .animate            => config.animate,
        .composite          => config.composite,
        .images             => config.images,
        .gpu                => config.gpu,
        .blur               => config.blur,
        .audio_viz          => config.audio_viz,
        .touch              => config.touch,
        .custom_theme       => config.custom_theme,
        .workbench          => config.tier != .forma,
        .arcis_workflow     => config.tier != .forma,
        .arcis_search       => config.tier != .forma,
        .node_graph         => config.node_graph,
        .wasm               => config.wasm,
        .diffusion_preview  => config.diffusion,
        .multi_window       => config.multi_window,
        .arcis_library      => config.tier == .visio,
        .arcis_terms        => config.tier == .visio,
        .arcis_naming       => config.tier == .visio,
    };
}

pub const HardwareCaps = struct {
    gpu_available: bool = false,
    drm_atomic:    bool = false,
    multitouch:    bool = false,
    high_dpi:      bool = false,
    fb0_available: bool = false,
    vram_mb:       u32  = 0,

    pub fn probe() HardwareCaps {
        var caps = HardwareCaps{};
        const fb = std.fs.openFileAbsolute("/dev/fb0", .{}) catch null;
        if (fb) |f| { f.close(); caps.fb0_available = true; }
        const drm = std.fs.openFileAbsolute("/dev/dri/card0", .{}) catch null;
        if (drm) |f| { f.close(); caps.gpu_available = true; }
        return caps;
    }
};
