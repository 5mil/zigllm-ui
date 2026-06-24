const std = @import("std");

pub const Tier = enum { forma, figura, visio };

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const tier = b.option(
        Tier,
        "ui",
        "UI tier: forma | figura | visio (default: forma)",
    ) orelse .forma;

    // ── Global module flags ──────────────────────────────────────────────
    // forma options
    const opt_a11y           = b.option(bool, "a11y",             "Accessibility: high contrast, glyph scaling") orelse false;
    const opt_net_stats      = b.option(bool, "net_stats",        "Live CPU/RAM/VRAM in status bar") orelse false;
    const opt_color_depth    = b.option(bool, "color_depth",      "256-color palette vs monochrome") orelse false;
    const opt_evdev_mouse    = b.option(bool, "evdev_mouse",      "Mouse cursor support (pixel crosshair)") orelse false;
    const opt_scrollback     = b.option(bool, "scrollback",       "Larger chat history scrollback buffer") orelse false;
    const opt_keymap         = b.option([]const u8, "keymap",     "Keyboard layout (default: us)") orelse "us";
    const opt_notify         = b.option(bool, "notify",           "Bottom-line event notification flash") orelse false;
    const opt_border_style   = b.option(bool, "border_style",     "CP437 box-drawing panel borders") orelse false;
    const opt_theme          = b.option(bool, "theme",            "8-color named palette from theme.conf") orelse false;
    const opt_clock          = b.option(bool, "clock",            "HH:MM clock in status bar") orelse false;
    const opt_clock_fmt      = b.option([]const u8, "clock_fmt",  "Clock format: 12 | 24 (default: 24)") orelse "24";
    const opt_scroll_ind     = b.option(bool, "scroll_indicator", "Block-char scrollbar glyph") orelse false;
    const opt_kb_shortcuts   = b.option(bool, "keyboard_shortcuts", "F1 hotkey cheatsheet overlay") orelse false;
    const opt_profile        = b.option(bool, "profile",          "tok/s micro-counter in status bar") orelse false;
    const opt_mouse_select   = b.option(bool, "mouse_select",     "Click-drag text selection (requires evdev_mouse)") orelse false;
    const opt_wrap_mode      = b.option(bool, "wrap_mode",        "Soft wrap with continuation marker") orelse false;
    const opt_ping           = b.option(bool, "ping",             "API health indicator dot in status bar") orelse false;

    // figura+ options
    const opt_ttf            = b.option(bool, "ttf",              "TTF font rendering via stb_truetype") orelse false;
    const opt_vector         = b.option(bool, "vector",           "Vector primitives: bezier, rounded rects") orelse false;
    const opt_animate        = b.option(bool, "animate",          "Easing, transitions, scroll momentum") orelse false;
    const opt_composite      = b.option(bool, "composite",        "Alpha compositing and dirty rect tracking") orelse false;
    const opt_images         = b.option(bool, "images",           "PNG/JPEG decode via stb_image") orelse false;
    const opt_gpu            = b.option(bool, "gpu",              "GPU-accelerated compositing") orelse false;
    const opt_blur           = b.option(bool, "blur",             "Gaussian blur and backdrop FX") orelse false;
    const opt_audio_viz      = b.option(bool, "audio_viz",        "Waveform/spectrogram widget") orelse false;
    const opt_touch          = b.option(bool, "touch",            "Multitouch and gesture recognizer") orelse false;
    const opt_custom_theme   = b.option(bool, "custom_theme",     "Full theme engine with token system") orelse false;

    // visio-only options
    const opt_node_graph     = b.option(bool, "node_graph",       "ComfyUI-style node canvas") orelse false;
    const opt_wasm           = b.option(bool, "wasm",             "WASM export target") orelse false;
    const opt_diffusion      = b.option(bool, "diffusion",        "Stable diffusion preview widget") orelse false;
    const opt_multi_window   = b.option(bool, "multi_window",     "Multi-window support") orelse false;
    const opt_all            = b.option(bool, "all",              "Enable all modules valid for selected tier") orelse false;

    // ── Tier validation ─────────────────────────────────────────────────
    if (tier == .forma) {
        if (opt_ttf)          std.debug.panic("Module 'ttf' requires tier 'figura' or higher", .{});
        if (opt_vector)       std.debug.panic("Module 'vector' requires tier 'figura' or higher", .{});
        if (opt_animate)      std.debug.panic("Module 'animate' requires tier 'figura' or higher", .{});
        if (opt_gpu)          std.debug.panic("Module 'gpu' requires tier 'figura' or higher", .{});
        if (opt_node_graph)   std.debug.panic("Module 'node_graph' requires tier 'visio'", .{});
        if (opt_wasm)         std.debug.panic("Module 'wasm' requires tier 'visio'", .{});
        if (opt_diffusion)    std.debug.panic("Module 'diffusion' requires tier 'visio'", .{});
        if (opt_multi_window) std.debug.panic("Module 'multi_window' requires tier 'visio'", .{});
    }
    if (tier == .figura) {
        if (opt_node_graph)   std.debug.panic("Module 'node_graph' requires tier 'visio'", .{});
        if (opt_wasm)         std.debug.panic("Module 'wasm' requires tier 'visio'", .{});
        if (opt_diffusion)    std.debug.panic("Module 'diffusion' requires tier 'visio'", .{});
        if (opt_multi_window) std.debug.panic("Module 'multi_window' requires tier 'visio'", .{});
    }

    // ── Build options passed to source ──────────────────────────────────
    const opts = b.addOptions();
    opts.addOption(Tier,        "tier",             tier);
    opts.addOption(bool,        "a11y",             opt_a11y or opt_all);
    opts.addOption(bool,        "net_stats",        opt_net_stats or opt_all);
    opts.addOption(bool,        "color_depth",      opt_color_depth or opt_all);
    opts.addOption(bool,        "evdev_mouse",      opt_evdev_mouse or opt_all);
    opts.addOption(bool,        "scrollback",       opt_scrollback or opt_all);
    opts.addOption([]const u8,  "keymap",           opt_keymap);
    opts.addOption(bool,        "notify",           opt_notify or opt_all);
    opts.addOption(bool,        "border_style",     opt_border_style or opt_all);
    opts.addOption(bool,        "theme",            opt_theme or opt_all);
    opts.addOption(bool,        "clock",            opt_clock or opt_all);
    opts.addOption([]const u8,  "clock_fmt",        opt_clock_fmt);
    opts.addOption(bool,        "scroll_indicator", opt_scroll_ind or opt_all);
    opts.addOption(bool,        "keyboard_shortcuts", opt_kb_shortcuts or opt_all);
    opts.addOption(bool,        "profile",          opt_profile or opt_all);
    opts.addOption(bool,        "mouse_select",     opt_mouse_select or opt_all);
    opts.addOption(bool,        "wrap_mode",        opt_wrap_mode or opt_all);
    opts.addOption(bool,        "ping",             opt_ping or opt_all);
    opts.addOption(bool,        "ttf",              opt_ttf or (opt_all and tier != .forma));
    opts.addOption(bool,        "vector",           opt_vector or (opt_all and tier != .forma));
    opts.addOption(bool,        "animate",          opt_animate or (opt_all and tier != .forma));
    opts.addOption(bool,        "composite",        opt_composite or (opt_all and tier != .forma));
    opts.addOption(bool,        "images",           opt_images or (opt_all and tier != .forma));
    opts.addOption(bool,        "gpu",              opt_gpu or (opt_all and tier != .forma));
    opts.addOption(bool,        "blur",             opt_blur or (opt_all and tier != .forma));
    opts.addOption(bool,        "audio_viz",        opt_audio_viz or (opt_all and tier != .forma));
    opts.addOption(bool,        "touch",            opt_touch or (opt_all and tier != .forma));
    opts.addOption(bool,        "custom_theme",     opt_custom_theme or (opt_all and tier != .forma));
    opts.addOption(bool,        "node_graph",       opt_node_graph or (opt_all and tier == .visio));
    opts.addOption(bool,        "wasm",             opt_wasm or (opt_all and tier == .visio));
    opts.addOption(bool,        "diffusion",        opt_diffusion or (opt_all and tier == .visio));
    opts.addOption(bool,        "multi_window",     opt_multi_window or (opt_all and tier == .visio));

    // ── Executable ──────────────────────────────────────────────────────
    const root = switch (tier) {
        .forma  => "src/forma/main.zig",
        .figura => "src/figura/main.zig",
        .visio  => "src/visio/main.zig",
    };

    const exe = b.addExecutable(.{
        .name       = "zigllm-ui",
        .root_source_file = b.path(root),
        .target     = target,
        .optimize   = optimize,
    });
    exe.root_module.addOptions("config", opts);
    b.installArtifact(exe);

    const run = b.addRunArtifact(exe);
    const run_step = b.step("run", "Run zigllm-ui");
    run_step.dependOn(&run.step);

    // ── Size check (forma only) ──────────────────────────────────────────
    if (tier == .forma) {
        const check = b.addSystemCommand(&.{ "sh", "-c",
            "SIZE=$(stat -c%s zig-out/bin/zigllm-ui); " ++
            "echo \"forma binary: $SIZE bytes\"; " ++
            "[ $SIZE -le 2097152 ] || (echo 'ERROR: forma exceeds 2MB limit' && exit 1)"
        });
        check.step.dependOn(b.getInstallStep());
        const size_step = b.step("check-size", "Verify forma stays under 2MB");
        size_step.dependOn(&check.step);
    }
}
