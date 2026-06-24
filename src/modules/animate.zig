//! Animation engine — easing, lerp, frame timer.
//! Enabled by -Danimate=true. Requires figura or visio.

const std = @import("std");

pub fn lerp(a: f32, b: f32, t: f32) f32 {
    return a + (b - a) * t;
}

pub const Easing = struct {
    pub fn easeOutCubic(t: f32) f32 {
        const u = 1.0 - t;
        return 1.0 - u * u * u;
    }
    pub fn easeInOutQuad(t: f32) f32 {
        return if (t < 0.5) 2.0 * t * t else 1.0 - std.math.pow(f32, -2.0 * t + 2.0, 2.0) / 2.0;
    }
    pub fn linear(t: f32) f32 { return t; }
};

pub const Animator = struct {
    from:     f32,
    to:       f32,
    duration: f32, // seconds
    elapsed:  f32 = 0,
    easing:   *const fn(f32) f32 = &Easing.easeOutCubic,

    pub fn tick(self: *Animator, dt: f32) f32 {
        self.elapsed = @min(self.elapsed + dt, self.duration);
        const t = self.elapsed / self.duration;
        return lerp(self.from, self.to, self.easing(t));
    }

    pub fn done(self: *const Animator) bool {
        return self.elapsed >= self.duration;
    }
};
