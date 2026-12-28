//! Huey: Data-oriented, single-pass UberQuad GUI toolkit in Zest / Zig.
//!
//! Thin umbrella module re-exporting statically verified Core `.zest` modules
//! alongside audited `.zig` OS/FFI/SoA substrates.

pub const core_types = @import("core_types.zest");
pub const core = @import("core.zig");
pub const events = @import("events.zig");
pub const focus = @import("focus.zig");
pub const glyph_atlas = @import("glyph_atlas.zig");
pub const renderer = @import("renderer.zig");
pub const headless = @import("headless.zig");
pub const ime = @import("ime.zest");
pub const virtual_scroll = @import("virtual_scroll.zest");
pub const reconcile = @import("reconcile.zest");
pub const async_queue = @import("async_queue.zig");
pub const tokens_core = @import("tokens_core.zest");
pub const tokens = @import("tokens.zig");
pub const theme = @import("theme.zest");
pub const animation = @import("animation.zest");
pub const c_abi = @import("c_abi.zig");
pub const declarative = @import("declarative.zig");
pub const text_edit = @import("text_edit.zest");
pub const a11y = @import("a11y.zig");
pub const image_atlas = @import("image_atlas.zest");
pub const ipc_bridge = @import("ipc_bridge.zig");
pub const touch_ergonomics = @import("touch_ergonomics.zig");
pub const wearos = @import("wearos.zig");
pub const android_platform = @import("android_platform.zig");
pub const hold_confirm = @import("hold_confirm.zest");
pub const wayland = @import("wayland.zig");
pub const overlay = @import("overlay.zig");
pub const multi_window = @import("multi_window.zest");
pub const workbench = @import("workbench.zig");

pub const widgets = struct {
    pub const text_input = @import("widgets/text_input.zig");
    pub const controls = @import("widgets/controls.zig");
    pub const primitives = @import("widgets/primitives.zest");
};
