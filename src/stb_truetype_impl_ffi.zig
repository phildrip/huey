// Auto-isolated non-Zest FFI/C-ABI substrate module.
const std = @import("std");
const _zest_core = @import("stb_truetype_impl.zest");
const stbtt_uint8 = _zest_core.stbtt_uint8;
const stbtt_int8 = _zest_core.stbtt_int8;
const stbtt_uint16 = _zest_core.stbtt_uint16;
const stbtt_int16 = _zest_core.stbtt_int16;
const stbtt_uint32 = _zest_core.stbtt_uint32;
const stbtt_int32 = _zest_core.stbtt_int32;
const stbtt_bakedchar = _zest_core.stbtt_bakedchar;
const stbtt_aligned_quad = _zest_core.stbtt_aligned_quad;
const stbtt_packedchar = _zest_core.stbtt_packedchar;
const stbtt_kerningentry = _zest_core.stbtt_kerningentry;
const STBTT_vmove = _zest_core.STBTT_vmove;
const STBTT_vline = _zest_core.STBTT_vline;
const STBTT_vcurve = _zest_core.STBTT_vcurve;
const STBTT_vcubic = _zest_core.STBTT_vcubic;
const stbtt_vertex = _zest_core.stbtt_vertex;
const STBTT_PLATFORM_ID_UNICODE = _zest_core.STBTT_PLATFORM_ID_UNICODE;
const STBTT_PLATFORM_ID_MAC = _zest_core.STBTT_PLATFORM_ID_MAC;
const STBTT_PLATFORM_ID_MICROSOFT = _zest_core.STBTT_PLATFORM_ID_MICROSOFT;
const STBTT_MS_EID_SYMBOL = _zest_core.STBTT_MS_EID_SYMBOL;
const STBTT_MS_EID_UNICODE_BMP = _zest_core.STBTT_MS_EID_UNICODE_BMP;
const STBTT_MS_EID_UNICODE_FULL = _zest_core.STBTT_MS_EID_UNICODE_FULL;
const STBTT_MS_LANG_ENGLISH = _zest_core.STBTT_MS_LANG_ENGLISH;
const STBTT_MAC_LANG_ENGLISH = _zest_core.STBTT_MAC_LANG_ENGLISH;
const stbtt_setvertex = _zest_core.stbtt_setvertex;
const stbtt__hheap_chunk = _zest_core.stbtt__hheap_chunk;
const stbtt__hheap = _zest_core.stbtt__hheap;
const stbtt__edge = _zest_core.stbtt__edge;
const stbtt__active_edge = _zest_core.stbtt__active_edge;
const stbtt__position_trapezoid_area = _zest_core.stbtt__position_trapezoid_area;
const stbtt__sized_triangle_area = _zest_core.stbtt__sized_triangle_area;
const stbtt__point = _zest_core.stbtt__point;
const stbrp_coord = _zest_core.stbrp_coord;
const stbrp_context = _zest_core.stbrp_context;
const stbrp_node = _zest_core.stbrp_node;
const stbrp_rect = _zest_core.stbrp_rect;
const stbrp_init_target = _zest_core.stbrp_init_target;
const stbtt__oversample_shift = _zest_core.stbtt__oversample_shift;
const stbtt__equal = _zest_core.stbtt__equal;
const stbtt__solve_cubic = _zest_core.stbtt__solve_cubic;

fn zestHasCustomZeroArgInit(comptime _ZestT: type) bool {
    @setEvalBranchQuota(10000);
    return switch (@typeInfo(_ZestT)) {
        .@"struct" => |_z_si| blk: {
            if (@hasDecl(_ZestT, "empty") and @TypeOf(_ZestT.empty) == _ZestT) break :blk false;
            if (@hasDecl(_ZestT, "init")) {
                const _z_fn_info = @typeInfo(@TypeOf(_ZestT.init));
                if (_z_fn_info == .@"fn" and _z_fn_info.@"fn".param_types.len == 0) {
                    const _z_ret = _z_fn_info.@"fn".return_type orelse void;
                    if (_z_ret == _ZestT) break :blk true;
                }
            }
            inline for (_z_si.field_types, _z_si.field_attrs) |_ZestFT, _z_fattrs| {
                if (!_z_fattrs.@"comptime" and zestHasCustomZeroArgInit(_ZestFT)) break :blk true;
            }
            break :blk false;
        },
        .@"union" => |_z_ui| if (_z_ui.field_names.len > 0) zestHasCustomZeroArgInit(_z_ui.field_types[0]) else false,
        .array => |_z_ai| zestHasCustomZeroArgInit(_z_ai.child),
        else => false,
    };
}

fn zestDefaultFields(comptime _ZestT: type) _ZestT {
    @setEvalBranchQuota(10000);
    if (comptime @hasDecl(_ZestT, "__zest_is_interface")) return undefined;
    if (comptime @hasDecl(_ZestT, "__zest_is_cell")) return _ZestT.init(zestDefaultInit(_ZestT.Child));
    const _z_si = @typeInfo(_ZestT).@"struct";
    if (_z_si.field_names.len == 0) return .{};
    var _z_val: _ZestT = undefined;
    inline for (_z_si.field_names, _z_si.field_types, _z_si.field_attrs) |_z_fname, _ZestFT, _z_fattrs| {
        if (comptime _z_fattrs.@"comptime") continue;
        if (comptime _z_fattrs.defaultValue(_ZestFT)) |_z_dv| {
            @field(_z_val, _z_fname) = _z_dv;
        } else {
            @field(_z_val, _z_fname) = zestDefaultInit(_ZestFT);
        }
    }
    return _z_val;
}

fn zestIsValueType(comptime _ZestT: type) bool {
    @setEvalBranchQuota(10000);
    return switch (@typeInfo(_ZestT)) {
        .int, .float, .bool, .@"enum", .void, .comptime_int, .comptime_float, .null => true,
        .pointer => false,
        // Optional values (including `?*T`, `?[*]T`, `?[]const T`) always
        // default-initialize cleanly to `null` at comptime without fabricating
        // raw pointers, so external C++ structs with optional pointer fields
        // can safely default-construct in module-level globals.
        .optional => true,
        .array => |_z_ai| zestIsValueType(_z_ai.child),
        .vector => |_z_vi| zestIsValueType(_z_vi.child),
        .@"struct" => |_z_si| blk: {
            inline for (_z_si.field_types, _z_si.field_attrs) |_ZestFT, _z_fa| {
                if (!_z_fa.@"comptime" and !zestIsValueType(_ZestFT)) break :blk false;
            }
            break :blk true;
        },
        .@"union" => |_z_ui| blk: {
            inline for (_z_ui.field_types) |_ZestFT| {
                if (!zestIsValueType(_ZestFT)) break :blk false;
            }
            break :blk true;
        },
        else => false,
    };
}

fn zestDefaultInit(comptime _ZestT: type) _ZestT {
    @setEvalBranchQuota(100000);
    switch (@typeInfo(_ZestT)) {
        .@"struct" => |_z_si| {
            if (comptime @hasDecl(_ZestT, "__zest_is_cell")) return _ZestT.init(zestDefaultInit(_ZestT.Child));
            if (@hasDecl(_ZestT, "empty") and @TypeOf(_ZestT.empty) == _ZestT) {
                const _z_all_default = comptime blk_d: {
                    for (_z_si.field_types, _z_si.field_attrs) |_z_ft, _z_fa| {
                        if (!_z_fa.@"comptime" and _z_fa.defaultValue(_z_ft) == null) break :blk_d false;
                    }
                    break :blk_d true;
                };
                if (comptime _z_all_default) return .{};
                return _ZestT.empty;
            }
            if (@hasDecl(_ZestT, "init")) {
                const _z_fn_info = @typeInfo(@TypeOf(_ZestT.init));
                if (_z_fn_info == .@"fn" and _z_fn_info.@"fn".param_types.len == 0) {
                    const _z_ret = _z_fn_info.@"fn".return_type orelse void;
                    if (_z_ret == _ZestT) return _ZestT.init();
                }
            }
            return zestDefaultFields(_ZestT);
        },
        .array => |_z_ai| {
            if (_z_ai.len == 0) return .{};
            if (_z_ai.sentinel() != null) return std.mem.zeroes(_ZestT);
            const _z_child_is_owner = comptime (@hasDecl(std, "zest") and std.zest.typeRequiresOwnedDeinit(_z_ai.child));
            if (comptime _z_child_is_owner and _z_ai.len <= 64) {
                var _z_a: _ZestT = undefined;
                inline for (0.._z_ai.len) |_z_idx| _z_a[_z_idx] = zestDefaultInit(_z_ai.child);
                return _z_a;
            }
            if (comptime _z_child_is_owner or zestHasCustomZeroArgInit(_z_ai.child)) {
                var _z_a: _ZestT = undefined;
                for (&_z_a) |*_z_e| _z_e.* = zestDefaultInit(_z_ai.child);
                return _z_a;
            }
            return @splat(zestDefaultInit(_z_ai.child));
        },
        .vector => |_z_vi| return @splat(zestDefaultInit(_z_vi.child)),
        .@"enum" => |_z_ei| return if (_z_ei.field_values.len > 0) @fromBackingInt(@intCast(_z_ei.field_values[0])) else if (_z_ei.mode == .nonexhaustive) @fromBackingInt(@intCast(0)) else undefined,
        .@"union" => |_z_ui| return if (_z_ui.field_names.len > 0)
            @unionInit(_ZestT, _z_ui.field_names[0], zestDefaultInit(_z_ui.field_types[0]))
        else
            undefined,
        .int => return 0,
        .float => return 0.0,
        .bool => return false,
        .optional => return null,
        .pointer => |_z_pi| {
            if (_z_pi.size == .slice) {
                if (_z_pi.sentinel()) |_z_s_val| {
                    if (_z_pi.attrs.@"const") {
                        const _z_empty_s: [0:_z_s_val]_z_pi.child = .{};
                        return &_z_empty_s;
                    }
                    return undefined;
                }
                return &.{};
            }
            return undefined;
        },
        else => return undefined,
    }
}

fn zestBoxInit(comptime _ZestT: type, _zest_val: _ZestT) std.zest.Box(_ZestT) {
    var _z_val = _zest_val;
    return std.zest.Box(_ZestT).init(std.heap.c_allocator, _z_val) catch {
        std.zest.deinitOwned(_ZestT, &_z_val, std.heap.c_allocator);
        @panic("OOM");
    };
}

/// Allocates a polymorphic 16-byte `std.zest.Box(_ZestI)` directly from a
/// concrete value `_zest_val` implementing `_ZestI`, freeing `_zest_val` on OOM.
fn zestBoxInitIface(comptime _ZestI: type, _zest_val: anytype) std.zest.Box(_ZestI) {
    var _z_val = _zest_val;
    return std.zest.Box(_ZestI).init(std.heap.c_allocator, _z_val) catch {
        std.zest.deinitOwned(@TypeOf(_z_val), &_z_val, std.heap.c_allocator);
        @panic("OOM");
    };
}

/// Checks whether an optional `Box`/`OwnedSlice` slot is non-null without
/// copying the affine owner (`use_after_move`) or taking a mutable borrow
/// (`const_interior_mut`), working seamlessly on both `*?Box(T)` and `*const ?Box(T)`.
fn zestBoxHas(_zest_b: anytype) bool {
    if (comptime @typeInfo(@TypeOf(_zest_b.*)) != .optional) return true;
    const _z_cp: *const @TypeOf(_zest_b.*) = _zest_b;
    if (_z_cp.*) |*_z_p| {
        _ = _z_p;
        return true;
    }
    return false;
}

/// Recursively constructs an empty/zero value of `_ZestT` without invoking
/// user-defined `init()` constructors (safe for comptime dynamic-global fallback
/// and moved-from `std.zest.replace` resets).
fn zestEmptyValue(comptime _ZestT: type) _ZestT {
    switch (@typeInfo(_ZestT)) {
        .@"struct" => |_z_si| {
            if (comptime @hasDecl(_ZestT, "__zest_is_interface")) return undefined;
            if (comptime @hasDecl(_ZestT, "__zest_is_cell")) return _ZestT.init(zestEmptyValue(_ZestT.Child));
            if (@hasDecl(_ZestT, "empty") and @TypeOf(_ZestT.empty) == _ZestT) return _ZestT.empty;
            if (_z_si.field_names.len == 0) return .{};
            var _z_val: _ZestT = undefined;
            inline for (_z_si.field_names, _z_si.field_types, _z_si.field_attrs) |_z_fname, _ZestFT, _z_fattrs| {
                if (comptime _z_fattrs.@"comptime") continue;
                @field(_z_val, _z_fname) = zestEmptyValue(_ZestFT);
            }
            return _z_val;
        },
        .array => |_z_ai| {
            if (_z_ai.len == 0) return .{};
            if (_z_ai.sentinel() != null) return std.mem.zeroes(_ZestT);
            const _z_child_is_owner = comptime (@hasDecl(std, "zest") and std.zest.typeRequiresOwnedDeinit(_z_ai.child));
            if (comptime _z_child_is_owner and _z_ai.len <= 64) {
                var _z_a: _ZestT = undefined;
                inline for (0.._z_ai.len) |_z_idx| _z_a[_z_idx] = zestEmptyValue(_z_ai.child);
                return _z_a;
            }
            if (comptime _z_child_is_owner) {
                var _z_a: _ZestT = undefined;
                for (&_z_a) |*_z_e| _z_e.* = zestEmptyValue(_z_ai.child);
                return _z_a;
            }
            return @splat(zestEmptyValue(_z_ai.child));
        },
        .vector => |_z_vi| return @splat(zestEmptyValue(_z_vi.child)),
        .@"enum" => |_z_ei| return if (_z_ei.field_values.len > 0) @fromBackingInt(@intCast(_z_ei.field_values[0])) else if (_z_ei.mode == .nonexhaustive) @fromBackingInt(@intCast(0)) else undefined,
        .@"union" => |_z_ui| return if (_z_ui.field_names.len > 0)
            @unionInit(_ZestT, _z_ui.field_names[0], zestEmptyValue(_z_ui.field_types[0]))
        else
            undefined,
        .int => return 0,
        .float => return 0.0,
        .bool => return false,
        .optional => return null,
        .pointer => |_z_pi| {
            if (_z_pi.size == .slice) {
                if (_z_pi.sentinel()) |_z_s_val| {
                    if (_z_pi.attrs.@"const") {
                        const _z_empty_s: [0:_z_s_val]_z_pi.child = .{};
                        return &_z_empty_s;
                    }
                    return undefined;
                }
                return &.{};
            }
            return undefined;
        },
        else => return undefined,
    }
}

fn zestBoxGet(_zest_b: anytype) ?*const @typeInfo(@TypeOf(_zest_b.*)).optional.child.Child {
    if (zestBoxHas(_zest_b)) return _zest_b.*.?.get();
    return null;
}

fn zestBoxGetMut(_zest_b: anytype) ?*@typeInfo(@TypeOf(_zest_b.*)).optional.child.Child {
    if (zestBoxHas(_zest_b)) return _zest_b.*.?.getMut();
    return null;
}

/// Borrows `?Iface` from a polymorphic `?std.zest.Box(Iface)` slot (C++ `uptr.get()`).
fn zestBoxView(_zest_b: anytype) ?@typeInfo(@TypeOf(_zest_b.*)).optional.child.Child {
    if (_zest_b.*) |*_z_p| return _z_p.view();
    return null;
}

/// Borrows read-only `?Iface.Const` from a polymorphic `?std.zest.Box(Iface)` slot
/// (works through `*const ?std.zest.Box(Iface)` even when `Iface` is mutable).
fn zestBoxViewConst(_zest_b: anytype) ?@typeInfo(@TypeOf(_zest_b.*)).optional.child.Child.Const {
    const _z_cp: *const @TypeOf(_zest_b.*) = _zest_b;
    if (_z_cp.*) |*_z_p| return _z_p.viewConst();
    return null;
}

/// Allocates a single-block concrete `std.zest.Rc(_ZestT)` from `_zest_val`,
/// destroying `_zest_val` on OOM so affine `Owner` payloads never leak.
fn zestRcInit(comptime _ZestT: type, _zest_val: _ZestT) std.zest.Rc(_ZestT) {
    var _z_val = _zest_val;
    return std.zest.Rc(_ZestT).init(std.heap.c_allocator, _z_val) catch {
        std.zest.deinitOwned(_ZestT, &_z_val, std.heap.c_allocator);
        @panic("OOM");
    };
}

/// Allocates a single-block `std.zest.Rc(Concrete)` and converts it zero-copy
/// into a 16-byte `std.zest.Rc(_ZestI)` via `fromRc`, freeing `_zest_val` on OOM.
fn zestRcInitIface(comptime _ZestI: type, _zest_val: anytype) std.zest.Rc(_ZestI) {
    var _z_val = _zest_val;
    const _z_rc = std.zest.Rc(@TypeOf(_z_val)).init(std.heap.c_allocator, _z_val) catch {
        std.zest.deinitOwned(@TypeOf(_z_val), &_z_val, std.heap.c_allocator);
        @panic("OOM");
    };
    return std.zest.Rc(_ZestI).fromRc(_z_rc);
}

/// Clones an optional `?std.zest.Rc(T)` slot without moving the source handle.
fn zestRcClone(_zest_r: anytype) @TypeOf(_zest_r.*) {
    const _z_cp: *const @TypeOf(_zest_r.*) = _zest_r;
    if (_z_cp.*) |*_z_p| return _z_p.clone();
    return null;
}

/// Borrows `?*const T` from a concrete `?std.zest.Rc(T)` slot (works through
/// `*const ?std.zest.Rc(T)` and when `strongCount() > 1`).
fn zestRcGet(_zest_r: anytype) ?*const @typeInfo(@TypeOf(_zest_r.*)).optional.child.Child {
    const _z_cp: *const @TypeOf(_zest_r.*) = _zest_r;
    if (_z_cp.*) |*_z_p| return _z_p.get();
    return null;
}

/// Borrows `?*T` exclusively (`strong == 1`) from a concrete `?std.zest.Rc(T)` slot.
fn zestRcGetMut(_zest_r: anytype) ?*@typeInfo(@TypeOf(_zest_r.*)).optional.child.Child {
    if (_zest_r.*) |*_z_p| return _z_p.getMut();
    return null;
}

/// Borrows `?Iface` from a read-only `?std.zest.Rc(Iface)` slot (C++ `rptr.Get()`).
fn zestRcView(_zest_r: anytype) ?@typeInfo(@TypeOf(_zest_r.*)).optional.child.Child {
    const _z_cp: *const @TypeOf(_zest_r.*) = _zest_r;
    if (_z_cp.*) |*_z_p| return _z_p.view();
    return null;
}

/// Borrows `?Iface` exclusively (`strong == 1`) from a mutable `?std.zest.Rc(Iface)` slot.
fn zestRcViewMut(_zest_r: anytype) ?@typeInfo(@TypeOf(_zest_r.*)).optional.child.Child {
    if (_zest_r.*) |*_z_p| return _z_p.viewMut();
    return null;
}

/// Borrows read-only `?Iface.Const` from an `?std.zest.Rc(Iface)` slot
/// (works through `*const ?std.zest.Rc(Iface)` even when `strongCount() > 1` or `Iface` is mutable).
fn zestRcViewConst(_zest_r: anytype) ?@typeInfo(@TypeOf(_zest_r.*)).optional.child.Child.Const {
    const _z_cp: *const @TypeOf(_zest_r.*) = _zest_r;
    if (_z_cp.*) |*_z_p| return _z_p.viewConst();
    return null;
}

/// Compares two optional `?std.zest.Rc(...)` slots (same-type or cross-interface
/// `Rc(Sub) == Rc(Super)`) by underlying object identity without moving either handle.
fn zestRcEql(_zest_a: anytype, _zest_b: anytype) bool {
    const _z_ca: *const @TypeOf(_zest_a.*) = _zest_a;
    const _z_cb: *const @TypeOf(_zest_b.*) = _zest_b;
    const _z_ia: u64 = if (_z_ca.*) |*_z_pa| _z_pa.identity().raw else 0;
    const _z_ib: u64 = if (_z_cb.*) |*_z_pb| _z_pb.identity().raw else 0;
    return _z_ia == _z_ib;
}

/// Extracts the raw object identity (`u64`, `0` when null) of an optional
/// `?std.zest.Rc(...)` slot for mixed `Rc == raw_ptr` / `Rc == ?Iface` comparisons.
fn zestRcIdRaw(_zest_r: anytype) u64 {
    const _z_cr: *const @TypeOf(_zest_r.*) = _zest_r;
    return if (_z_cr.*) |*_z_p| _z_p.identity().raw else 0;
}

/// Returns the strong reference count of an optional `?std.zest.Rc(...)` slot
/// as `isize` (matching Winnow's C++ `std::shared_ptr::use_count()` -> `long`, `0` when null).
fn zestRcStrongCount(_zest_r: anytype) isize {
    const _z_cr: *const @TypeOf(_zest_r.*) = _zest_r;
    return if (_z_cr.*) |*_z_p| @intCast(_z_p.strongCount()) else 0;
}

/// Downgrades an optional `?std.zest.Rc(T)` slot into a non-owning `?std.zest.Weak(T)`
/// without moving the strong handle (`null` when empty).
fn zestRcDowngrade(_zest_r: anytype) ?std.zest.Weak(@typeInfo(@TypeOf(_zest_r.*)).optional.child.Child) {
    const _z_cr: *const @TypeOf(_zest_r.*) = _zest_r;
    if (_z_cr.*) |*_z_p| return _z_p.downgrade();
    return null;
}

/// Attempts to upgrade an optional `?std.zest.Weak(T)` slot into a strong `?std.zest.Rc(T)`
/// (C++ `std::weak_ptr::lock()`), returning `null` if empty or expired.
fn zestWeakUpgrade(_zest_w: anytype) ?std.zest.Rc(@typeInfo(@TypeOf(_zest_w.*)).optional.child.Child) {
    const _z_cw: *const @TypeOf(_zest_w.*) = _zest_w;
    if (_z_cw.*) |*_z_p| return _z_p.upgrade();
    return null;
}

/// Clones an optional `?std.zest.Weak(T)` slot without moving the source handle.
fn zestWeakClone(_zest_w: anytype) @TypeOf(_zest_w.*) {
    const _z_cw: *const @TypeOf(_zest_w.*) = _zest_w;
    if (_z_cw.*) |*_z_p| return _z_p.clone();
    return null;
}

/// Returns `true` iff an optional `?std.zest.Weak(T)` slot is non-null and its
/// referenced object still has at least one strong `Rc` (`!w.expired()`).
fn zestWeakAlive(_zest_w: anytype) bool {
    const _z_cw: *const @TypeOf(_zest_w.*) = _zest_w;
    if (_z_cw.*) |*_z_p| return _z_p.isAlive();
    return false;
}

/// Returns the strong reference count of an optional `?std.zest.Weak(...)` slot
/// as `isize` (matching Winnow's C++ `std::weak_ptr::use_count()` -> `long`, `0` when empty/expired).
fn zestWeakStrongCount(_zest_w: anytype) isize {
    const _z_cw: *const @TypeOf(_zest_w.*) = _zest_w;
    return if (_z_cw.*) |*_z_p| @intCast(_z_p.strongCount()) else 0;
}

fn zestOwnedSliceOpt(_zest_b: anytype) ?@TypeOf(_zest_b.*.?.slice()) {
    if (zestBoxHas(_zest_b)) return _zest_b.*.?.slice();
    return null;
}

fn zestOwnedConstSliceOpt(_zest_b: anytype) ?@TypeOf(_zest_b.*.?.constSlice()) {
    if (zestBoxHas(_zest_b)) return _zest_b.*.?.constSlice();
    return null;
}

fn zestResetOwned(_zest_opt: anytype) void {
    if (std.zest.replace(_zest_opt, null)) |_zc_old| {
        var _zc_v = _zc_old;
        _zc_v.deinit(std.heap.c_allocator);
    }
}

fn zestBoxEql(comptime _ZestT: type, _zest_a: *const _ZestT, _zest_b: *const _ZestT) bool {
    const _ZestChild = @typeInfo(_ZestT).optional.child.Child;
    const _z_pa: ?*const _ZestChild = if (zestBoxHas(_zest_a)) _zest_a.*.?.get() else null;
    const _z_pb: ?*const _ZestChild = if (zestBoxHas(_zest_b)) _zest_b.*.?.get() else null;
    return _z_pa == _z_pb;
}

fn zestOwnedSliceEql(comptime _ZestT: type, _zest_a: *const _ZestT, _zest_b: *const _ZestT) bool {
    const _z_sa = _zest_a.constSlice();
    const _z_sb = _zest_b.constSlice();
    if (_z_sa.len == 0 and _z_sb.len == 0) return true;
    if (_z_sa.len != _z_sb.len) return false;
    return &_z_sa[0] == &_z_sb[0];
}

fn zestMakeOwnedSlice(comptime _ZestT: type, _zest_len: usize) std.zest.OwnedSlice(_ZestT) {
    if (comptime std.zest.typeRequiresOwnedDeinit(_ZestT)) {
        if (comptime @typeInfo(_ZestT) == .optional) {
            return std.zest.OwnedSlice(_ZestT).init(std.heap.c_allocator, _zest_len) catch @panic("OOM");
        }
        var _z_tmp: std.ArrayListUnmanaged(_ZestT) = .empty;
        defer std.zest.deinitOwnedList(&_z_tmp, std.heap.c_allocator);
        for (0.._zest_len) |_| {
            zestListAppend(&_z_tmp, zestDefaultInit(_ZestT));
        }
        return std.zest.OwnedSlice(_ZestT).fromArrayList(std.heap.c_allocator, &_z_tmp) catch @panic("OOM");
    }
    var _z_os = std.zest.OwnedSlice(_ZestT).init(std.heap.c_allocator, _zest_len) catch @panic("OOM");
    for (_z_os.slice()) |*_z_e| _z_e.* = zestDefaultInit(_ZestT);
    return _z_os;
}

fn zestListAppend(_zest_list: anytype, _zest_item: @typeInfo(@TypeOf(_zest_list.items)).pointer.child) void {
    const _ZestElem = @typeInfo(@TypeOf(_zest_list.items)).pointer.child;
    var _z_val = _zest_item;
    _zest_list.append(std.heap.c_allocator, _z_val) catch {
        std.zest.deinitOwned(_ZestElem, &_z_val, std.heap.c_allocator);
        @panic("OOM");
    };
}

fn zestCanMemZero(comptime _ZestT: type) bool {
    @setEvalBranchQuota(10000);
    if (@hasDecl(std, "zest") and std.zest.typeRequiresOwnedDeinit(_ZestT)) return false;
    return switch (@typeInfo(_ZestT)) {
        .int, .float, .bool, .optional => true,
        .@"enum" => |_z_ei| blk_e: {
            if (_z_ei.mode == .nonexhaustive) break :blk_e true;
            inline for (_z_ei.field_values) |_z_v| {
                if (_z_v == 0) break :blk_e true;
            }
            break :blk_e false;
        },
        .array => |_z_ai| zestCanMemZero(_z_ai.child),
        .vector => |_z_vi| zestCanMemZero(_z_vi.child),
        .@"struct" => |_z_si| blk_s: {
            inline for (_z_si.field_types, _z_si.field_attrs) |_ZestFT, _z_fattrs| {
                if (!_z_fattrs.@"comptime" and !zestCanMemZero(_ZestFT)) break :blk_s false;
            }
            break :blk_s true;
        },
        else => false,
    };
}

fn zestZeroValue(comptime _ZestT: type) _ZestT {
    @setEvalBranchQuota(10000);
    return switch (@typeInfo(_ZestT)) {
        .int => 0,
        .float => 0.0,
        .bool => false,
        .optional => null,
        .@"enum" => @fromBackingInt(@intCast(0)),
        .vector => |_z_vi| @splat(zestZeroValue(_z_vi.child)),
        .array => |_z_ai| if (_z_ai.len == 0) .{} else @splat(zestZeroValue(_z_ai.child)),
        .@"struct" => |_z_si| blk_s: {
            if (comptime @hasDecl(_ZestT, "__zest_is_cell")) break :blk_s _ZestT.init(zestZeroValue(_ZestT.Child));
            if (_z_si.field_names.len == 0) break :blk_s .{};
            var _z_val: _ZestT = undefined;
            inline for (_z_si.field_names, _z_si.field_types, _z_si.field_attrs) |_z_fname, _ZestFT, _z_fattrs| {
                if (comptime _z_fattrs.@"comptime") continue;
                @field(_z_val, _z_fname) = zestZeroValue(_ZestFT);
            }
            break :blk_s _z_val;
        },
        else => unreachable,
    };
}

fn zestCloneElem(comptime _ZestT: type, _zest_src: anytype) _ZestT {
    if (comptime !(@hasDecl(std, "zest") and std.zest.typeRequiresOwnedDeinit(_ZestT))) {
        return _zest_src.*;
    }
    switch (@typeInfo(_ZestT)) {
        .optional => |_z_oi| return if (_zest_src.*) |*_z_v| zestCloneElem(_z_oi.child, _z_v) else null,
        .error_union => |_z_eu| return if (_zest_src.*) |*_z_v| zestCloneElem(_z_eu.payload, _z_v) else |_z_err| _z_err,
        .array => |_z_ai| {
            var _z_out: _ZestT = undefined;
            if (comptime _z_ai.len <= 64) {
                inline for (0.._z_ai.len) |_z_i| {
                    _z_out[_z_i] = if (comptime std.zest.typeRequiresOwnedDeinit(_z_ai.child)) zestCloneElem(_z_ai.child, &_zest_src[_z_i]) else _zest_src[_z_i];
                }
            } else {
                for (0.._z_ai.len) |_z_i| {
                    _z_out[_z_i] = if (comptime std.zest.typeRequiresOwnedDeinit(_z_ai.child)) zestCloneElem(_z_ai.child, &_zest_src[_z_i]) else _zest_src[_z_i];
                }
            }
            return _z_out;
        },
        .@"struct" => |_z_si| {
            if (comptime @hasDecl(_ZestT, "Child") and @TypeOf(_ZestT.Child) == type) {
                if (comptime _ZestT == std.zest.Rc(_ZestT.Child)) {
                    return _zest_src.clone();
                }
                if (comptime _ZestT == std.zest.Weak(_ZestT.Child)) {
                    return _zest_src.clone();
                }
                if (comptime _ZestT == std.zest.Box(_ZestT.Child)) {
                    if (comptime @hasDecl(_ZestT.Child, "__zest_is_interface")) {
                        @compileError("zestCloneElem: cannot clone polymorphic std.zest.Box(interface)");
                    }
                    const _z_val = if (comptime std.zest.typeRequiresOwnedDeinit(_ZestT.Child))
                        zestCloneElem(_ZestT.Child, _zest_src.get())
                    else
                        _zest_src.get().*;
                    return zestBoxInit(_ZestT.Child, _z_val);
                }
                if (comptime _ZestT == std.zest.OwnedSlice(_ZestT.Child)) {
                    const _ZestE = _ZestT.Child;
                    const _z_sl = _zest_src.constSlice();
                    if (comptime std.zest.typeRequiresOwnedDeinit(_ZestE)) {
                        var _z_tmp: std.ArrayListUnmanaged(_ZestE) = .empty;
                        defer std.zest.deinitOwnedList(&_z_tmp, std.heap.c_allocator);
                        for (_z_sl) |*_z_e| zestListAppend(&_z_tmp, zestCloneElem(_ZestE, _z_e));
                        return std.zest.OwnedSlice(_ZestE).fromArrayList(std.heap.c_allocator, &_z_tmp) catch @panic("OOM");
                    }
                    return std.zest.OwnedSlice(_ZestE).dupe(std.heap.c_allocator, _z_sl) catch @panic("OOM");
                }
            }
            if (comptime @hasField(_ZestT, "items") and @hasField(_ZestT, "capacity") and @hasDecl(_ZestT, "appendSlice")) {
                const _ZestE = @typeInfo(@TypeOf(_zest_src.items)).pointer.child;
                var _z_out: _ZestT = .empty;
                if (comptime std.zest.typeRequiresOwnedDeinit(_ZestE)) {
                    for (_zest_src.items) |*_z_e| zestListAppend(&_z_out, zestCloneElem(_ZestE, _z_e));
                } else {
                    _z_out.appendSlice(std.heap.c_allocator, _zest_src.items) catch @panic("OOM");
                }
                return _z_out;
            }
            if (comptime @hasDecl(_ZestT, "iterator") and @hasDecl(_ZestT, "put") and @hasDecl(_ZestT, "deinit") and @hasDecl(_ZestT, "KV")) {
                const _ZestK = @FieldType(_ZestT.KV, "key");
                const _ZestV = @FieldType(_ZestT.KV, "value");
                if (comptime _ZestK != []const u8 and !std.zest.typeRequiresOwnedDeinit(_ZestK) and !std.zest.typeRequiresOwnedDeinit(_ZestV) and @hasDecl(_ZestT, "clone")) {
                    return _zest_src.clone(std.heap.c_allocator) catch @panic("OOM");
                }
                var _z_out: _ZestT = .empty;
                if (comptime @hasDecl(_ZestT, "keys") and @hasDecl(_ZestT, "values")) {
                    // Sequential `keys()[i]` then `values()[i]` avoids both
                    // simultaneous borrow `alias_conflict` and `*Iterator` View structs.
                    const _z_n = _zest_src.count();
                    for (0.._z_n) |_z_i| {
                        const _z_k = if (comptime _ZestK == []const u8)
                            @compileError("zestCloneElem: slice-keyed maps are not supported in Core Zest")
                        else if (comptime std.zest.typeRequiresOwnedDeinit(_ZestK))
                            zestCloneElem(_ZestK, &_zest_src.keys()[_z_i])
                        else
                            _zest_src.keys()[_z_i];
                        const _z_v = if (comptime std.zest.typeRequiresOwnedDeinit(_ZestV))
                            zestCloneElem(_ZestV, &_zest_src.values()[_z_i])
                        else
                            _zest_src.values()[_z_i];
                        _z_out.putNoClobber(std.heap.c_allocator, _z_k, _z_v) catch {
                            if (comptime std.zest.typeRequiresOwnedDeinit(_ZestK)) {
                                var _z_kk = _z_k;
                                std.zest.deinitOwned(_ZestK, &_z_kk, std.heap.c_allocator);
                            }
                            if (comptime std.zest.typeRequiresOwnedDeinit(_ZestV)) {
                                var _z_vv = _z_v;
                                std.zest.deinitOwned(_ZestV, &_z_vv, std.heap.c_allocator);
                            }
                            std.zest.deinitOwnedMap(&_z_out, std.heap.c_allocator);
                            @panic("OOM");
                        };
                    }
                    return _z_out;
                }
                var _z_it = _zest_src.iterator();
                while (_z_it.next()) |_z_entry| {
                    const _z_k = if (comptime _ZestK == []const u8)
                        std.heap.c_allocator.dupe(u8, _z_entry.key_ptr.*) catch @panic("OOM")
                    else if (comptime std.zest.typeRequiresOwnedDeinit(_ZestK))
                        zestCloneElem(_ZestK, _z_entry.key_ptr)
                    else
                        _z_entry.key_ptr.*;
                    const _z_v = if (comptime std.zest.typeRequiresOwnedDeinit(_ZestV))
                        zestCloneElem(_ZestV, _z_entry.value_ptr)
                    else
                        _z_entry.value_ptr.*;
                    _z_out.putNoClobber(std.heap.c_allocator, _z_k, _z_v) catch {
                        if (comptime _ZestK == []const u8) {
                            std.heap.c_allocator.free(_z_k);
                        } else if (comptime std.zest.typeRequiresOwnedDeinit(_ZestK)) {
                            var _z_kk = _z_k;
                            std.zest.deinitOwned(_ZestK, &_z_kk, std.heap.c_allocator);
                        }
                        if (comptime std.zest.typeRequiresOwnedDeinit(_ZestV)) {
                            var _z_vv = _z_v;
                            std.zest.deinitOwned(_ZestV, &_z_vv, std.heap.c_allocator);
                        }
                        std.zest.deinitOwnedMap(&_z_out, std.heap.c_allocator);
                        @panic("OOM");
                    };
                }
                return _z_out;
            }
            if (comptime @hasDecl(_ZestT, "__zest_is_interface")) {
                return _zest_src.*;
            }
            var _z_out: _ZestT = undefined;
            inline for (_z_si.field_names, _z_si.field_types, _z_si.field_attrs) |_z_fname, _ZestFT, _z_fattrs| {
                if (comptime _z_fattrs.@"comptime") continue;
                @field(_z_out, _z_fname) = if (comptime std.zest.typeRequiresOwnedDeinit(_ZestFT))
                    zestCloneElem(_ZestFT, &@field(_zest_src.*, _z_fname))
                else
                    @field(_zest_src.*, _z_fname);
            }
            return _z_out;
        },
        .@"union" => |_z_ui| {
            if (comptime _z_ui.tag_type == null) {
                @compileError("zestCloneElem: cannot deep-clone untagged union containing owned fields: " ++ @typeName(_ZestT));
            }
            return switch (_zest_src.*) {
                inline else => |*_z_p, _z_tag| @unionInit(_ZestT, @tagName(_z_tag), if (comptime std.zest.typeRequiresOwnedDeinit(@TypeOf(_z_p.*))) zestCloneElem(@TypeOf(_z_p.*), _z_p) else _z_p.*),
            };
        },
        else => @compileError("zestCloneElem: unsupported owning type: " ++ @typeName(_ZestT)),
    }
}

fn zestClonePtr(_zest_src: anytype) @TypeOf(_zest_src.*) {
    return zestCloneElem(@TypeOf(_zest_src.*), _zest_src);
}

fn zestVecBackPtr(_zest_v: anytype) if (@typeInfo(@TypeOf(_zest_v)).pointer.attrs.@"const")
    *const @typeInfo(@TypeOf(_zest_v.items)).pointer.child
else
    *@typeInfo(@TypeOf(_zest_v.items)).pointer.child {
    const _z_n = _zest_v.items.len;
    return &_zest_v.items[_z_n - 1];
}

fn zestListResize(_zest_list: anytype, _zest_new_len: usize) void {
    const _ZestElem = @typeInfo(@TypeOf(_zest_list.items)).pointer.child;
    while (_zest_list.items.len > _zest_new_len) {
        var _z_dropped = _zest_list.pop().?;
        std.zest.deinitOwned(_ZestElem, &_z_dropped, std.heap.c_allocator);
    }
    while (_zest_list.items.len < _zest_new_len) {
        zestListAppend(_zest_list, zestDefaultInit(_ZestElem));
    }
}

fn zestListResizeFillOwned(_zest_list: anytype, _zest_new_len: usize, _zest_fill_ptr: anytype) void {
    const _ZestElem = @typeInfo(@TypeOf(_zest_list.items)).pointer.child;
    if (comptime !(@hasDecl(std, "zest") and std.zest.typeRequiresOwnedDeinit(_ZestElem))) {
        const _z_old_len = _zest_list.items.len;
        _zest_list.resize(std.heap.c_allocator, _zest_new_len) catch @panic("OOM");
        if (_zest_new_len > _z_old_len) {
            @memset(_zest_list.items[_z_old_len..], _zest_fill_ptr.*);
        }
        return;
    }
    while (_zest_list.items.len > _zest_new_len) {
        var _z_dropped = _zest_list.pop().?;
        std.zest.deinitOwned(_ZestElem, &_z_dropped, std.heap.c_allocator);
    }
    while (_zest_list.items.len < _zest_new_len) {
        zestListAppend(_zest_list, zestCloneElem(_ZestElem, _zest_fill_ptr));
    }
}

fn zestListResizeDefault(_zest_list: anytype, _zest_new_len: usize) void {
    const _ZestElem = @typeInfo(@TypeOf(_zest_list.items)).pointer.child;
    if (comptime @hasDecl(std, "zest") and std.zest.typeRequiresOwnedDeinit(_ZestElem)) {
        zestListResize(_zest_list, _zest_new_len);
        return;
    }
    const _z_old_len = _zest_list.items.len;
    _zest_list.resize(std.heap.c_allocator, _zest_new_len) catch @panic("OOM");
    if (_zest_new_len > _z_old_len) {
        for (_zest_list.items[_z_old_len..]) |*_z_e| {
            _z_e.* = zestDefaultInit(@TypeOf(_z_e.*));
        }
    }
}

fn zestListResizeFill(_zest_list: anytype, _zest_new_len: usize, _zest_fill_val: @typeInfo(@TypeOf(_zest_list.items)).pointer.child) void {
    const _ZestElem = @typeInfo(@TypeOf(_zest_list.items)).pointer.child;
    if (comptime @hasDecl(std, "zest") and std.zest.typeRequiresOwnedDeinit(_ZestElem)) {
        @compileError("zestListResizeFill requires Value element type; use zestListResizeFillOwned for Owner elements");
    }
    const _z_old_len = _zest_list.items.len;
    _zest_list.resize(std.heap.c_allocator, _zest_new_len) catch @panic("OOM");
    if (_zest_new_len > _z_old_len) {
        @memset(_zest_list.items[_z_old_len..], _zest_fill_val);
    }
}

fn zestListAssignFill(_zest_list: anytype, _zest_new_len: usize, _zest_fill_val: @typeInfo(@TypeOf(_zest_list.items)).pointer.child) void {
    const _ZestElem = @typeInfo(@TypeOf(_zest_list.items)).pointer.child;
    if (comptime @hasDecl(std, "zest") and std.zest.typeRequiresOwnedDeinit(_ZestElem)) {
        @compileError("zestListAssignFill requires Value element type; use zestListAssignFillOwned for Owner elements");
    }
    _zest_list.clearRetainingCapacity();
    _zest_list.resize(std.heap.c_allocator, _zest_new_len) catch @panic("OOM");
    @memset(_zest_list.items, _zest_fill_val);
}

fn zestListAssignFillOwned(_zest_list: anytype, _zest_new_len: usize, _zest_fill_ptr: anytype) void {
    const _ZestElem = @typeInfo(@TypeOf(_zest_list.items)).pointer.child;
    if (comptime !(@hasDecl(std, "zest") and std.zest.typeRequiresOwnedDeinit(_ZestElem))) {
        _zest_list.clearRetainingCapacity();
        _zest_list.resize(std.heap.c_allocator, _zest_new_len) catch @panic("OOM");
        @memset(_zest_list.items, _zest_fill_ptr.*);
        return;
    }
    while (_zest_list.items.len > 0) {
        var _z_dropped = _zest_list.pop().?;
        std.zest.deinitOwned(_ZestElem, &_z_dropped, std.heap.c_allocator);
    }
    while (_zest_list.items.len < _zest_new_len) {
        zestListAppend(_zest_list, zestCloneElem(_ZestElem, _zest_fill_ptr));
    }
}

extern "c" fn malloc(usize) ?*anyopaque;
extern "c" fn free(?*anyopaque) void;

pub const stbtt__buf = struct {
    data: ?[*]u8 = null,
    cursor: i32 = 0,
    size: i32 = 0,

    const Self = @This();
};

pub const stbtt_pack_range = struct {
    font_size: f32,
    first_unicode_codepoint_in_range: i32,
    array_of_unicode_codepoints: ?[*]const i32,
    num_chars: i32,
    chardata_for_range: [*]stbtt_packedchar,
    h_oversample: u8,
    v_oversample: u8,

    const Self = @This();
};

// this is an opaque structure that you shouldn't mess with which holds
// all the context needed from PackBegin to PackEnd.
pub const stbtt_pack_context = struct {
    user_allocator_context: ?*anyopaque,
    pack_info: ?*anyopaque,
    width: i32,
    height: i32,
    stride_in_bytes: i32,
    padding: i32,
    skip_missing: i32,
    h_oversample: u32,
    v_oversample: u32,
    pixels: ?[*]u8,
    nodes: ?*anyopaque,

    const Self = @This();
};

// The following structure is defined publicly so you can declare one on
// the stack or as a global or etc, but you should treat it as opaque.
pub const stbtt_fontinfo = struct {
    userdata: ?*anyopaque,
    data: [*]u8,
    fontstart: i32,
    numGlyphs: i32,
    loca: i32,
    head: i32,
    glyf: i32,
    hhea: i32,
    hmtx: i32,
    vhea: i32,
    vmtx: i32,
    kern: i32,
    gpos: i32,
    svg: i32,
    index_map: i32,
    indexToLocFormat: i32,
    cff: stbtt__buf,
    charstrings: stbtt__buf,
    gsubrs: stbtt__buf,
    subrs: stbtt__buf,
    fontdicts: stbtt__buf,
    fdselect: stbtt__buf,

    const Self = @This();
};

pub const stbtt__bitmap = struct {
    w: i32,
    h: i32,
    stride: i32,
    pixels: ?[*]u8,

    const Self = @This();
};

pub fn stbtt__buf_get8(b: ?*stbtt__buf) stbtt_uint8 {
    if (b.?.cursor >= b.?.size) {
        return 0;
    }
    const data = b.?.data orelse return 0;
    return data[
        @as(usize, @intCast((blk_0: {
            const _old = b.?.cursor;
            b.?.cursor += 1;
            break :blk_0 _old;
        })))
    ];
}

pub fn stbtt__buf_peek8(b: ?*stbtt__buf) stbtt_uint8 {
    if (b.?.cursor >= b.?.size) {
        return 0;
    }
    const data = b.?.data orelse return 0;
    return data[@as(usize, @intCast(b.?.cursor))];
}

pub fn stbtt__buf_seek(b: ?*stbtt__buf, o: i32) void {
    b.?.cursor = if ((o > b.?.size or o < 0)) b.?.size else o;
}

pub fn stbtt__buf_skip(b: ?*stbtt__buf, o: i32) void {
    stbtt__buf_seek(b, b.?.cursor + o);
}

pub fn stbtt__buf_get(b: ?*stbtt__buf, n: i32) stbtt_uint32 {
    var v: stbtt_uint32 = 0;
    var i: i32 = 0;
    {
        i = 0;
        while (i < n) : (i += 1) {
            v = (v << 8) | @as(u32, @intCast(stbtt__buf_get8(b)));
        }
    }
    return v;
}

pub fn stbtt__new_buf(p: ?*const anyopaque, size: usize) stbtt__buf {
    var r: stbtt__buf = zestDefaultInit(stbtt__buf);
    r.data = if (p) |ptr| @as([*]stbtt_uint8, @ptrCast(@alignCast(@constCast(ptr)))) else null;
    r.size = @as(i32, @bitCast(@as(u32, @truncate(size))));
    r.cursor = 0;
    return r;
}

pub fn stbtt__buf_range(b: ?*const stbtt__buf, o: i32, s: i32) stbtt__buf {
    var r: stbtt__buf = stbtt__new_buf(null, 0);
    if (o < 0 or s < 0 or o > b.?.size or s > b.?.size - o) {
        return r;
    }
    if (s == 0) {
        return r;
    }
    const data = b.?.data orelse return r;
    r.data = data + @as(usize, @intCast(o));
    r.size = s;
    return r;
}

pub fn stbtt__cff_get_index(b: ?*stbtt__buf) stbtt__buf {
    var count: i32 = 0;
    var start: i32 = 0;
    var offsize: i32 = 0;
    start = b.?.cursor;
    count = @as(i32, @bitCast(stbtt__buf_get((b), 2)));
    if ((count) != 0) {
        offsize = @as(i32, @intCast(stbtt__buf_get8(b)));
        stbtt__buf_skip(b, offsize * count);
        stbtt__buf_skip(b, @as(i32, @bitCast(stbtt__buf_get(b, offsize) -% 1)));
    }
    return stbtt__buf_range((if (b) |_zp_2| @as(?*const @TypeOf(_zp_2.*), _zp_2) else null), start, b.?.cursor - start);
}

pub fn stbtt__cff_int(b: ?*stbtt__buf) stbtt_uint32 {
    const b0: i32 = @as(i32, @intCast(stbtt__buf_get8(b)));
    if (b0 >= 32 and b0 <= 246) {
        return @as(u32, @bitCast(b0 - 139));
    } else if (b0 >= 247 and b0 <= 250) {
        return @as(u32, @bitCast((b0 - 247) * 256 + @as(i32, @intCast(stbtt__buf_get8(b))) + 108));
    } else if (b0 >= 251 and b0 <= 254) {
        return @as(u32, @bitCast(-(b0 - 251) * 256 - @as(i32, @intCast(stbtt__buf_get8(b))) - 108));
    } else if (b0 == 28) {
        return stbtt__buf_get((b), 2);
    } else if (b0 == 29) {
        return stbtt__buf_get((b), 4);
    }
    return 0;
}

pub fn stbtt__cff_skip_operand(b: ?*stbtt__buf) void {
    var v: i32 = 0;
    const b0: i32 = @as(i32, @intCast(stbtt__buf_peek8(b)));
    if (b0 == 30) {
        stbtt__buf_skip(b, 1);
        while (b.?.cursor < b.?.size) {
            v = @as(i32, @intCast(stbtt__buf_get8(b)));
            if ((v & 15) == 15 or (v >> 4) == 15) {
                break;
            }
        }
    } else {
        _ = stbtt__cff_int(b);
    }
}

pub fn stbtt__dict_get(b: ?*stbtt__buf, key: i32) stbtt__buf {
    stbtt__buf_seek(b, 0);
    while (b.?.cursor < b.?.size) {
        const start: i32 = b.?.cursor;
        var end: i32 = 0;
        var op: i32 = 0;
        while (@as(i32, @intCast(stbtt__buf_peek8(b))) >= 28) {
            stbtt__cff_skip_operand(b);
        }
        end = b.?.cursor;
        op = @as(i32, @intCast(stbtt__buf_get8(b)));
        if (op == 12) {
            op = @as(i32, @intCast(stbtt__buf_get8(b))) | 256;
        }
        if (op == key) {
            return stbtt__buf_range((if (b) |_zp_3| @as(?*const @TypeOf(_zp_3.*), _zp_3) else null), start, end - start);
        }
    }
    return stbtt__buf_range((if (b) |_zp_4| @as(?*const @TypeOf(_zp_4.*), _zp_4) else null), 0, 0);
}

pub fn stbtt__dict_get_ints(b: ?*stbtt__buf, key: i32, outcount: i32, out: [*]stbtt_uint32) void {
    var i: i32 = 0;
    var operands: stbtt__buf = stbtt__dict_get(b, key);
    {
        i = 0;
        while (i < outcount and operands.cursor < operands.size) : (i += 1) {
            out[@as(usize, @intCast(i))] = stbtt__cff_int(&operands);
        }
    }
}

pub fn stbtt__cff_index_count(b: ?*stbtt__buf) i32 {
    stbtt__buf_seek(b, 0);
    return @as(i32, @bitCast(stbtt__buf_get((b), 2)));
}

pub fn stbtt__cff_index_get(b_arg: stbtt__buf, i: i32) stbtt__buf {
    var b = b_arg;
    var count: i32 = 0;
    var offsize: i32 = 0;
    var start: i32 = 0;
    var end: i32 = 0;
    stbtt__buf_seek(&b, 0);
    count = @as(i32, @bitCast(stbtt__buf_get((&b), 2)));
    offsize = @as(i32, @intCast(stbtt__buf_get8(&b)));
    stbtt__buf_skip(&b, i * offsize);
    start = @as(i32, @bitCast(stbtt__buf_get(&b, offsize)));
    end = @as(i32, @bitCast(stbtt__buf_get(&b, offsize)));
    return stbtt__buf_range(&b, 2 + (count + 1) * offsize + start, end - start);
}

pub fn ttUSHORT(p: [*]stbtt_uint8) stbtt_uint16 {
    return @as(u16, @truncate(@as(u32, @bitCast(@as(i32, @intCast(p[0])) * 256 + @as(i32, @intCast(p[1]))))));
}

pub fn ttSHORT(p: [*]stbtt_uint8) stbtt_int16 {
    return @as(i16, @truncate(@as(i32, @intCast(p[0])) * 256 + @as(i32, @intCast(p[1]))));
}

pub fn ttULONG(p: [*]stbtt_uint8) stbtt_uint32 {
    return @as(u32, @bitCast((@as(i32, @intCast(p[0])) << 24) + (@as(i32, @intCast(p[1])) << 16) + (@as(i32, @intCast(p[2])) << 8) + @as(i32, @intCast(p[3]))));
}

pub fn ttLONG(p: [*]stbtt_uint8) stbtt_int32 {
    return (@as(i32, @intCast(p[0])) << 24) + (@as(i32, @intCast(p[1])) << 16) + (@as(i32, @intCast(p[2])) << 8) + @as(i32, @intCast(p[3]));
}

pub fn stbtt__isfont(font: [*]stbtt_uint8) i32 {
    // check the version number
    if ((@as(i32, @intCast(font[0])) == (49) and @as(i32, @intCast(font[1])) == (0) and @as(i32, @intCast(font[2])) == (0) and @as(i32, @intCast(font[3])) == (0))) {
        return 1;
    }
    if ((@as(i32, @intCast(font[0])) == @as(i32, @intCast(("typ1"[0]))) and @as(i32, @intCast(font[1])) == @as(i32, @intCast(("typ1"[1]))) and @as(i32, @intCast(font[2])) == @as(i32, @intCast(("typ1"[2]))) and @as(i32, @intCast(font[3])) == @as(i32, @intCast(("typ1"[3]))))) {
        return 1;
    }
    if ((@as(i32, @intCast(font[0])) == @as(i32, @intCast(("OTTO"[0]))) and @as(i32, @intCast(font[1])) == @as(i32, @intCast(("OTTO"[1]))) and @as(i32, @intCast(font[2])) == @as(i32, @intCast(("OTTO"[2]))) and @as(i32, @intCast(font[3])) == @as(i32, @intCast(("OTTO"[3]))))) {
        return 1;
    }
    if ((@as(i32, @intCast(font[0])) == (0) and @as(i32, @intCast(font[1])) == (1) and @as(i32, @intCast(font[2])) == (0) and @as(i32, @intCast(font[3])) == (0))) {
        return 1;
    }
    if ((@as(i32, @intCast(font[0])) == @as(i32, @intCast(("true"[0]))) and @as(i32, @intCast(font[1])) == @as(i32, @intCast(("true"[1]))) and @as(i32, @intCast(font[2])) == @as(i32, @intCast(("true"[2]))) and @as(i32, @intCast(font[3])) == @as(i32, @intCast(("true"[3]))))) {
        return 1;
    }
    return 0;
}

// @OPTIMIZE: binary search
pub fn stbtt__find_table(data: [*]stbtt_uint8, fontstart: stbtt_uint32, tag: ?[]const u8) stbtt_uint32 {
    const num_tables: stbtt_int32 = @as(i32, @intCast(ttUSHORT(@ptrCast(data + @as(usize, @intCast(fontstart)) + 4))));
    const tabledir: stbtt_uint32 = fontstart +% 12;
    var i: stbtt_int32 = zestDefaultInit(stbtt_int32);
    {
        i = 0;
        while (i < num_tables) : (i += 1) {
            const loc: stbtt_uint32 = tabledir +% @as(u32, @bitCast(16 * i));
            if ((@as(i32, @intCast((data + @as(usize, @intCast(loc)) + 0)[0])) == @as(i32, @intCast(((blk_5: {
                const _csr_6 = tag;
                const _cs_6 = switch (@typeInfo(@TypeOf(_csr_6))) {
                    .optional => _csr_6.?,
                    else => _csr_6,
                };
                const _ci_6: usize = 0;
                break :blk_5 switch (@typeInfo(@TypeOf(_cs_6))) {
                    .pointer => |_zpi| if (_zpi.size == .slice or (_zpi.size == .one and @typeInfo(_zpi.child) == .array)) (if (_ci_6 < _cs_6.len) _cs_6[_ci_6] else 0) else _cs_6[_ci_6],
                    else => _cs_6[_ci_6],
                };
            })))) and @as(i32, @intCast((data + @as(usize, @intCast(loc)) + 0)[1])) == @as(i32, @intCast(((blk_6: {
                const _csr_7 = tag;
                const _cs_7 = switch (@typeInfo(@TypeOf(_csr_7))) {
                    .optional => _csr_7.?,
                    else => _csr_7,
                };
                const _ci_7: usize = 1;
                break :blk_6 switch (@typeInfo(@TypeOf(_cs_7))) {
                    .pointer => |_zpi| if (_zpi.size == .slice or (_zpi.size == .one and @typeInfo(_zpi.child) == .array)) (if (_ci_7 < _cs_7.len) _cs_7[_ci_7] else 0) else _cs_7[_ci_7],
                    else => _cs_7[_ci_7],
                };
            })))) and @as(i32, @intCast((data + @as(usize, @intCast(loc)) + 0)[2])) == @as(i32, @intCast(((blk_7: {
                const _csr_8 = tag;
                const _cs_8 = switch (@typeInfo(@TypeOf(_csr_8))) {
                    .optional => _csr_8.?,
                    else => _csr_8,
                };
                const _ci_8: usize = 2;
                break :blk_7 switch (@typeInfo(@TypeOf(_cs_8))) {
                    .pointer => |_zpi| if (_zpi.size == .slice or (_zpi.size == .one and @typeInfo(_zpi.child) == .array)) (if (_ci_8 < _cs_8.len) _cs_8[_ci_8] else 0) else _cs_8[_ci_8],
                    else => _cs_8[_ci_8],
                };
            })))) and @as(i32, @intCast((data + @as(usize, @intCast(loc)) + 0)[3])) == @as(i32, @intCast(((blk_8: {
                const _csr_9 = tag;
                const _cs_9 = switch (@typeInfo(@TypeOf(_csr_9))) {
                    .optional => _csr_9.?,
                    else => _csr_9,
                };
                const _ci_9: usize = 3;
                break :blk_8 switch (@typeInfo(@TypeOf(_cs_9))) {
                    .pointer => |_zpi| if (_zpi.size == .slice or (_zpi.size == .one and @typeInfo(_zpi.child) == .array)) (if (_ci_9 < _cs_9.len) _cs_9[_ci_9] else 0) else _cs_9[_ci_9],
                    else => _cs_9[_ci_9],
                };
            })))))) {
                return ttULONG(@ptrCast(data + @as(usize, @intCast(loc)) + 8));
            }
        }
    }
    return 0;
}

pub fn stbtt_GetFontOffsetForIndex_internal(font_collection: [*]u8, index: i32) i32 {
    // if it's just a font, there's only one valid index
    if ((stbtt__isfont(font_collection)) != 0) {
        return if (index == 0) @as(i32, 0) else @as(i32, -1);
    }
    // check if it's a TTC
    if ((@as(i32, @intCast(font_collection[0])) == @as(i32, @intCast(("ttcf"[0]))) and @as(i32, @intCast(font_collection[1])) == @as(i32, @intCast(("ttcf"[1]))) and @as(i32, @intCast(font_collection[2])) == @as(i32, @intCast(("ttcf"[2]))) and @as(i32, @intCast(font_collection[3])) == @as(i32, @intCast(("ttcf"[3]))))) {
        // version 1?
        if (ttULONG(@ptrCast(font_collection + 4)) == 65536 or ttULONG(@ptrCast(font_collection + 4)) == 131072) {
            const n: stbtt_int32 = ttLONG(@ptrCast(font_collection + 8));
            if (index >= n) {
                return -1;
            }
            return @as(i32, @bitCast(ttULONG(@ptrCast((blk_9: {
                const _p_9 = font_collection + 12;
                const _off_9: isize = @intCast(index * 4);
                const _mp_9 = switch (@typeInfo(@TypeOf(_p_9))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_9.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_9)) else _p_9,
                    else => _p_9,
                };
                break :blk_9 if (_off_9 >= 0) _mp_9 + @as(usize, @intCast(_off_9)) else _mp_9 - @as(usize, @abs(_off_9));
            })))));
        }
    }
    return -1;
}

pub fn stbtt_GetNumberOfFonts_internal(font_collection: [*]u8) i32 {
    // if it's just a font, there's only one valid font
    if ((stbtt__isfont(font_collection)) != 0) {
        return 1;
    }
    // check if it's a TTC
    if ((@as(i32, @intCast(font_collection[0])) == @as(i32, @intCast(("ttcf"[0]))) and @as(i32, @intCast(font_collection[1])) == @as(i32, @intCast(("ttcf"[1]))) and @as(i32, @intCast(font_collection[2])) == @as(i32, @intCast(("ttcf"[2]))) and @as(i32, @intCast(font_collection[3])) == @as(i32, @intCast(("ttcf"[3]))))) {
        // version 1?
        if (ttULONG(@ptrCast(font_collection + 4)) == 65536 or ttULONG(@ptrCast(font_collection + 4)) == 131072) {
            return ttLONG(@ptrCast(font_collection + 8));
        }
    }
    return 0;
}

pub fn stbtt__get_subrs(cff_arg: stbtt__buf, fontdict_arg: stbtt__buf) stbtt__buf {
    var cff = cff_arg;
    var fontdict = fontdict_arg;
    var subrsoff: stbtt_uint32 = 0;
    var private_loc: [2]stbtt_uint32 = .{ 0, 0 };
    var pdict: stbtt__buf = zestDefaultInit(stbtt__buf);
    stbtt__dict_get_ints(&fontdict, 18, 2, &private_loc);
    if (!((private_loc[1]) != 0) or !((private_loc[0]) != 0)) {
        return stbtt__new_buf(null, 0);
    }
    pdict = stbtt__buf_range(&cff, @as(i32, @bitCast(private_loc[1])), @as(i32, @bitCast(private_loc[0])));
    stbtt__dict_get_ints(&pdict, 19, 1, @ptrCast(&subrsoff));
    if (!((subrsoff) != 0)) {
        return stbtt__new_buf(null, 0);
    }
    stbtt__buf_seek(&cff, @as(i32, @bitCast(private_loc[1] +% subrsoff)));
    return stbtt__cff_get_index(&cff);
}

// since most people won't use this, find this table the first time it's needed
pub fn stbtt__get_svg(info: ?*stbtt_fontinfo) i32 {
    var t: stbtt_uint32 = zestDefaultInit(stbtt_uint32);
    if (info.?.svg < 0) {
        t = stbtt__find_table(info.?.data, @as(u32, @bitCast(info.?.fontstart)), "SVG ");
        if ((t) != 0) {
            const offset: stbtt_uint32 = ttULONG(@ptrCast(info.?.data + @as(usize, @intCast(t)) + 2));
            info.?.svg = @as(i32, @bitCast(t +% offset));
        } else {
            info.?.svg = 0;
        }
    }
    return info.?.svg;
}

pub fn stbtt_InitFont_internal(info: ?*stbtt_fontinfo, data: [*]u8, fontstart: i32) i32 {
    var cmap: stbtt_uint32 = zestDefaultInit(stbtt_uint32);
    var t: stbtt_uint32 = zestDefaultInit(stbtt_uint32);
    var i: stbtt_int32 = zestDefaultInit(stbtt_int32);
    var numTables: stbtt_int32 = zestDefaultInit(stbtt_int32);
    var symbol_map: stbtt_uint32 = 0;
    info.?.data = data;
    info.?.fontstart = fontstart;
    info.?.cff = stbtt__new_buf(null, 0);
    cmap = stbtt__find_table(data, @as(u32, @bitCast(fontstart)), "cmap");
    info.?.loca = @as(i32, @bitCast(stbtt__find_table(data, @as(u32, @bitCast(fontstart)), "loca")));
    info.?.head = @as(i32, @bitCast(stbtt__find_table(data, @as(u32, @bitCast(fontstart)), "head")));
    info.?.glyf = @as(i32, @bitCast(stbtt__find_table(data, @as(u32, @bitCast(fontstart)), "glyf")));
    info.?.hhea = @as(i32, @bitCast(stbtt__find_table(data, @as(u32, @bitCast(fontstart)), "hhea")));
    info.?.hmtx = @as(i32, @bitCast(stbtt__find_table(data, @as(u32, @bitCast(fontstart)), "hmtx")));
    info.?.vhea = @as(i32, @bitCast(stbtt__find_table(data, @as(u32, @bitCast(fontstart)), "vhea")));
    info.?.vmtx = @as(i32, @bitCast(stbtt__find_table(data, @as(u32, @bitCast(fontstart)), "vmtx")));
    info.?.kern = @as(i32, @bitCast(stbtt__find_table(data, @as(u32, @bitCast(fontstart)), "kern")));
    info.?.gpos = @as(i32, @bitCast(stbtt__find_table(data, @as(u32, @bitCast(fontstart)), "GPOS")));
    if (!((cmap) != 0) or !((info.?.head) != 0) or !((info.?.hhea) != 0) or !((info.?.hmtx) != 0)) {
        return 0;
    }
    if ((info.?.glyf) != 0) {
        // required for truetype
        if (!((info.?.loca) != 0)) {
            return 0;
        }
    } else {
        // initialization for CFF / Type2 fonts (OTF)
        var b: stbtt__buf = zestDefaultInit(stbtt__buf);
        var topdict: stbtt__buf = zestDefaultInit(stbtt__buf);
        var topdictidx: stbtt__buf = zestDefaultInit(stbtt__buf);
        var cstype: stbtt_uint32 = 2;
        var charstrings: stbtt_uint32 = 0;
        var fdarrayoff: stbtt_uint32 = 0;
        var fdselectoff: stbtt_uint32 = 0;
        var cff: stbtt_uint32 = zestDefaultInit(stbtt_uint32);
        cff = stbtt__find_table(data, @as(u32, @bitCast(fontstart)), "CFF ");
        if (!((cff) != 0)) {
            return 0;
        }
        info.?.fontdicts = stbtt__new_buf(null, 0);
        info.?.fdselect = stbtt__new_buf(null, 0);
        // @TODO this should use size from table (not 512MB)
        info.?.cff = stbtt__new_buf(@ptrCast(@as(?*const anyopaque, @ptrCast(data + @as(usize, @intCast(cff))))), @as(usize, @bitCast(@as(isize, @intCast(@as(i32, 512 * 1024 * 1024))))));
        b = info.?.cff;
        // read the header
        stbtt__buf_skip(&b, 2);
        stbtt__buf_seek(&b, @as(i32, @intCast(stbtt__buf_get8(&b))));
        // @TODO the name INDEX could list multiple fonts,
        // but we just use the first one.
        _ = stbtt__cff_get_index(&b);
        topdictidx = stbtt__cff_get_index(&b);
        topdict = stbtt__cff_index_get(topdictidx, 0);
        _ = stbtt__cff_get_index(&b);
        info.?.gsubrs = stbtt__cff_get_index(&b);
        stbtt__dict_get_ints(&topdict, 17, 1, @ptrCast(&charstrings));
        stbtt__dict_get_ints(&topdict, 256 | 6, 1, @ptrCast(&cstype));
        stbtt__dict_get_ints(&topdict, 256 | 36, 1, @ptrCast(&fdarrayoff));
        stbtt__dict_get_ints(&topdict, 256 | 37, 1, @ptrCast(&fdselectoff));
        info.?.subrs = stbtt__get_subrs(b, topdict);
        // we only support Type 2 charstrings
        if (cstype != 2) {
            return 0;
        }
        if (charstrings == 0) {
            return 0;
        }
        if ((fdarrayoff) != 0) {
            // looks like a CID font
            if (!((fdselectoff) != 0)) {
                return 0;
            }
            stbtt__buf_seek(&b, @as(i32, @bitCast(fdarrayoff)));
            info.?.fontdicts = stbtt__cff_get_index(&b);
            info.?.fdselect = stbtt__buf_range(&b, @as(i32, @bitCast(fdselectoff)), @as(i32, @bitCast(@as(u32, @bitCast(b.size)) -% fdselectoff)));
        }
        stbtt__buf_seek(&b, @as(i32, @bitCast(charstrings)));
        info.?.charstrings = stbtt__cff_get_index(&b);
    }
    t = stbtt__find_table(data, @as(u32, @bitCast(fontstart)), "maxp");
    if ((t) != 0) {
        info.?.numGlyphs = @as(i32, @intCast(ttUSHORT(@ptrCast(data + @as(usize, @intCast(t)) + 4))));
    } else {
        info.?.numGlyphs = 65535;
    }
    info.?.svg = -1;
    // find a cmap encoding table we understand *now* to avoid searching
    // later. (todo: could make this installable)
    // the same regardless of glyph.
    numTables = @as(i32, @intCast(ttUSHORT(@ptrCast(data + @as(usize, @intCast(cmap)) + 2))));
    info.?.index_map = 0;
    {
        i = 0;
        while (i < numTables) : (i += 1) {
            const encoding_record: stbtt_uint32 = cmap +% 4 +% @as(u32, @bitCast(8 * i));
            // find an encoding we understand:
            switch (@as(i32, @intCast(ttUSHORT(@ptrCast(data + @as(usize, @intCast(encoding_record))))))) {
                STBTT_PLATFORM_ID_MICROSOFT => {
                    switch (@as(i32, @intCast(ttUSHORT(@ptrCast(data + @as(usize, @intCast(encoding_record)) + 2))))) {
                        STBTT_MS_EID_UNICODE_BMP, STBTT_MS_EID_UNICODE_FULL => {
                            // MS/Unicode
                            info.?.index_map = @as(i32, @bitCast(cmap +% ttULONG(@ptrCast(data + @as(usize, @intCast(encoding_record)) + 4))));
                        },
                        STBTT_MS_EID_SYMBOL => {
                            symbol_map = cmap +% ttULONG(@ptrCast(data + @as(usize, @intCast(encoding_record)) + 4));
                        },
                        else => {},
                    }
                },
                STBTT_PLATFORM_ID_UNICODE => {
                    // Mac/iOS has these
                    // all the encodingIDs are unicode, so we don't bother to check it
                    info.?.index_map = @as(i32, @bitCast(cmap +% ttULONG(@ptrCast(data + @as(usize, @intCast(encoding_record)) + 4))));
                },
                else => {},
            }
        }
    }
    if (info.?.index_map == 0) {
        info.?.index_map = @as(i32, @bitCast(symbol_map));
    }
    if (info.?.index_map == 0) {
        return 0;
    }
    {
        const _rhs_10: @TypeOf(info.?.indexToLocFormat) = @as(i32, @intCast(ttUSHORT(@ptrCast((blk_11: {
            const _p_11 = data;
            const _off_11: isize = @intCast(info.?.head);
            const _mp_11 = switch (@typeInfo(@TypeOf(_p_11))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_11.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_11)) else _p_11,
                else => _p_11,
            };
            break :blk_11 if (_off_11 >= 0) _mp_11 + @as(usize, @intCast(_off_11)) else _mp_11 - @as(usize, @abs(_off_11));
        }) + 50))));
        info.?.indexToLocFormat = _rhs_10;
    }
    return 1;
}

pub fn stbtt_FindGlyphIndex(info: ?*const stbtt_fontinfo, unicode_codepoint: i32) i32 {
    const data: [*]stbtt_uint8 = info.?.data;
    const index_map: stbtt_uint32 = @as(u32, @bitCast(info.?.index_map));
    const format: stbtt_uint16 = ttUSHORT(@ptrCast(data + @as(usize, @intCast(index_map)) + 0));
    if (@as(i32, @intCast(format)) == 0) {
        const bytes: stbtt_int32 = @as(i32, @intCast(ttUSHORT(@ptrCast(data + @as(usize, @intCast(index_map)) + 2))));
        if (unicode_codepoint < bytes - 6) {
            return @as(i32, @intCast((((blk_12: {
                const _p_12 = data + @as(usize, @intCast(index_map)) + 6;
                const _off_12: isize = @intCast(unicode_codepoint);
                const _mp_12 = switch (@typeInfo(@TypeOf(_p_12))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_12.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_12)) else _p_12,
                    else => _p_12,
                };
                break :blk_12 if (_off_12 >= 0) _mp_12 + @as(usize, @intCast(_off_12)) else _mp_12 - @as(usize, @abs(_off_12));
            }))[0])));
        }
        return 0;
    } else if (@as(i32, @intCast(format)) == 6) {
        const first: stbtt_uint32 = @as(u32, @intCast(ttUSHORT(@ptrCast(data + @as(usize, @intCast(index_map)) + 6))));
        const count: stbtt_uint32 = @as(u32, @intCast(ttUSHORT(@ptrCast(data + @as(usize, @intCast(index_map)) + 8))));
        if (@as(u32, @bitCast(unicode_codepoint)) >= first and @as(u32, @bitCast(unicode_codepoint)) < first +% count) {
            return @as(i32, @intCast(ttUSHORT(@ptrCast(data + @as(usize, @intCast(index_map)) + 10 + (@as(usize, @intCast((@as(u32, @bitCast(unicode_codepoint)) -% first) *% 2)))))));
        }
        return 0;
    } else if (@as(i32, @intCast(format)) == 2) {
        return 0;
    } else if (@as(i32, @intCast(format)) == 4) {
        const segcount: stbtt_uint16 = @as(u16, @truncate(@as(u32, @bitCast(@as(i32, @intCast(ttUSHORT(@ptrCast(data + @as(usize, @intCast(index_map)) + 6)))) >> 1))));
        var searchRange: stbtt_uint16 = @as(u16, @truncate(@as(u32, @bitCast(@as(i32, @intCast(ttUSHORT(@ptrCast(data + @as(usize, @intCast(index_map)) + 8)))) >> 1))));
        var entrySelector: stbtt_uint16 = ttUSHORT(@ptrCast(data + @as(usize, @intCast(index_map)) + 10));
        const rangeShift: stbtt_uint16 = @as(u16, @truncate(@as(u32, @bitCast(@as(i32, @intCast(ttUSHORT(@ptrCast(data + @as(usize, @intCast(index_map)) + 12)))) >> 1))));
        // do a binary search of the segments
        const endCount: stbtt_uint32 = index_map +% 14;
        var search: stbtt_uint32 = endCount;
        if (unicode_codepoint > 65535) {
            return 0;
        }
        // they lie from endCount .. endCount + segCount
        // but searchRange is the nearest power of two, so...
        if (unicode_codepoint >= @as(i32, @intCast(ttUSHORT(@ptrCast((blk_13: {
            const _p_13 = data + @as(usize, @intCast(search));
            const _off_13: isize = @intCast(@as(i32, @intCast(rangeShift)) * 2);
            const _mp_13 = switch (@typeInfo(@TypeOf(_p_13))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_13.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_13)) else _p_13,
                else => _p_13,
            };
            break :blk_13 if (_off_13 >= 0) _mp_13 + @as(usize, @intCast(_off_13)) else _mp_13 - @as(usize, @abs(_off_13));
        })))))) {
            search +%= @as(u32, @bitCast(@as(i32, @intCast(rangeShift)) * 2));
        }
        // now decrement to bias correctly to find smallest
        search -%= 2;
        while ((entrySelector) != 0) {
            var end: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
            searchRange >>= 1;
            end = ttUSHORT(@ptrCast((blk_14: {
                const _p_14 = data + @as(usize, @intCast(search));
                const _off_14: isize = @intCast(@as(i32, @intCast(searchRange)) * 2);
                const _mp_14 = switch (@typeInfo(@TypeOf(_p_14))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_14.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_14)) else _p_14,
                    else => _p_14,
                };
                break :blk_14 if (_off_14 >= 0) _mp_14 + @as(usize, @intCast(_off_14)) else _mp_14 - @as(usize, @abs(_off_14));
            })));
            if (unicode_codepoint > @as(i32, @intCast(end))) {
                search +%= @as(u32, @bitCast(@as(i32, @intCast(searchRange)) * 2));
            }
            entrySelector -%= 1;
        }
        search +%= 2;
        {
            var offset: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
            var start: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
            var last: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
            var index: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
            var delta: stbtt_int16 = zestDefaultInit(stbtt_int16);
            const item: stbtt_uint16 = @as(u16, @truncate(((search -% endCount) >> 1)));
            // get the actual range for this segment
            start = ttUSHORT(@ptrCast((blk_15: {
                const _p_15 = (blk_16: {
                    const _p_16 = data + @as(usize, @intCast(index_map)) + 14;
                    const _off_16: isize = @intCast(@as(i32, @intCast(segcount)) * 2);
                    const _mp_16 = switch (@typeInfo(@TypeOf(_p_16))) {
                        .pointer => |_zpi| if (_zpi.size == .slice) _p_16.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_16)) else _p_16,
                        else => _p_16,
                    };
                    break :blk_16 if (_off_16 >= 0) _mp_16 + @as(usize, @intCast(_off_16)) else _mp_16 - @as(usize, @abs(_off_16));
                }) + 2;
                const _off_15: isize = @intCast(2 * @as(i32, @intCast(item)));
                const _mp_15 = switch (@typeInfo(@TypeOf(_p_15))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_15.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_15)) else _p_15,
                    else => _p_15,
                };
                break :blk_15 if (_off_15 >= 0) _mp_15 + @as(usize, @intCast(_off_15)) else _mp_15 - @as(usize, @abs(_off_15));
            })));
            last = ttUSHORT(@ptrCast((blk_17: {
                const _p_17 = data + @as(usize, @intCast(endCount));
                const _off_17: isize = @intCast(2 * @as(i32, @intCast(item)));
                const _mp_17 = switch (@typeInfo(@TypeOf(_p_17))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_17.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_17)) else _p_17,
                    else => _p_17,
                };
                break :blk_17 if (_off_17 >= 0) _mp_17 + @as(usize, @intCast(_off_17)) else _mp_17 - @as(usize, @abs(_off_17));
            })));
            if (unicode_codepoint < @as(i32, @intCast(start)) or unicode_codepoint > @as(i32, @intCast(last))) {
                return 0;
            }
            offset = ttUSHORT(@ptrCast((blk_18: {
                const _p_18 = (blk_19: {
                    const _p_19 = data + @as(usize, @intCast(index_map)) + 14;
                    const _off_19: isize = @intCast(@as(i32, @intCast(segcount)) * 6);
                    const _mp_19 = switch (@typeInfo(@TypeOf(_p_19))) {
                        .pointer => |_zpi| if (_zpi.size == .slice) _p_19.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_19)) else _p_19,
                        else => _p_19,
                    };
                    break :blk_19 if (_off_19 >= 0) _mp_19 + @as(usize, @intCast(_off_19)) else _mp_19 - @as(usize, @abs(_off_19));
                }) + 2;
                const _off_18: isize = @intCast(2 * @as(i32, @intCast(item)));
                const _mp_18 = switch (@typeInfo(@TypeOf(_p_18))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_18.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_18)) else _p_18,
                    else => _p_18,
                };
                break :blk_18 if (_off_18 >= 0) _mp_18 + @as(usize, @intCast(_off_18)) else _mp_18 - @as(usize, @abs(_off_18));
            })));
            delta = ttSHORT(@ptrCast((blk_20: {
                const _p_20 = (blk_21: {
                    const _p_21 = data + @as(usize, @intCast(index_map)) + 14;
                    const _off_21: isize = @intCast(@as(i32, @intCast(segcount)) * 4);
                    const _mp_21 = switch (@typeInfo(@TypeOf(_p_21))) {
                        .pointer => |_zpi| if (_zpi.size == .slice) _p_21.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_21)) else _p_21,
                        else => _p_21,
                    };
                    break :blk_21 if (_off_21 >= 0) _mp_21 + @as(usize, @intCast(_off_21)) else _mp_21 - @as(usize, @abs(_off_21));
                }) + 2;
                const _off_20: isize = @intCast(2 * @as(i32, @intCast(item)));
                const _mp_20 = switch (@typeInfo(@TypeOf(_p_20))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_20.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_20)) else _p_20,
                    else => _p_20,
                };
                break :blk_20 if (_off_20 >= 0) _mp_20 + @as(usize, @intCast(_off_20)) else _mp_20 - @as(usize, @abs(_off_20));
            })));
            // "if idRangeOffset is 0, the idDelta value is added directly to the character code"
            if (@as(i32, @intCast(offset)) == 0) {
                return @as(i32, @intCast(@as(u16, @truncate(@as(u32, @bitCast((unicode_codepoint + @as(i32, @intCast(delta)))))))));
            }
            // "If the idRangeOffset value for the segment is not 0, ..."
            // "glyphIndexAddress = idRangeOffset[i] + 2 * (c - startCode[i]) + (Ptr) &idRangeOffset[i]"
            index = ttUSHORT(@ptrCast((blk_22: {
                const _p_22 = (blk_23: {
                    const _p_23 = (blk_24: {
                        const _p_24 = (blk_25: {
                            const _p_25 = data;
                            const _off_25: isize = @intCast(@as(i32, @intCast(offset)));
                            const _mp_25 = switch (@typeInfo(@TypeOf(_p_25))) {
                                .pointer => |_zpi| if (_zpi.size == .slice) _p_25.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_25)) else _p_25,
                                else => _p_25,
                            };
                            break :blk_25 if (_off_25 >= 0) _mp_25 + @as(usize, @intCast(_off_25)) else _mp_25 - @as(usize, @abs(_off_25));
                        });
                        const _off_24: isize = @intCast((unicode_codepoint - @as(i32, @intCast(start))) * 2);
                        const _mp_24 = switch (@typeInfo(@TypeOf(_p_24))) {
                            .pointer => |_zpi| if (_zpi.size == .slice) _p_24.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_24)) else _p_24,
                            else => _p_24,
                        };
                        break :blk_24 if (_off_24 >= 0) _mp_24 + @as(usize, @intCast(_off_24)) else _mp_24 - @as(usize, @abs(_off_24));
                    }) + @as(usize, @intCast(index_map)) + 14;
                    const _off_23: isize = @intCast(@as(i32, @intCast(segcount)) * 6);
                    const _mp_23 = switch (@typeInfo(@TypeOf(_p_23))) {
                        .pointer => |_zpi| if (_zpi.size == .slice) _p_23.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_23)) else _p_23,
                        else => _p_23,
                    };
                    break :blk_23 if (_off_23 >= 0) _mp_23 + @as(usize, @intCast(_off_23)) else _mp_23 - @as(usize, @abs(_off_23));
                }) + 2;
                const _off_22: isize = @intCast(2 * @as(i32, @intCast(item)));
                const _mp_22 = switch (@typeInfo(@TypeOf(_p_22))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_22.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_22)) else _p_22,
                    else => _p_22,
                };
                break :blk_22 if (_off_22 >= 0) _mp_22 + @as(usize, @intCast(_off_22)) else _mp_22 - @as(usize, @abs(_off_22));
            })));
            // "Once the glyph indexing operation is complete, the glyph ID at the indicated address
            // is checked. If it's not 0 (that is, if it's not the missing glyph), the value is added
            // to idDelta[i] to get the actual glyph ID to use."
            if (@as(i32, @intCast(index)) != 0) {
                index = @as(u16, @truncate(@as(u32, @bitCast((@as(i32, @intCast(index)) + @as(i32, @intCast(delta)))))));
            }
            return @as(i32, @intCast(index));
        }
    } else if (@as(i32, @intCast(format)) == 12 or @as(i32, @intCast(format)) == 13) {
        const ngroups: stbtt_uint32 = ttULONG(@ptrCast(data + @as(usize, @intCast(index_map)) + 12));
        var low: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var high: stbtt_int32 = zestDefaultInit(stbtt_int32);
        low = 0;
        high = @as(i32, @bitCast(ngroups));
        // Binary search the right group.
        while (low < high) {
            const mid: stbtt_int32 = low + ((high - low) >> 1);
            const start_char: stbtt_uint32 = ttULONG(@ptrCast((blk_26: {
                const _p_26 = data + @as(usize, @intCast(index_map)) + 16;
                const _off_26: isize = @intCast(mid * 12);
                const _mp_26 = switch (@typeInfo(@TypeOf(_p_26))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_26.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_26)) else _p_26,
                    else => _p_26,
                };
                break :blk_26 if (_off_26 >= 0) _mp_26 + @as(usize, @intCast(_off_26)) else _mp_26 - @as(usize, @abs(_off_26));
            })));
            const end_char: stbtt_uint32 = ttULONG(@ptrCast((blk_27: {
                const _p_27 = data + @as(usize, @intCast(index_map)) + 16;
                const _off_27: isize = @intCast(mid * 12);
                const _mp_27 = switch (@typeInfo(@TypeOf(_p_27))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_27.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_27)) else _p_27,
                    else => _p_27,
                };
                break :blk_27 if (_off_27 >= 0) _mp_27 + @as(usize, @intCast(_off_27)) else _mp_27 - @as(usize, @abs(_off_27));
            }) + 4));
            if (@as(u32, @bitCast(unicode_codepoint)) < start_char) {
                high = mid;
            } else if (@as(u32, @bitCast(unicode_codepoint)) > end_char) {
                low = mid + 1;
            } else {
                const start_glyph: stbtt_uint32 = ttULONG(@ptrCast((blk_28: {
                    const _p_28 = data + @as(usize, @intCast(index_map)) + 16;
                    const _off_28: isize = @intCast(mid * 12);
                    const _mp_28 = switch (@typeInfo(@TypeOf(_p_28))) {
                        .pointer => |_zpi| if (_zpi.size == .slice) _p_28.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_28)) else _p_28,
                        else => _p_28,
                    };
                    break :blk_28 if (_off_28 >= 0) _mp_28 + @as(usize, @intCast(_off_28)) else _mp_28 - @as(usize, @abs(_off_28));
                }) + 8));
                if (@as(i32, @intCast(format)) == 12) {
                    return @as(i32, @bitCast(start_glyph +% @as(u32, @bitCast(unicode_codepoint)) -% start_char));
                } else {
                    return @as(i32, @bitCast(start_glyph));
                }
            }
        }
        return 0;
    }
    // @TODO
    return 0;
}

pub fn stbtt_GetCodepointShape(info: ?*const stbtt_fontinfo, unicode_codepoint: i32, vertices: ?*?*stbtt_vertex) i32 {
    return stbtt_GetGlyphShape(info, stbtt_FindGlyphIndex(info, unicode_codepoint), vertices);
}

pub fn stbtt__GetGlyfOffset(info: ?*const stbtt_fontinfo, glyph_index: i32) i32 {
    var g1: i32 = 0;
    var g2: i32 = 0;
    if (glyph_index >= info.?.numGlyphs) {
        return -1;
    }
    if (info.?.indexToLocFormat >= 2) {
        return -1;
    }
    if (info.?.indexToLocFormat == 0) {
        g1 = info.?.glyf + @as(i32, @intCast(ttUSHORT(@ptrCast((blk_29: {
            const _p_29 = (blk_30: {
                const _p_30 = info.?.data;
                const _off_30: isize = @intCast(info.?.loca);
                const _mp_30 = switch (@typeInfo(@TypeOf(_p_30))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_30.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_30)) else _p_30,
                    else => _p_30,
                };
                break :blk_30 if (_off_30 >= 0) _mp_30 + @as(usize, @intCast(_off_30)) else _mp_30 - @as(usize, @abs(_off_30));
            });
            const _off_29: isize = @intCast(glyph_index * 2);
            const _mp_29 = switch (@typeInfo(@TypeOf(_p_29))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_29.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_29)) else _p_29,
                else => _p_29,
            };
            break :blk_29 if (_off_29 >= 0) _mp_29 + @as(usize, @intCast(_off_29)) else _mp_29 - @as(usize, @abs(_off_29));
        }))))) * 2;
        g2 = info.?.glyf + @as(i32, @intCast(ttUSHORT(@ptrCast((blk_31: {
            const _p_31 = (blk_32: {
                const _p_32 = info.?.data;
                const _off_32: isize = @intCast(info.?.loca);
                const _mp_32 = switch (@typeInfo(@TypeOf(_p_32))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_32.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_32)) else _p_32,
                    else => _p_32,
                };
                break :blk_32 if (_off_32 >= 0) _mp_32 + @as(usize, @intCast(_off_32)) else _mp_32 - @as(usize, @abs(_off_32));
            });
            const _off_31: isize = @intCast(glyph_index * 2);
            const _mp_31 = switch (@typeInfo(@TypeOf(_p_31))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_31.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_31)) else _p_31,
                else => _p_31,
            };
            break :blk_31 if (_off_31 >= 0) _mp_31 + @as(usize, @intCast(_off_31)) else _mp_31 - @as(usize, @abs(_off_31));
        }) + 2)))) * 2;
    } else {
        g1 = @as(i32, @bitCast(@as(u32, @bitCast(info.?.glyf)) +% ttULONG(@ptrCast((blk_33: {
            const _p_33 = (blk_34: {
                const _p_34 = info.?.data;
                const _off_34: isize = @intCast(info.?.loca);
                const _mp_34 = switch (@typeInfo(@TypeOf(_p_34))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_34.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_34)) else _p_34,
                    else => _p_34,
                };
                break :blk_34 if (_off_34 >= 0) _mp_34 + @as(usize, @intCast(_off_34)) else _mp_34 - @as(usize, @abs(_off_34));
            });
            const _off_33: isize = @intCast(glyph_index * 4);
            const _mp_33 = switch (@typeInfo(@TypeOf(_p_33))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_33.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_33)) else _p_33,
                else => _p_33,
            };
            break :blk_33 if (_off_33 >= 0) _mp_33 + @as(usize, @intCast(_off_33)) else _mp_33 - @as(usize, @abs(_off_33));
        })))));
        g2 = @as(i32, @bitCast(@as(u32, @bitCast(info.?.glyf)) +% ttULONG(@ptrCast((blk_35: {
            const _p_35 = (blk_36: {
                const _p_36 = info.?.data;
                const _off_36: isize = @intCast(info.?.loca);
                const _mp_36 = switch (@typeInfo(@TypeOf(_p_36))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_36.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_36)) else _p_36,
                    else => _p_36,
                };
                break :blk_36 if (_off_36 >= 0) _mp_36 + @as(usize, @intCast(_off_36)) else _mp_36 - @as(usize, @abs(_off_36));
            });
            const _off_35: isize = @intCast(glyph_index * 4);
            const _mp_35 = switch (@typeInfo(@TypeOf(_p_35))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_35.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_35)) else _p_35,
                else => _p_35,
            };
            break :blk_35 if (_off_35 >= 0) _mp_35 + @as(usize, @intCast(_off_35)) else _mp_35 - @as(usize, @abs(_off_35));
        }) + 4))));
    }
    return if (g1 == g2) -1 else g1;
}

pub fn stbtt_GetGlyphBox(info: ?*const stbtt_fontinfo, glyph_index: i32, x0: ?*i32, y0: ?*i32, x1: ?*i32, y1: ?*i32) i32 {
    if ((info.?.cff.size) != 0) {
        return stbtt__GetGlyphInfoT2(info, glyph_index, x0, y0, x1, y1);
    } else {
        const g: i32 = stbtt__GetGlyfOffset(info, glyph_index);
        if (g < 0) {
            return 0;
        }
        if ((x0) != null) {
            x0.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_37: {
                const _p_37 = info.?.data;
                const _off_37: isize = @intCast(g);
                const _mp_37 = switch (@typeInfo(@TypeOf(_p_37))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_37.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_37)) else _p_37,
                    else => _p_37,
                };
                break :blk_37 if (_off_37 >= 0) _mp_37 + @as(usize, @intCast(_off_37)) else _mp_37 - @as(usize, @abs(_off_37));
            }) + 2))));
        }
        if ((y0) != null) {
            y0.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_38: {
                const _p_38 = info.?.data;
                const _off_38: isize = @intCast(g);
                const _mp_38 = switch (@typeInfo(@TypeOf(_p_38))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_38.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_38)) else _p_38,
                    else => _p_38,
                };
                break :blk_38 if (_off_38 >= 0) _mp_38 + @as(usize, @intCast(_off_38)) else _mp_38 - @as(usize, @abs(_off_38));
            }) + 4))));
        }
        if ((x1) != null) {
            x1.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_39: {
                const _p_39 = info.?.data;
                const _off_39: isize = @intCast(g);
                const _mp_39 = switch (@typeInfo(@TypeOf(_p_39))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_39.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_39)) else _p_39,
                    else => _p_39,
                };
                break :blk_39 if (_off_39 >= 0) _mp_39 + @as(usize, @intCast(_off_39)) else _mp_39 - @as(usize, @abs(_off_39));
            }) + 6))));
        }
        if ((y1) != null) {
            y1.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_40: {
                const _p_40 = info.?.data;
                const _off_40: isize = @intCast(g);
                const _mp_40 = switch (@typeInfo(@TypeOf(_p_40))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_40.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_40)) else _p_40,
                    else => _p_40,
                };
                break :blk_40 if (_off_40 >= 0) _mp_40 + @as(usize, @intCast(_off_40)) else _mp_40 - @as(usize, @abs(_off_40));
            }) + 8))));
        }
    }
    return 1;
}

pub fn stbtt_GetCodepointBox(info: ?*const stbtt_fontinfo, codepoint: i32, x0: ?*i32, y0: ?*i32, x1: ?*i32, y1: ?*i32) i32 {
    return stbtt_GetGlyphBox(info, stbtt_FindGlyphIndex(info, codepoint), x0, y0, x1, y1);
}

pub fn stbtt_IsGlyphEmpty(info: ?*const stbtt_fontinfo, glyph_index: i32) i32 {
    var numberOfContours: stbtt_int16 = zestDefaultInit(stbtt_int16);
    var g: i32 = 0;
    if ((info.?.cff.size) != 0) {
        return @as(i32, @intFromBool(stbtt__GetGlyphInfoT2(info, glyph_index, null, null, null, null) == 0));
    }
    g = stbtt__GetGlyfOffset(info, glyph_index);
    if (g < 0) {
        return 1;
    }
    numberOfContours = ttSHORT(@ptrCast((blk_41: {
        const _p_41 = info.?.data;
        const _off_41: isize = @intCast(g);
        const _mp_41 = switch (@typeInfo(@TypeOf(_p_41))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_41.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_41)) else _p_41,
            else => _p_41,
        };
        break :blk_41 if (_off_41 >= 0) _mp_41 + @as(usize, @intCast(_off_41)) else _mp_41 - @as(usize, @abs(_off_41));
    })));
    return @as(i32, @intFromBool(@as(i32, @intCast(numberOfContours)) == 0));
}

pub fn stbtt__close_shape(vertices: [*]stbtt_vertex, num_vertices_arg: i32, was_off: i32, start_off: i32, sx: stbtt_int32, sy: stbtt_int32, scx: stbtt_int32, scy: stbtt_int32, cx: stbtt_int32, cy: stbtt_int32) i32 {
    var num_vertices = num_vertices_arg;
    if ((start_off) != 0) {
        if ((was_off) != 0) {
            stbtt_setvertex(&vertices[
                @as(usize, @intCast((blk_42: {
                    const _old = num_vertices;
                    num_vertices += 1;
                    break :blk_42 _old;
                })))
            ], @as(u8, @truncate(@as(u32, @bitCast(STBTT_vcurve)))), (cx + scx) >> 1, (cy + scy) >> 1, cx, cy);
        }
        stbtt_setvertex(&vertices[
            @as(usize, @intCast((blk_43: {
                const _old = num_vertices;
                num_vertices += 1;
                break :blk_43 _old;
            })))
        ], @as(u8, @truncate(@as(u32, @bitCast(STBTT_vcurve)))), sx, sy, scx, scy);
    } else {
        if ((was_off) != 0) {
            stbtt_setvertex(&vertices[
                @as(usize, @intCast((blk_44: {
                    const _old = num_vertices;
                    num_vertices += 1;
                    break :blk_44 _old;
                })))
            ], @as(u8, @truncate(@as(u32, @bitCast(STBTT_vcurve)))), sx, sy, cx, cy);
        } else {
            stbtt_setvertex(&vertices[
                @as(usize, @intCast((blk_45: {
                    const _old = num_vertices;
                    num_vertices += 1;
                    break :blk_45 _old;
                })))
            ], @as(u8, @truncate(@as(u32, @bitCast(STBTT_vline)))), sx, sy, 0, 0);
        }
    }
    return num_vertices;
}

pub fn stbtt__GetGlyphShapeTT(info: ?*const stbtt_fontinfo, glyph_index: i32, pvertices: ?*?*stbtt_vertex) i32 {
    var numberOfContours: stbtt_int16 = zestDefaultInit(stbtt_int16);
    var endPtsOfContours: [*]stbtt_uint8 = undefined;
    const data: [*]stbtt_uint8 = info.?.data;
    var vertices: ?[*]stbtt_vertex = null;
    var num_vertices: i32 = 0;
    const g: i32 = stbtt__GetGlyfOffset(info, glyph_index);
    pvertices.?.* = null;
    if (g < 0) {
        return 0;
    }
    numberOfContours = ttSHORT(@ptrCast((blk_46: {
        const _p_46 = data;
        const _off_46: isize = @intCast(g);
        const _mp_46 = switch (@typeInfo(@TypeOf(_p_46))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_46.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_46)) else _p_46,
            else => _p_46,
        };
        break :blk_46 if (_off_46 >= 0) _mp_46 + @as(usize, @intCast(_off_46)) else _mp_46 - @as(usize, @abs(_off_46));
    })));
    if (@as(i32, @intCast(numberOfContours)) > 0) {
        var flags: stbtt_uint8 = 0;
        var flagcount: stbtt_uint8 = zestDefaultInit(stbtt_uint8);
        var ins: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var i: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var j: stbtt_int32 = 0;
        var m: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var n: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var next_move: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var was_off: stbtt_int32 = 0;
        var off: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var start_off: stbtt_int32 = 0;
        var x: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var y: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var cx: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var cy: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var sx: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var sy: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var scx: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var scy: stbtt_int32 = zestDefaultInit(stbtt_int32);
        var points: [*]stbtt_uint8 = undefined;
        endPtsOfContours = ((blk_47: {
            const _p_47 = data;
            const _off_47: isize = @intCast(g);
            const _mp_47 = switch (@typeInfo(@TypeOf(_p_47))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_47.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_47)) else _p_47,
                else => _p_47,
            };
            break :blk_47 if (_off_47 >= 0) _mp_47 + @as(usize, @intCast(_off_47)) else _mp_47 - @as(usize, @abs(_off_47));
        }) + 10);
        ins = @as(i32, @intCast(ttUSHORT(@ptrCast((blk_48: {
            const _p_48 = (blk_49: {
                const _p_49 = data;
                const _off_49: isize = @intCast(g);
                const _mp_49 = switch (@typeInfo(@TypeOf(_p_49))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_49.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_49)) else _p_49,
                    else => _p_49,
                };
                break :blk_49 if (_off_49 >= 0) _mp_49 + @as(usize, @intCast(_off_49)) else _mp_49 - @as(usize, @abs(_off_49));
            }) + 10;
            const _off_48: isize = @intCast(@as(i32, @intCast(numberOfContours)) * 2);
            const _mp_48 = switch (@typeInfo(@TypeOf(_p_48))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_48.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_48)) else _p_48,
                else => _p_48,
            };
            break :blk_48 if (_off_48 >= 0) _mp_48 + @as(usize, @intCast(_off_48)) else _mp_48 - @as(usize, @abs(_off_48));
        })))));
        points = (blk_50: {
            const _p_50 = (blk_51: {
                const _p_51 = (blk_52: {
                    const _p_52 = data;
                    const _off_52: isize = @intCast(g);
                    const _mp_52 = switch (@typeInfo(@TypeOf(_p_52))) {
                        .pointer => |_zpi| if (_zpi.size == .slice) _p_52.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_52)) else _p_52,
                        else => _p_52,
                    };
                    break :blk_52 if (_off_52 >= 0) _mp_52 + @as(usize, @intCast(_off_52)) else _mp_52 - @as(usize, @abs(_off_52));
                }) + 10;
                const _off_51: isize = @intCast(@as(i32, @intCast(numberOfContours)) * 2);
                const _mp_51 = switch (@typeInfo(@TypeOf(_p_51))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_51.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_51)) else _p_51,
                    else => _p_51,
                };
                break :blk_51 if (_off_51 >= 0) _mp_51 + @as(usize, @intCast(_off_51)) else _mp_51 - @as(usize, @abs(_off_51));
            }) + 2;
            const _off_50: isize = @intCast(ins);
            const _mp_50 = switch (@typeInfo(@TypeOf(_p_50))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_50.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_50)) else _p_50,
                else => _p_50,
            };
            break :blk_50 if (_off_50 >= 0) _mp_50 + @as(usize, @intCast(_off_50)) else _mp_50 - @as(usize, @abs(_off_50));
        });
        n = 1 + @as(i32, @intCast(ttUSHORT(@ptrCast((blk_53: {
            const _p_53 = endPtsOfContours;
            const _off_53: isize = @intCast(@as(i32, @intCast(numberOfContours)) * 2);
            const _mp_53 = switch (@typeInfo(@TypeOf(_p_53))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_53.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_53)) else _p_53,
                else => _p_53,
            };
            break :blk_53 if (_off_53 >= 0) _mp_53 + @as(usize, @intCast(_off_53)) else _mp_53 - @as(usize, @abs(_off_53));
        }) - 2))));
        m = n + 2 * @as(i32, @intCast(numberOfContours));
        vertices = @as(?[*]stbtt_vertex, @ptrCast(@alignCast(((blk_54: {
            _ = (info.?.userdata);
            break :blk_54 malloc(@as(usize, @bitCast(@as(isize, @intCast(m)))) *% @sizeOf(stbtt_vertex));
        })))));
        if (vertices == null) {
            return 0;
        }
        next_move = 0;
        flagcount = 0;
        off = m - n;
        {
            i = 0;
            while (i < n) : (i += 1) {
                if (@as(i32, @intCast(flagcount)) == 0) {
                    flags = ((blk_55: {
                        const _old = points;
                        points += 1;
                        break :blk_55 _old;
                    }))[0];
                    if ((@as(i32, @intCast(flags)) & 8) != 0) {
                        flagcount = ((blk_56: {
                            const _old = points;
                            points += 1;
                            break :blk_56 _old;
                        }))[0];
                    }
                } else {
                    flagcount -%= 1;
                }
                vertices.?[@as(usize, @intCast(off + i))].type = flags;
            }
        }
        // now load x coordinates
        x = 0;
        {
            i = 0;
            while (i < n) : (i += 1) {
                flags = vertices.?[@as(usize, @intCast(off + i))].type;
                if ((@as(i32, @intCast(flags)) & 2) != 0) {
                    const dx: stbtt_int16 = @as(i16, @intCast(((blk_57: {
                        const _old = points;
                        points += 1;
                        break :blk_57 _old;
                    }))[0]));
                    x += if (((@as(i32, @intCast(flags)) & 16)) != 0) @as(i32, @intCast(dx)) else -@as(i32, @intCast(dx));
                } else {
                    if (!(((@as(i32, @intCast(flags)) & 16)) != 0)) {
                        x = x + @as(i32, @intCast(@as(i16, @truncate((@as(i32, @intCast(points[0])) * 256 + @as(i32, @intCast(points[1])))))));
                        points += 2;
                    }
                }
                vertices.?[@as(usize, @intCast(off + i))].x = @as(i16, @truncate(x));
            }
        }
        // now load y coordinates
        y = 0;
        {
            i = 0;
            while (i < n) : (i += 1) {
                flags = vertices.?[@as(usize, @intCast(off + i))].type;
                if ((@as(i32, @intCast(flags)) & 4) != 0) {
                    const dy: stbtt_int16 = @as(i16, @intCast(((blk_58: {
                        const _old = points;
                        points += 1;
                        break :blk_58 _old;
                    }))[0]));
                    y += if (((@as(i32, @intCast(flags)) & 32)) != 0) @as(i32, @intCast(dy)) else -@as(i32, @intCast(dy));
                } else {
                    if (!(((@as(i32, @intCast(flags)) & 32)) != 0)) {
                        y = y + @as(i32, @intCast(@as(i16, @truncate((@as(i32, @intCast(points[0])) * 256 + @as(i32, @intCast(points[1])))))));
                        points += 2;
                    }
                }
                vertices.?[@as(usize, @intCast(off + i))].y = @as(i16, @truncate(y));
            }
        }
        // now convert them to our format
        num_vertices = 0;
        scy = 0;
        scx = scy;
        cy = scx;
        cx = cy;
        sy = cx;
        sx = sy;
        {
            i = 0;
            while (i < n) : (i += 1) {
                flags = vertices.?[@as(usize, @intCast(off + i))].type;
                x = @as(i32, @intCast(vertices.?[@as(usize, @intCast(off + i))].x));
                y = @as(i32, @intCast(vertices.?[@as(usize, @intCast(off + i))].y));
                if (next_move == i) {
                    if (i != 0) {
                        num_vertices = stbtt__close_shape(vertices.?, num_vertices, was_off, start_off, sx, sy, scx, scy, cx, cy);
                    }
                    // now start the new one... avoid looking ahead if we're at the end of a contour
                    start_off = @as(i32, @intFromBool(!(((@as(i32, @intCast(flags)) & 1)) != 0) and i < @as(i32, @intCast(ttUSHORT(@ptrCast((blk_59: {
                        const _p_59 = endPtsOfContours;
                        const _off_59: isize = @intCast(j * 2);
                        const _mp_59 = switch (@typeInfo(@TypeOf(_p_59))) {
                            .pointer => |_zpi| if (_zpi.size == .slice) _p_59.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_59)) else _p_59,
                            else => _p_59,
                        };
                        break :blk_59 if (_off_59 >= 0) _mp_59 + @as(usize, @intCast(_off_59)) else _mp_59 - @as(usize, @abs(_off_59));
                    })))))));
                    if ((start_off) != 0) {
                        // if we start off with an off-curve point, then when we need to find a point on the curve
                        // where we can start, and we need to save some state for when we wraparound.
                        scx = x;
                        scy = y;
                        if (!(((@as(i32, @intCast(vertices.?[@as(usize, @intCast(off + i + 1))].type)) & 1)) != 0)) {
                            // next point is also a curve point, so interpolate an on-point curve
                            sx = (x + @as(i32, @intCast(vertices.?[@as(usize, @intCast(off + i + 1))].x))) >> 1;
                            sy = (y + @as(i32, @intCast(vertices.?[@as(usize, @intCast(off + i + 1))].y))) >> 1;
                        } else {
                            // otherwise just use the next point as our start point
                            sx = @as(i32, @intCast(vertices.?[@as(usize, @intCast(off + i + 1))].x));
                            sy = @as(i32, @intCast(vertices.?[@as(usize, @intCast(off + i + 1))].y));
                            i += 1;
                        }
                    } else {
                        sx = x;
                        sy = y;
                    }
                    stbtt_setvertex(&vertices.?[
                        @as(usize, @intCast((blk_60: {
                            const _old = num_vertices;
                            num_vertices += 1;
                            break :blk_60 _old;
                        })))
                    ], @as(u8, @truncate(@as(u32, @bitCast(STBTT_vmove)))), sx, sy, 0, 0);
                    was_off = 0;
                    next_move = 1 + @as(i32, @intCast(ttUSHORT(@ptrCast((blk_61: {
                        const _p_61 = endPtsOfContours;
                        const _off_61: isize = @intCast(j * 2);
                        const _mp_61 = switch (@typeInfo(@TypeOf(_p_61))) {
                            .pointer => |_zpi| if (_zpi.size == .slice) _p_61.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_61)) else _p_61,
                            else => _p_61,
                        };
                        break :blk_61 if (_off_61 >= 0) _mp_61 + @as(usize, @intCast(_off_61)) else _mp_61 - @as(usize, @abs(_off_61));
                    })))));
                    j += 1;
                } else {
                    if (!(((@as(i32, @intCast(flags)) & 1)) != 0)) {
                        if ((was_off) != 0) {
                            stbtt_setvertex(&vertices.?[
                                @as(usize, @intCast((blk_62: {
                                    const _old = num_vertices;
                                    num_vertices += 1;
                                    break :blk_62 _old;
                                })))
                            ], @as(u8, @truncate(@as(u32, @bitCast(STBTT_vcurve)))), (cx + x) >> 1, (cy + y) >> 1, cx, cy);
                        }
                        cx = x;
                        cy = y;
                        was_off = 1;
                    } else {
                        if ((was_off) != 0) {
                            stbtt_setvertex(&vertices.?[
                                @as(usize, @intCast((blk_63: {
                                    const _old = num_vertices;
                                    num_vertices += 1;
                                    break :blk_63 _old;
                                })))
                            ], @as(u8, @truncate(@as(u32, @bitCast(STBTT_vcurve)))), x, y, cx, cy);
                        } else {
                            stbtt_setvertex(&vertices.?[
                                @as(usize, @intCast((blk_64: {
                                    const _old = num_vertices;
                                    num_vertices += 1;
                                    break :blk_64 _old;
                                })))
                            ], @as(u8, @truncate(@as(u32, @bitCast(STBTT_vline)))), x, y, 0, 0);
                        }
                        was_off = 0;
                    }
                }
            }
        }
        num_vertices = stbtt__close_shape(vertices.?, num_vertices, was_off, start_off, sx, sy, scx, scy, cx, cy);
    } else if (@as(i32, @intCast(numberOfContours)) < 0) {
        // Compound shapes.
        var more: i32 = 1;
        var comp: [*]stbtt_uint8 = @ptrCast(@alignCast((blk_65: {
            const _p_65 = data;
            const _off_65: isize = @intCast(g);
            const _mp_65 = switch (@typeInfo(@TypeOf(_p_65))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_65.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_65)) else _p_65,
                else => _p_65,
            };
            break :blk_65 if (_off_65 >= 0) _mp_65 + @as(usize, @intCast(_off_65)) else _mp_65 - @as(usize, @abs(_off_65));
        }) + 10));
        num_vertices = 0;
        vertices = null;
        while ((more) != 0) {
            var flags: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
            var gidx: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
            var comp_num_verts: i32 = 0;
            var i: i32 = 0;
            var comp_verts: ?[*]stbtt_vertex = null;
            var tmp: ?[*]stbtt_vertex = null;
            var mtx: [6]f32 = .{ 1.0, 0.0, 0.0, 1.0, 0.0, 0.0 };
            var m: f32 = 0.0;
            var n: f32 = 0.0;
            flags = @as(u16, @bitCast(ttSHORT(comp)));
            comp += 2;
            gidx = @as(u16, @bitCast(ttSHORT(comp)));
            comp += 2;
            if ((@as(i32, @intCast(flags)) & 2) != 0) {
                if ((@as(i32, @intCast(flags)) & 1) != 0) {
                    mtx[4] = @as(f32, @floatFromInt(ttSHORT(comp)));
                    comp += 2;
                    mtx[5] = @as(f32, @floatFromInt(ttSHORT(comp)));
                    comp += 2;
                } else {
                    mtx[4] = @as(f32, @floatFromInt((@as(?*stbtt_int8, @ptrCast(@alignCast((comp)))).?.*)));
                    comp += 1;
                    mtx[5] = @as(f32, @floatFromInt((@as(?*stbtt_int8, @ptrCast(@alignCast((comp)))).?.*)));
                    comp += 1;
                }
            } else {
                // @TODO handle matching point
            }
            if ((@as(i32, @intCast(flags)) & (@as(i32, 1) << 3)) != 0) {
                mtx[3] = @as(f32, @floatFromInt(@as(i32, @intCast(ttSHORT(comp))))) / 16384.0;
                {
                    const _rhs_66: @TypeOf(mtx[0]) = mtx[3];
                    mtx[0] = _rhs_66;
                }
                comp += 2;
                mtx[2] = 0.0;
                {
                    const _rhs_67: @TypeOf(mtx[1]) = mtx[2];
                    mtx[1] = _rhs_67;
                }
            } else if ((@as(i32, @intCast(flags)) & (@as(i32, 1) << 6)) != 0) {
                mtx[0] = @as(f32, @floatFromInt(@as(i32, @intCast(ttSHORT(comp))))) / 16384.0;
                comp += 2;
                mtx[2] = 0.0;
                {
                    const _rhs_68: @TypeOf(mtx[1]) = mtx[2];
                    mtx[1] = _rhs_68;
                }
                mtx[3] = @as(f32, @floatFromInt(@as(i32, @intCast(ttSHORT(comp))))) / 16384.0;
                comp += 2;
            } else if ((@as(i32, @intCast(flags)) & (@as(i32, 1) << 7)) != 0) {
                mtx[0] = @as(f32, @floatFromInt(@as(i32, @intCast(ttSHORT(comp))))) / 16384.0;
                comp += 2;
                mtx[1] = @as(f32, @floatFromInt(@as(i32, @intCast(ttSHORT(comp))))) / 16384.0;
                comp += 2;
                mtx[2] = @as(f32, @floatFromInt(@as(i32, @intCast(ttSHORT(comp))))) / 16384.0;
                comp += 2;
                mtx[3] = @as(f32, @floatFromInt(@as(i32, @intCast(ttSHORT(comp))))) / 16384.0;
                comp += 2;
            }
            // Find transformation scales. Per TrueType spec, these are used
            // ONLY to rescale the offsets (mtx[4], mtx[5]) when
            // SCALED_COMPONENT_OFFSET (flag bit 11, 0x800) is set. They must
            // NOT scale the linear part of the transform — doing so squares
            // the scale factor and is the cause of composite sub-components
            // rendering at wrong sizes in COLR emoji fonts (OpenMoji, Noto
            // Color Emoji, Microsoft Fluent Emoji).
            m = @as(f32, @floatCast(@sqrt(@as(f64, @floatCast(mtx[0] * mtx[0] + mtx[1] * mtx[1])))));
            n = @as(f32, @floatCast(@sqrt(@as(f64, @floatCast(mtx[2] * mtx[2] + mtx[3] * mtx[3])))));
            // Default: UNSCALED offsets (Microsoft convention; matches modern
            // font tooling). Only SCALED_COMPONENT_OFFSET (bit 11) set without
            // UNSCALED_COMPONENT_OFFSET (bit 12) triggers the offset rescale.
            if (((@as(i32, @intCast(flags)) & (@as(i32, 1) << 11))) != 0 and !(((@as(i32, @intCast(flags)) & (@as(i32, 1) << 12))) != 0)) {
                mtx[4] *= m;
                mtx[5] *= n;
            }
            // Get indexed glyph.
            comp_num_verts = stbtt_GetGlyphShape(info, @as(i32, @intCast(gidx)), @ptrCast(&comp_verts));
            if (comp_num_verts > 0) {
                // Transform vertices: v' = M·v + t. No double-scaling.
                {
                    i = 0;
                    while (i < comp_num_verts) : (i += 1) {
                        const v: ?*stbtt_vertex = &comp_verts.?[@as(usize, @intCast(i))];
                        var x: i16 = 0;
                        var y: i16 = 0;
                        x = v.?.x;
                        y = v.?.y;
                        v.?.x = @as(i16, @intFromFloat((mtx[0] * @as(f32, @floatFromInt(@as(i32, @intCast(x)))) + mtx[2] * @as(f32, @floatFromInt(@as(i32, @intCast(y)))) + mtx[4])));
                        v.?.y = @as(i16, @intFromFloat((mtx[1] * @as(f32, @floatFromInt(@as(i32, @intCast(x)))) + mtx[3] * @as(f32, @floatFromInt(@as(i32, @intCast(y)))) + mtx[5])));
                        x = v.?.cx;
                        y = v.?.cy;
                        v.?.cx = @as(i16, @intFromFloat((mtx[0] * @as(f32, @floatFromInt(@as(i32, @intCast(x)))) + mtx[2] * @as(f32, @floatFromInt(@as(i32, @intCast(y)))) + mtx[4])));
                        v.?.cy = @as(i16, @intFromFloat((mtx[1] * @as(f32, @floatFromInt(@as(i32, @intCast(x)))) + mtx[3] * @as(f32, @floatFromInt(@as(i32, @intCast(y)))) + mtx[5])));
                    }
                }
                // Append vertices.
                tmp = @as(?[*]stbtt_vertex, @ptrCast(@alignCast(((blk_69: {
                    _ = (info.?.userdata);
                    break :blk_69 malloc(@as(usize, @bitCast(@as(isize, @intCast((num_vertices + comp_num_verts))))) *% @sizeOf(stbtt_vertex));
                })))));
                if (!((tmp) != null)) {
                    if ((vertices) != null) {
                        _ = (info.?.userdata);
                        free(@ptrCast(@as(?*anyopaque, @ptrCast(vertices))));
                    }
                    if ((comp_verts) != null) {
                        _ = (info.?.userdata);
                        free(@ptrCast(@as(?*anyopaque, @ptrCast(comp_verts))));
                    }
                    return 0;
                }
                if (num_vertices > 0 and (vertices) != null) {
                    @memcpy(tmp.?[0..@as(usize, @bitCast(@as(isize, @intCast(num_vertices))))], vertices.?[0..@as(usize, @bitCast(@as(isize, @intCast(num_vertices))))]);
                }
                @memcpy(((blk_70: {
                    const _p_70 = (tmp).?;
                    const _off_70: isize = @intCast(num_vertices);
                    const _mp_70 = switch (@typeInfo(@TypeOf(_p_70))) {
                        .pointer => |_zpi| if (_zpi.size == .slice) _p_70.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_70)) else _p_70,
                        else => _p_70,
                    };
                    break :blk_70 if (_off_70 >= 0) _mp_70 + @as(usize, @intCast(_off_70)) else _mp_70 - @as(usize, @abs(_off_70));
                }))[0..@as(usize, @bitCast(@as(isize, @intCast(comp_num_verts))))], comp_verts.?[0..@as(usize, @bitCast(@as(isize, @intCast(comp_num_verts))))]);
                if ((vertices) != null) {
                    _ = (info.?.userdata);
                    free(@ptrCast(@as(?*anyopaque, @ptrCast(vertices))));
                }
                vertices = tmp;
                _ = (info.?.userdata);
                free(@ptrCast(@as(?*anyopaque, @ptrCast(comp_verts))));
                num_vertices += comp_num_verts;
            }
            // More components ?
            more = @as(i32, @intCast(flags)) & (@as(i32, 1) << 5);
        }
    } else {}
    pvertices.?.* = @ptrCast(vertices);
    return num_vertices;
}

pub const stbtt__csctx = struct {
    bounds: i32,
    started: i32,
    first_x: f32,
    first_y: f32,
    x: f32,
    y: f32,
    min_x: stbtt_int32,
    max_x: stbtt_int32,
    min_y: stbtt_int32,
    max_y: stbtt_int32,
    pvertices: ?[*]stbtt_vertex,
    num_vertices: i32,

    const Self = @This();
};

pub fn stbtt__track_vertex(c: ?*stbtt__csctx, x: stbtt_int32, y: stbtt_int32) void {
    if (x > c.?.max_x or !((c.?.started) != 0)) {
        c.?.max_x = x;
    }
    if (y > c.?.max_y or !((c.?.started) != 0)) {
        c.?.max_y = y;
    }
    if (x < c.?.min_x or !((c.?.started) != 0)) {
        c.?.min_x = x;
    }
    if (y < c.?.min_y or !((c.?.started) != 0)) {
        c.?.min_y = y;
    }
    c.?.started = 1;
}

pub fn stbtt__csctx_v(c: ?*stbtt__csctx, @"type": stbtt_uint8, x: stbtt_int32, y: stbtt_int32, cx: stbtt_int32, cy: stbtt_int32, cx1: stbtt_int32, cy1: stbtt_int32) void {
    if ((c.?.bounds) != 0) {
        stbtt__track_vertex(c, x, y);
        if (@as(i32, @intCast(@"type")) == STBTT_vcubic) {
            stbtt__track_vertex(c, cx, cy);
            stbtt__track_vertex(c, cx1, cy1);
        }
    } else {
        stbtt_setvertex(&c.?.pvertices.?[@as(usize, @intCast(c.?.num_vertices))], @"type", x, y, cx, cy);
        c.?.pvertices.?[@as(usize, @intCast(c.?.num_vertices))].cx1 = @as(i16, @truncate(cx1));
        c.?.pvertices.?[@as(usize, @intCast(c.?.num_vertices))].cy1 = @as(i16, @truncate(cy1));
    }
    c.?.num_vertices += 1;
}

pub fn stbtt__csctx_close_shape(ctx: ?*stbtt__csctx) void {
    if (ctx.?.first_x != ctx.?.x or ctx.?.first_y != ctx.?.y) {
        stbtt__csctx_v(ctx, @as(u8, @truncate(@as(u32, @bitCast(STBTT_vline)))), @as(i32, @intFromFloat(ctx.?.first_x)), @as(i32, @intFromFloat(ctx.?.first_y)), 0, 0, 0, 0);
    }
}

pub fn stbtt__csctx_rmove_to(ctx: ?*stbtt__csctx, dx: f32, dy: f32) void {
    stbtt__csctx_close_shape(ctx);
    ctx.?.x = ctx.?.x + dx;
    ctx.?.first_x = ctx.?.x;
    ctx.?.y = ctx.?.y + dy;
    ctx.?.first_y = ctx.?.y;
    stbtt__csctx_v(ctx, @as(u8, @truncate(@as(u32, @bitCast(STBTT_vmove)))), @as(i32, @intFromFloat(ctx.?.x)), @as(i32, @intFromFloat(ctx.?.y)), 0, 0, 0, 0);
}

pub fn stbtt__csctx_rline_to(ctx: ?*stbtt__csctx, dx: f32, dy: f32) void {
    ctx.?.x += dx;
    ctx.?.y += dy;
    stbtt__csctx_v(ctx, @as(u8, @truncate(@as(u32, @bitCast(STBTT_vline)))), @as(i32, @intFromFloat(ctx.?.x)), @as(i32, @intFromFloat(ctx.?.y)), 0, 0, 0, 0);
}

pub fn stbtt__csctx_rccurve_to(ctx: ?*stbtt__csctx, dx1: f32, dy1: f32, dx2: f32, dy2: f32, dx3: f32, dy3: f32) void {
    const cx1: f32 = ctx.?.x + dx1;
    const cy1: f32 = ctx.?.y + dy1;
    const cx2: f32 = cx1 + dx2;
    const cy2: f32 = cy1 + dy2;
    ctx.?.x = cx2 + dx3;
    ctx.?.y = cy2 + dy3;
    stbtt__csctx_v(ctx, @as(u8, @truncate(@as(u32, @bitCast(STBTT_vcubic)))), @as(i32, @intFromFloat(ctx.?.x)), @as(i32, @intFromFloat(ctx.?.y)), @as(i32, @intFromFloat(cx1)), @as(i32, @intFromFloat(cy1)), @as(i32, @intFromFloat(cx2)), @as(i32, @intFromFloat(cy2)));
}

pub fn stbtt__get_subr(idx_arg: stbtt__buf, n_arg: i32) stbtt__buf {
    var idx = idx_arg;
    var n = n_arg;
    const count: i32 = stbtt__cff_index_count(&idx);
    var bias: i32 = 107;
    if (count >= 33900) {
        bias = 32768;
    } else if (count >= 1240) {
        bias = 1131;
    }
    n += bias;
    if (n < 0 or n >= count) {
        return stbtt__new_buf(null, 0);
    }
    return stbtt__cff_index_get(idx, n);
}

pub fn stbtt__cid_get_glyph_subrs(info: ?*const stbtt_fontinfo, glyph_index: i32) stbtt__buf {
    var fdselect: stbtt__buf = info.?.fdselect;
    var nranges: i32 = 0;
    var start: i32 = 0;
    var end: i32 = 0;
    var v: i32 = 0;
    var fmt: i32 = 0;
    var fdselector: i32 = -1;
    var i: i32 = 0;
    stbtt__buf_seek(&fdselect, 0);
    fmt = @as(i32, @intCast(stbtt__buf_get8(&fdselect)));
    if (fmt == 0) {
        // untested
        stbtt__buf_skip(&fdselect, glyph_index);
        fdselector = @as(i32, @intCast(stbtt__buf_get8(&fdselect)));
    } else if (fmt == 3) {
        nranges = @as(i32, @bitCast(stbtt__buf_get((&fdselect), 2)));
        start = @as(i32, @bitCast(stbtt__buf_get((&fdselect), 2)));
        {
            i = 0;
            while (i < nranges) : (i += 1) {
                v = @as(i32, @intCast(stbtt__buf_get8(&fdselect)));
                end = @as(i32, @bitCast(stbtt__buf_get((&fdselect), 2)));
                if (glyph_index >= start and glyph_index < end) {
                    fdselector = v;
                    break;
                }
                start = end;
            }
        }
    }
    if (fdselector == -1) {
        return stbtt__new_buf(null, 0);
    }
    return stbtt__get_subrs(info.?.cff, stbtt__cff_index_get(info.?.fontdicts, fdselector));
}

pub fn stbtt__run_charstring(info: ?*const stbtt_fontinfo, glyph_index: i32, c: ?*stbtt__csctx) i32 {
    var in_header: i32 = 1;
    var maskbits: i32 = 0;
    var subr_stack_height: i32 = 0;
    var sp: i32 = 0;
    var v: i32 = 0;
    var i: i32 = 0;
    var b0: i32 = 0;
    var has_subrs: i32 = 0;
    var clear_stack: i32 = 0;
    var s: [48]f32 = @splat(0.0);
    var subr_stack: [10]stbtt__buf = zestDefaultInit([10]stbtt__buf);
    var subrs: stbtt__buf = info.?.subrs;
    var b: stbtt__buf = zestDefaultInit(stbtt__buf);
    var f: f32 = 0.0;
    // this currently ignores the initial width value, which isn't needed if we have hmtx
    b = stbtt__cff_index_get(info.?.charstrings, glyph_index);
    while (b.cursor < b.size) {
        i = 0;
        clear_stack = 1;
        b0 = @as(i32, @intCast(stbtt__buf_get8(&b)));
        sw_loop_0: switch (b0) {
            19, 20 => {
                if ((in_header) != 0) {
                    maskbits += (@divTrunc(sp, 2));
                }
                in_header = 0;
                stbtt__buf_skip(&b, @divTrunc((maskbits + 7), 8));
            },
            1, 3, 18, 23 => {
                maskbits += (@divTrunc(sp, 2));
            },
            21 => {
                in_header = 0;
                if (sp < 2) {
                    return (0);
                }
                stbtt__csctx_rmove_to(c, s[@as(usize, @intCast(sp - 2))], s[@as(usize, @intCast(sp - 1))]);
            },
            4 => {
                in_header = 0;
                if (sp < 1) {
                    return (0);
                }
                stbtt__csctx_rmove_to(c, 0.0, s[@as(usize, @intCast(sp - 1))]);
            },
            22 => {
                in_header = 0;
                if (sp < 1) {
                    return (0);
                }
                stbtt__csctx_rmove_to(c, s[@as(usize, @intCast(sp - 1))], 0.0);
            },
            5 => {
                if (sp < 2) {
                    return (0);
                }
                while (i + 1 < sp) : (i += 2) {
                    stbtt__csctx_rline_to(c, s[@as(usize, @intCast(i))], s[@as(usize, @intCast(i + 1))]);
                }
            },
            7 => {
                if (sp < 1) {
                    return (0);
                }
                // TODO(control-flow): unstructured C++ `goto` requires refactoring to labeled break/continue
                if (true) @panic("unsupported C++ goto");
                continue :sw_loop_0 6;
            },
            6 => {
                if (sp < 1) {
                    return (0);
                }
                while (true) {
                    if (i >= sp) {
                        break;
                    }
                    stbtt__csctx_rline_to(c, s[@as(usize, @intCast(i))], 0.0);
                    i += 1;
                    if (i >= sp) {
                        break;
                    }
                    stbtt__csctx_rline_to(c, 0.0, s[@as(usize, @intCast(i))]);
                    i += 1;
                }
            },
            31 => {
                if (sp < 4) {
                    return (0);
                }
                // TODO(control-flow): unstructured C++ `goto` requires refactoring to labeled break/continue
                if (true) @panic("unsupported C++ goto");
                continue :sw_loop_0 30;
            },
            30 => {
                if (sp < 4) {
                    return (0);
                }
                while (true) {
                    if (i + 3 >= sp) {
                        break;
                    }
                    stbtt__csctx_rccurve_to(c, 0.0, s[@as(usize, @intCast(i))], s[@as(usize, @intCast(i + 1))], s[@as(usize, @intCast(i + 2))], s[@as(usize, @intCast(i + 3))], if ((sp - i == 5)) @as(f32, s[@as(usize, @intCast(i + 4))]) else @as(f32, 0.0));
                    i += 4;
                    if (i + 3 >= sp) {
                        break;
                    }
                    stbtt__csctx_rccurve_to(c, s[@as(usize, @intCast(i))], 0.0, s[@as(usize, @intCast(i + 1))], s[@as(usize, @intCast(i + 2))], if ((sp - i == 5)) @as(f32, s[@as(usize, @intCast(i + 4))]) else @as(f32, 0.0), s[@as(usize, @intCast(i + 3))]);
                    i += 4;
                }
            },
            8 => {
                if (sp < 6) {
                    return (0);
                }
                while (i + 5 < sp) : (i += 6) {
                    stbtt__csctx_rccurve_to(c, s[@as(usize, @intCast(i))], s[@as(usize, @intCast(i + 1))], s[@as(usize, @intCast(i + 2))], s[@as(usize, @intCast(i + 3))], s[@as(usize, @intCast(i + 4))], s[@as(usize, @intCast(i + 5))]);
                }
            },
            24 => {
                if (sp < 8) {
                    return (0);
                }
                while (i + 5 < sp - 2) : (i += 6) {
                    stbtt__csctx_rccurve_to(c, s[@as(usize, @intCast(i))], s[@as(usize, @intCast(i + 1))], s[@as(usize, @intCast(i + 2))], s[@as(usize, @intCast(i + 3))], s[@as(usize, @intCast(i + 4))], s[@as(usize, @intCast(i + 5))]);
                }
                if (i + 1 >= sp) {
                    return (0);
                }
                stbtt__csctx_rline_to(c, s[@as(usize, @intCast(i))], s[@as(usize, @intCast(i + 1))]);
            },
            25 => {
                if (sp < 8) {
                    return (0);
                }
                while (i + 1 < sp - 6) : (i += 2) {
                    stbtt__csctx_rline_to(c, s[@as(usize, @intCast(i))], s[@as(usize, @intCast(i + 1))]);
                }
                if (i + 5 >= sp) {
                    return (0);
                }
                stbtt__csctx_rccurve_to(c, s[@as(usize, @intCast(i))], s[@as(usize, @intCast(i + 1))], s[@as(usize, @intCast(i + 2))], s[@as(usize, @intCast(i + 3))], s[@as(usize, @intCast(i + 4))], s[@as(usize, @intCast(i + 5))]);
            },
            26, 27 => {
                if (sp < 4) {
                    return (0);
                }
                f = 0.0;
                if ((sp & 1) != 0) {
                    f = s[@as(usize, @intCast(i))];
                    i += 1;
                }
                while (i + 3 < sp) : (i += 4) {
                    if (b0 == 27) {
                        stbtt__csctx_rccurve_to(c, s[@as(usize, @intCast(i))], f, s[@as(usize, @intCast(i + 1))], s[@as(usize, @intCast(i + 2))], s[@as(usize, @intCast(i + 3))], 0.0);
                    } else {
                        stbtt__csctx_rccurve_to(c, f, s[@as(usize, @intCast(i))], s[@as(usize, @intCast(i + 1))], s[@as(usize, @intCast(i + 2))], 0.0, s[@as(usize, @intCast(i + 3))]);
                    }
                    f = 0.0;
                }
            },
            10 => {
                if (!((has_subrs) != 0)) {
                    if ((info.?.fdselect.size) != 0) {
                        subrs = stbtt__cid_get_glyph_subrs(info, glyph_index);
                    }
                    has_subrs = 1;
                }
                continue :sw_loop_0 29;
            },
            29 => {
                if (sp < 1) {
                    return (0);
                }
                v = @as(i32, @intFromFloat(s[
                    @as(usize, @intCast((blk_71: {
                        sp -= 1;
                        break :blk_71 sp;
                    })))
                ]));
                if (subr_stack_height >= 10) {
                    return (0);
                }
                subr_stack[
                    @as(usize, @intCast((blk_72: {
                        const _old = subr_stack_height;
                        subr_stack_height += 1;
                        break :blk_72 _old;
                    })))
                ] = b;
                b = stbtt__get_subr(if (b0 == 10) subrs else info.?.gsubrs, v);
                if (b.size == 0) {
                    return (0);
                }
                b.cursor = 0;
                clear_stack = 0;
            },
            11 => {
                if (subr_stack_height <= 0) {
                    return (0);
                }
                b = subr_stack[
                    @as(usize, @intCast((blk_73: {
                        subr_stack_height -= 1;
                        break :blk_73 subr_stack_height;
                    })))
                ];
                clear_stack = 0;
            },
            14 => {
                stbtt__csctx_close_shape(c);
                return 1;
            },
            12 => {
                {
                    var dx1: f32 = 0.0;
                    var dx2: f32 = 0.0;
                    var dx3: f32 = 0.0;
                    var dx4: f32 = 0.0;
                    var dx5: f32 = 0.0;
                    var dx6: f32 = 0.0;
                    var dy1: f32 = 0.0;
                    var dy2: f32 = 0.0;
                    var dy3: f32 = 0.0;
                    var dy4: f32 = 0.0;
                    var dy5: f32 = 0.0;
                    var dy6: f32 = 0.0;
                    var dx: f32 = 0.0;
                    var dy: f32 = 0.0;
                    const b1: i32 = @as(i32, @intCast(stbtt__buf_get8(&b)));
                    switch (b1) {
                        34 => {
                            if (sp < 7) {
                                return (0);
                            }
                            dx1 = s[0];
                            dx2 = s[1];
                            dy2 = s[2];
                            dx3 = s[3];
                            dx4 = s[4];
                            dx5 = s[5];
                            dx6 = s[6];
                            stbtt__csctx_rccurve_to(c, dx1, 0.0, dx2, dy2, dx3, 0.0);
                            stbtt__csctx_rccurve_to(c, dx4, 0.0, dx5, -dy2, dx6, 0.0);
                        },
                        35 => {
                            if (sp < 13) {
                                return (0);
                            }
                            dx1 = s[0];
                            dy1 = s[1];
                            dx2 = s[2];
                            dy2 = s[3];
                            dx3 = s[4];
                            dy3 = s[5];
                            dx4 = s[6];
                            dy4 = s[7];
                            dx5 = s[8];
                            dy5 = s[9];
                            dx6 = s[10];
                            dy6 = s[11];
                            // fd is s[12]
                            stbtt__csctx_rccurve_to(c, dx1, dy1, dx2, dy2, dx3, dy3);
                            stbtt__csctx_rccurve_to(c, dx4, dy4, dx5, dy5, dx6, dy6);
                        },
                        36 => {
                            if (sp < 9) {
                                return (0);
                            }
                            dx1 = s[0];
                            dy1 = s[1];
                            dx2 = s[2];
                            dy2 = s[3];
                            dx3 = s[4];
                            dx4 = s[5];
                            dx5 = s[6];
                            dy5 = s[7];
                            dx6 = s[8];
                            stbtt__csctx_rccurve_to(c, dx1, dy1, dx2, dy2, dx3, 0.0);
                            stbtt__csctx_rccurve_to(c, dx4, 0.0, dx5, dy5, dx6, -(dy1 + dy2 + dy5));
                        },
                        37 => {
                            if (sp < 11) {
                                return (0);
                            }
                            dx1 = s[0];
                            dy1 = s[1];
                            dx2 = s[2];
                            dy2 = s[3];
                            dx3 = s[4];
                            dy3 = s[5];
                            dx4 = s[6];
                            dy4 = s[7];
                            dx5 = s[8];
                            dy5 = s[9];
                            dy6 = s[10];
                            dx6 = dy6;
                            dx = dx1 + dx2 + dx3 + dx4 + dx5;
                            dy = dy1 + dy2 + dy3 + dy4 + dy5;
                            if (@abs(@as(f64, @floatCast(dx))) > @abs(@as(f64, @floatCast(dy)))) {
                                dy6 = -dy;
                            } else {
                                dx6 = -dx;
                            }
                            stbtt__csctx_rccurve_to(c, dx1, dy1, dx2, dy2, dx3, dy3);
                            stbtt__csctx_rccurve_to(c, dx4, dy4, dx5, dy5, dx6, dy6);
                        },
                        else => {
                            return (0);
                        },
                    }
                }
            },
            else => {
                if (b0 != 255 and b0 != 28 and b0 < 32) {
                    return (0);
                }
                // push immediate
                if (b0 == 255) {
                    f = @as(f32, @floatFromInt(@as(i32, @bitCast(stbtt__buf_get((&b), 4))))) / 65536.0;
                } else {
                    stbtt__buf_skip(&b, -1);
                    f = @as(f32, @floatFromInt(@as(i16, @bitCast(@as(u16, @truncate(stbtt__cff_int(&b)))))));
                }
                if (sp >= 48) {
                    return (0);
                }
                s[
                    @as(usize, @intCast((blk_74: {
                        const _old = sp;
                        sp += 1;
                        break :blk_74 _old;
                    })))
                ] = f;
                clear_stack = 0;
            },
        }
        if ((clear_stack) != 0) {
            sp = 0;
        }
    }
    return (0);
}

pub fn stbtt__GetGlyphShapeT2(info: ?*const stbtt_fontinfo, glyph_index: i32, pvertices: ?*?*stbtt_vertex) i32 {
    // runs the charstring twice, once to count and once to output (to avoid realloc)
    var count_ctx: stbtt__csctx = .{ .bounds = 1, .started = 0, .first_x = 0.0, .first_y = 0.0, .x = 0.0, .y = 0.0, .min_x = 0, .max_x = 0, .min_y = 0, .max_y = 0, .pvertices = null, .num_vertices = 0 };
    var output_ctx: stbtt__csctx = .{ .bounds = 0, .started = 0, .first_x = 0.0, .first_y = 0.0, .x = 0.0, .y = 0.0, .min_x = 0, .max_x = 0, .min_y = 0, .max_y = 0, .pvertices = null, .num_vertices = 0 };
    if ((stbtt__run_charstring(info, glyph_index, &count_ctx)) != 0) {
        pvertices.?.* = @as(?*stbtt_vertex, @ptrCast(@alignCast(((blk_75: {
            _ = (info.?.userdata);
            break :blk_75 malloc(@as(usize, @bitCast(@as(isize, @intCast(count_ctx.num_vertices)))) *% @sizeOf(stbtt_vertex));
        })))));
        output_ctx.pvertices = @ptrCast(pvertices.?.*);
        if ((stbtt__run_charstring(info, glyph_index, &output_ctx)) != 0) {
            return output_ctx.num_vertices;
        }
    }
    pvertices.?.* = null;
    return 0;
}

pub fn stbtt__GetGlyphInfoT2(info: ?*const stbtt_fontinfo, glyph_index: i32, x0: ?*i32, y0: ?*i32, x1: ?*i32, y1: ?*i32) i32 {
    var c: stbtt__csctx = .{ .bounds = 1, .started = 0, .first_x = 0.0, .first_y = 0.0, .x = 0.0, .y = 0.0, .min_x = 0, .max_x = 0, .min_y = 0, .max_y = 0, .pvertices = null, .num_vertices = 0 };
    const r: i32 = stbtt__run_charstring(info, glyph_index, &c);
    if ((x0) != null) {
        x0.?.* = if ((r) != 0) c.min_x else 0;
    }
    if ((y0) != null) {
        y0.?.* = if ((r) != 0) c.min_y else 0;
    }
    if ((x1) != null) {
        x1.?.* = if ((r) != 0) c.max_x else 0;
    }
    if ((y1) != null) {
        y1.?.* = if ((r) != 0) c.max_y else 0;
    }
    return if ((r) != 0) c.num_vertices else 0;
}

pub fn stbtt_GetGlyphShape(info: ?*const stbtt_fontinfo, glyph_index: i32, pvertices: ?*?*stbtt_vertex) i32 {
    if (!((info.?.cff.size) != 0)) {
        return stbtt__GetGlyphShapeTT(info, glyph_index, pvertices);
    } else {
        return stbtt__GetGlyphShapeT2(info, glyph_index, pvertices);
    }
}

pub fn stbtt_GetGlyphHMetrics(info: ?*const stbtt_fontinfo, glyph_index: i32, advanceWidth: ?*i32, leftSideBearing: ?*i32) void {
    const numOfLongHorMetrics: stbtt_uint16 = ttUSHORT(@ptrCast((blk_76: {
        const _p_76 = info.?.data;
        const _off_76: isize = @intCast(info.?.hhea);
        const _mp_76 = switch (@typeInfo(@TypeOf(_p_76))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_76.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_76)) else _p_76,
            else => _p_76,
        };
        break :blk_76 if (_off_76 >= 0) _mp_76 + @as(usize, @intCast(_off_76)) else _mp_76 - @as(usize, @abs(_off_76));
    }) + 34));
    if (glyph_index < @as(i32, @intCast(numOfLongHorMetrics))) {
        if ((advanceWidth) != null) {
            advanceWidth.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_77: {
                const _p_77 = (blk_78: {
                    const _p_78 = info.?.data;
                    const _off_78: isize = @intCast(info.?.hmtx);
                    const _mp_78 = switch (@typeInfo(@TypeOf(_p_78))) {
                        .pointer => |_zpi| if (_zpi.size == .slice) _p_78.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_78)) else _p_78,
                        else => _p_78,
                    };
                    break :blk_78 if (_off_78 >= 0) _mp_78 + @as(usize, @intCast(_off_78)) else _mp_78 - @as(usize, @abs(_off_78));
                });
                const _off_77: isize = @intCast(4 * glyph_index);
                const _mp_77 = switch (@typeInfo(@TypeOf(_p_77))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_77.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_77)) else _p_77,
                    else => _p_77,
                };
                break :blk_77 if (_off_77 >= 0) _mp_77 + @as(usize, @intCast(_off_77)) else _mp_77 - @as(usize, @abs(_off_77));
            })))));
        }
        if ((leftSideBearing) != null) {
            leftSideBearing.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_79: {
                const _p_79 = (blk_80: {
                    const _p_80 = info.?.data;
                    const _off_80: isize = @intCast(info.?.hmtx);
                    const _mp_80 = switch (@typeInfo(@TypeOf(_p_80))) {
                        .pointer => |_zpi| if (_zpi.size == .slice) _p_80.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_80)) else _p_80,
                        else => _p_80,
                    };
                    break :blk_80 if (_off_80 >= 0) _mp_80 + @as(usize, @intCast(_off_80)) else _mp_80 - @as(usize, @abs(_off_80));
                });
                const _off_79: isize = @intCast(4 * glyph_index);
                const _mp_79 = switch (@typeInfo(@TypeOf(_p_79))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_79.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_79)) else _p_79,
                    else => _p_79,
                };
                break :blk_79 if (_off_79 >= 0) _mp_79 + @as(usize, @intCast(_off_79)) else _mp_79 - @as(usize, @abs(_off_79));
            }) + 2))));
        }
    } else {
        if ((advanceWidth) != null) {
            advanceWidth.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_81: {
                const _p_81 = (blk_82: {
                    const _p_82 = info.?.data;
                    const _off_82: isize = @intCast(info.?.hmtx);
                    const _mp_82 = switch (@typeInfo(@TypeOf(_p_82))) {
                        .pointer => |_zpi| if (_zpi.size == .slice) _p_82.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_82)) else _p_82,
                        else => _p_82,
                    };
                    break :blk_82 if (_off_82 >= 0) _mp_82 + @as(usize, @intCast(_off_82)) else _mp_82 - @as(usize, @abs(_off_82));
                });
                const _off_81: isize = @intCast(4 * (@as(i32, @intCast(numOfLongHorMetrics)) - 1));
                const _mp_81 = switch (@typeInfo(@TypeOf(_p_81))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_81.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_81)) else _p_81,
                    else => _p_81,
                };
                break :blk_81 if (_off_81 >= 0) _mp_81 + @as(usize, @intCast(_off_81)) else _mp_81 - @as(usize, @abs(_off_81));
            })))));
        }
        if ((leftSideBearing) != null) {
            leftSideBearing.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_83: {
                const _p_83 = (blk_84: {
                    const _p_84 = (blk_85: {
                        const _p_85 = info.?.data;
                        const _off_85: isize = @intCast(info.?.hmtx);
                        const _mp_85 = switch (@typeInfo(@TypeOf(_p_85))) {
                            .pointer => |_zpi| if (_zpi.size == .slice) _p_85.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_85)) else _p_85,
                            else => _p_85,
                        };
                        break :blk_85 if (_off_85 >= 0) _mp_85 + @as(usize, @intCast(_off_85)) else _mp_85 - @as(usize, @abs(_off_85));
                    });
                    const _off_84: isize = @intCast(4 * @as(i32, @intCast(numOfLongHorMetrics)));
                    const _mp_84 = switch (@typeInfo(@TypeOf(_p_84))) {
                        .pointer => |_zpi| if (_zpi.size == .slice) _p_84.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_84)) else _p_84,
                        else => _p_84,
                    };
                    break :blk_84 if (_off_84 >= 0) _mp_84 + @as(usize, @intCast(_off_84)) else _mp_84 - @as(usize, @abs(_off_84));
                });
                const _off_83: isize = @intCast(2 * (glyph_index - @as(i32, @intCast(numOfLongHorMetrics))));
                const _mp_83 = switch (@typeInfo(@TypeOf(_p_83))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_83.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_83)) else _p_83,
                    else => _p_83,
                };
                break :blk_83 if (_off_83 >= 0) _mp_83 + @as(usize, @intCast(_off_83)) else _mp_83 - @as(usize, @abs(_off_83));
            })))));
        }
    }
}

pub fn stbtt_GetGlyphVMetrics(info: ?*const stbtt_fontinfo, glyph_index: i32, advanceHeight: ?*i32, topSideBearing: ?*i32) void {
    if ((advanceHeight) != null) {
        advanceHeight.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_86: {
            const _p_86 = (blk_87: {
                const _p_87 = info.?.data;
                const _off_87: isize = @intCast(info.?.vmtx);
                const _mp_87 = switch (@typeInfo(@TypeOf(_p_87))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_87.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_87)) else _p_87,
                    else => _p_87,
                };
                break :blk_87 if (_off_87 >= 0) _mp_87 + @as(usize, @intCast(_off_87)) else _mp_87 - @as(usize, @abs(_off_87));
            });
            const _off_86: isize = @intCast(4 * glyph_index);
            const _mp_86 = switch (@typeInfo(@TypeOf(_p_86))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_86.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_86)) else _p_86,
                else => _p_86,
            };
            break :blk_86 if (_off_86 >= 0) _mp_86 + @as(usize, @intCast(_off_86)) else _mp_86 - @as(usize, @abs(_off_86));
        })))));
    }
    if ((topSideBearing) != null) {
        topSideBearing.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_88: {
            const _p_88 = (blk_89: {
                const _p_89 = info.?.data;
                const _off_89: isize = @intCast(info.?.vmtx);
                const _mp_89 = switch (@typeInfo(@TypeOf(_p_89))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_89.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_89)) else _p_89,
                    else => _p_89,
                };
                break :blk_89 if (_off_89 >= 0) _mp_89 + @as(usize, @intCast(_off_89)) else _mp_89 - @as(usize, @abs(_off_89));
            });
            const _off_88: isize = @intCast(4 * glyph_index);
            const _mp_88 = switch (@typeInfo(@TypeOf(_p_88))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_88.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_88)) else _p_88,
                else => _p_88,
            };
            break :blk_88 if (_off_88 >= 0) _mp_88 + @as(usize, @intCast(_off_88)) else _mp_88 - @as(usize, @abs(_off_88));
        }) + 2))));
    }
}

pub fn stbtt_GetKerningTableLength(info: ?*const stbtt_fontinfo) i32 {
    const data: [*]stbtt_uint8 = @ptrCast(@alignCast((blk_90: {
        const _p_90 = info.?.data;
        const _off_90: isize = @intCast(info.?.kern);
        const _mp_90 = switch (@typeInfo(@TypeOf(_p_90))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_90.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_90)) else _p_90,
            else => _p_90,
        };
        break :blk_90 if (_off_90 >= 0) _mp_90 + @as(usize, @intCast(_off_90)) else _mp_90 - @as(usize, @abs(_off_90));
    })));
    // we only look at the first table. it must be 'horizontal' and format 0.
    if (!((info.?.kern) != 0)) {
        return 0;
    }
    if (@as(i32, @intCast(ttUSHORT(@ptrCast(data + 2)))) < 1) {
        return 0;
    }
    if (@as(i32, @intCast(ttUSHORT(@ptrCast(data + 8)))) != 1) {
        return 0;
    }
    return @as(i32, @intCast(ttUSHORT(@ptrCast(data + 10))));
}

pub fn stbtt_GetKerningTable(info: ?*const stbtt_fontinfo, table: []stbtt_kerningentry, table_length: i32) i32 {
    const data: [*]stbtt_uint8 = @ptrCast(@alignCast((blk_91: {
        const _p_91 = info.?.data;
        const _off_91: isize = @intCast(info.?.kern);
        const _mp_91 = switch (@typeInfo(@TypeOf(_p_91))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_91.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_91)) else _p_91,
            else => _p_91,
        };
        break :blk_91 if (_off_91 >= 0) _mp_91 + @as(usize, @intCast(_off_91)) else _mp_91 - @as(usize, @abs(_off_91));
    })));
    var k: i32 = 0;
    var length: i32 = 0;
    // we only look at the first table. it must be 'horizontal' and format 0.
    if (!((info.?.kern) != 0)) {
        return 0;
    }
    if (@as(i32, @intCast(ttUSHORT(@ptrCast(data + 2)))) < 1) {
        return 0;
    }
    if (@as(i32, @intCast(ttUSHORT(@ptrCast(data + 8)))) != 1) {
        return 0;
    }
    length = @as(i32, @intCast(ttUSHORT(@ptrCast(data + 10))));
    if (table_length < length) {
        length = table_length;
    }
    {
        k = 0;
        while (k < length) : (k += 1) {
            table[@as(usize, @intCast(k))].glyph1 = @as(i32, @intCast(ttUSHORT(@ptrCast((blk_92: {
                const _p_92 = data + 18;
                const _off_92: isize = @intCast((k * 6));
                const _mp_92 = switch (@typeInfo(@TypeOf(_p_92))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_92.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_92)) else _p_92,
                    else => _p_92,
                };
                break :blk_92 if (_off_92 >= 0) _mp_92 + @as(usize, @intCast(_off_92)) else _mp_92 - @as(usize, @abs(_off_92));
            })))));
            table[@as(usize, @intCast(k))].glyph2 = @as(i32, @intCast(ttUSHORT(@ptrCast((blk_93: {
                const _p_93 = data + 20;
                const _off_93: isize = @intCast((k * 6));
                const _mp_93 = switch (@typeInfo(@TypeOf(_p_93))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_93.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_93)) else _p_93,
                    else => _p_93,
                };
                break :blk_93 if (_off_93 >= 0) _mp_93 + @as(usize, @intCast(_off_93)) else _mp_93 - @as(usize, @abs(_off_93));
            })))));
            table[@as(usize, @intCast(k))].advance = @as(i32, @intCast(ttSHORT(@ptrCast((blk_94: {
                const _p_94 = data + 22;
                const _off_94: isize = @intCast((k * 6));
                const _mp_94 = switch (@typeInfo(@TypeOf(_p_94))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_94.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_94)) else _p_94,
                    else => _p_94,
                };
                break :blk_94 if (_off_94 >= 0) _mp_94 + @as(usize, @intCast(_off_94)) else _mp_94 - @as(usize, @abs(_off_94));
            })))));
        }
    }
    return length;
}

pub fn stbtt__GetGlyphKernInfoAdvance(info: ?*const stbtt_fontinfo, glyph1: i32, glyph2: i32) i32 {
    const data: [*]stbtt_uint8 = @ptrCast(@alignCast((blk_95: {
        const _p_95 = info.?.data;
        const _off_95: isize = @intCast(info.?.kern);
        const _mp_95 = switch (@typeInfo(@TypeOf(_p_95))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_95.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_95)) else _p_95,
            else => _p_95,
        };
        break :blk_95 if (_off_95 >= 0) _mp_95 + @as(usize, @intCast(_off_95)) else _mp_95 - @as(usize, @abs(_off_95));
    })));
    var needle: stbtt_uint32 = zestDefaultInit(stbtt_uint32);
    var straw: stbtt_uint32 = zestDefaultInit(stbtt_uint32);
    var l: i32 = 0;
    var r: i32 = 0;
    var m: i32 = 0;
    // we only look at the first table. it must be 'horizontal' and format 0.
    if (!((info.?.kern) != 0)) {
        return 0;
    }
    if (@as(i32, @intCast(ttUSHORT(@ptrCast(data + 2)))) < 1) {
        return 0;
    }
    if (@as(i32, @intCast(ttUSHORT(@ptrCast(data + 8)))) != 1) {
        return 0;
    }
    l = 0;
    r = @as(i32, @intCast(ttUSHORT(@ptrCast(data + 10)))) - 1;
    needle = @as(u32, @bitCast(glyph1 << 16 | glyph2));
    while (l <= r) {
        m = (l + r) >> 1;
        straw = ttULONG(@ptrCast((blk_96: {
            const _p_96 = data + 18;
            const _off_96: isize = @intCast((m * 6));
            const _mp_96 = switch (@typeInfo(@TypeOf(_p_96))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_96.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_96)) else _p_96,
                else => _p_96,
            };
            break :blk_96 if (_off_96 >= 0) _mp_96 + @as(usize, @intCast(_off_96)) else _mp_96 - @as(usize, @abs(_off_96));
        })));
        if (needle < straw) {
            r = m - 1;
        } else if (needle > straw) {
            l = m + 1;
        } else {
            return @as(i32, @intCast(ttSHORT(@ptrCast((blk_97: {
                const _p_97 = data + 22;
                const _off_97: isize = @intCast((m * 6));
                const _mp_97 = switch (@typeInfo(@TypeOf(_p_97))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_97.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_97)) else _p_97,
                    else => _p_97,
                };
                break :blk_97 if (_off_97 >= 0) _mp_97 + @as(usize, @intCast(_off_97)) else _mp_97 - @as(usize, @abs(_off_97));
            })))));
        }
    }
    return 0;
}

pub fn stbtt__GetCoverageIndex(coverageTable: [*]stbtt_uint8, glyph: i32) stbtt_int32 {
    const coverageFormat: stbtt_uint16 = ttUSHORT(coverageTable);
    switch (@as(i32, @intCast(coverageFormat))) {
        1 => sw_1: {
            {
                const glyphCount: stbtt_uint16 = ttUSHORT(@ptrCast(coverageTable + 2));
                // Binary search.
                var l: stbtt_int32 = 0;
                var r: stbtt_int32 = @as(i32, @intCast(glyphCount)) - 1;
                var m: stbtt_int32 = zestDefaultInit(stbtt_int32);
                var straw: i32 = 0;
                const needle: i32 = glyph;
                while (l <= r) {
                    const glyphArray: [*]stbtt_uint8 = @ptrCast(@alignCast(coverageTable + 4));
                    var glyphID: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
                    m = (l + r) >> 1;
                    glyphID = ttUSHORT(@ptrCast((blk_98: {
                        const _p_98 = glyphArray;
                        const _off_98: isize = @intCast(2 * m);
                        const _mp_98 = switch (@typeInfo(@TypeOf(_p_98))) {
                            .pointer => |_zpi| if (_zpi.size == .slice) _p_98.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_98)) else _p_98,
                            else => _p_98,
                        };
                        break :blk_98 if (_off_98 >= 0) _mp_98 + @as(usize, @intCast(_off_98)) else _mp_98 - @as(usize, @abs(_off_98));
                    })));
                    straw = @as(i32, @intCast(glyphID));
                    if (needle < straw) {
                        r = m - 1;
                    } else if (needle > straw) {
                        l = m + 1;
                    } else {
                        return m;
                    }
                }
                break :sw_1;
            }
        },
        2 => sw_2: {
            {
                const rangeCount: stbtt_uint16 = ttUSHORT(@ptrCast(coverageTable + 2));
                const rangeArray: [*]stbtt_uint8 = @ptrCast(@alignCast(coverageTable + 4));
                // Binary search.
                var l: stbtt_int32 = 0;
                var r: stbtt_int32 = @as(i32, @intCast(rangeCount)) - 1;
                var m: stbtt_int32 = zestDefaultInit(stbtt_int32);
                var strawStart: i32 = 0;
                var strawEnd: i32 = 0;
                const needle: i32 = glyph;
                while (l <= r) {
                    var rangeRecord: [*]stbtt_uint8 = undefined;
                    m = (l + r) >> 1;
                    rangeRecord = (blk_99: {
                        const _p_99 = rangeArray;
                        const _off_99: isize = @intCast(6 * m);
                        const _mp_99 = switch (@typeInfo(@TypeOf(_p_99))) {
                            .pointer => |_zpi| if (_zpi.size == .slice) _p_99.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_99)) else _p_99,
                            else => _p_99,
                        };
                        break :blk_99 if (_off_99 >= 0) _mp_99 + @as(usize, @intCast(_off_99)) else _mp_99 - @as(usize, @abs(_off_99));
                    });
                    strawStart = @as(i32, @intCast(ttUSHORT(rangeRecord)));
                    strawEnd = @as(i32, @intCast(ttUSHORT(@ptrCast(rangeRecord + 2))));
                    if (needle < strawStart) {
                        r = m - 1;
                    } else if (needle > strawEnd) {
                        l = m + 1;
                    } else {
                        const startCoverageIndex: stbtt_uint16 = ttUSHORT(@ptrCast(rangeRecord + 4));
                        return @as(i32, @intCast(startCoverageIndex)) + glyph - strawStart;
                    }
                }
                break :sw_2;
            }
        },
        else => {
            return -1;
        },
    }
    return -1;
}

pub fn stbtt__GetGlyphClass(classDefTable: [*]stbtt_uint8, glyph: i32) stbtt_int32 {
    const classDefFormat: stbtt_uint16 = ttUSHORT(classDefTable);
    switch (@as(i32, @intCast(classDefFormat))) {
        1 => sw_3: {
            {
                const startGlyphID: stbtt_uint16 = ttUSHORT(@ptrCast(classDefTable + 2));
                const glyphCount: stbtt_uint16 = ttUSHORT(@ptrCast(classDefTable + 4));
                const classDef1ValueArray: [*]stbtt_uint8 = @ptrCast(@alignCast(classDefTable + 6));
                if (glyph >= @as(i32, @intCast(startGlyphID)) and glyph < @as(i32, @intCast(startGlyphID)) + @as(i32, @intCast(glyphCount))) {
                    return @as(i32, @intCast(ttUSHORT(@ptrCast((blk_100: {
                        const _p_100 = classDef1ValueArray;
                        const _off_100: isize = @intCast(2 * (glyph - @as(i32, @intCast(startGlyphID))));
                        const _mp_100 = switch (@typeInfo(@TypeOf(_p_100))) {
                            .pointer => |_zpi| if (_zpi.size == .slice) _p_100.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_100)) else _p_100,
                            else => _p_100,
                        };
                        break :blk_100 if (_off_100 >= 0) _mp_100 + @as(usize, @intCast(_off_100)) else _mp_100 - @as(usize, @abs(_off_100));
                    })))));
                }
                break :sw_3;
            }
        },
        2 => sw_4: {
            {
                const classRangeCount: stbtt_uint16 = ttUSHORT(@ptrCast(classDefTable + 2));
                const classRangeRecords: [*]stbtt_uint8 = @ptrCast(@alignCast(classDefTable + 4));
                // Binary search.
                var l: stbtt_int32 = 0;
                var r: stbtt_int32 = @as(i32, @intCast(classRangeCount)) - 1;
                var m: stbtt_int32 = zestDefaultInit(stbtt_int32);
                var strawStart: i32 = 0;
                var strawEnd: i32 = 0;
                const needle: i32 = glyph;
                while (l <= r) {
                    var classRangeRecord: [*]stbtt_uint8 = undefined;
                    m = (l + r) >> 1;
                    classRangeRecord = (blk_101: {
                        const _p_101 = classRangeRecords;
                        const _off_101: isize = @intCast(6 * m);
                        const _mp_101 = switch (@typeInfo(@TypeOf(_p_101))) {
                            .pointer => |_zpi| if (_zpi.size == .slice) _p_101.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_101)) else _p_101,
                            else => _p_101,
                        };
                        break :blk_101 if (_off_101 >= 0) _mp_101 + @as(usize, @intCast(_off_101)) else _mp_101 - @as(usize, @abs(_off_101));
                    });
                    strawStart = @as(i32, @intCast(ttUSHORT(classRangeRecord)));
                    strawEnd = @as(i32, @intCast(ttUSHORT(@ptrCast(classRangeRecord + 2))));
                    if (needle < strawStart) {
                        r = m - 1;
                    } else if (needle > strawEnd) {
                        l = m + 1;
                    } else {
                        return @as(i32, @intCast(ttUSHORT(@ptrCast(classRangeRecord + 4))));
                    }
                }
                break :sw_4;
            }
        },
        else => {
            return -1;
        },
    }
    // "All glyphs not assigned to a class fall into class 0". (OpenType spec)
    return 0;
}

pub fn stbtt__GetGlyphGPOSInfoAdvance(info: ?*const stbtt_fontinfo, glyph1: i32, glyph2: i32) stbtt_int32 {
    var lookupListOffset: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
    var lookupList: [*]stbtt_uint8 = undefined;
    var lookupCount: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
    var data: [*]stbtt_uint8 = undefined;
    var i: stbtt_int32 = zestDefaultInit(stbtt_int32);
    var sti: stbtt_int32 = zestDefaultInit(stbtt_int32);
    if (!((info.?.gpos) != 0)) {
        return 0;
    }
    data = (blk_102: {
        const _p_102 = info.?.data;
        const _off_102: isize = @intCast(info.?.gpos);
        const _mp_102 = switch (@typeInfo(@TypeOf(_p_102))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_102.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_102)) else _p_102,
            else => _p_102,
        };
        break :blk_102 if (_off_102 >= 0) _mp_102 + @as(usize, @intCast(_off_102)) else _mp_102 - @as(usize, @abs(_off_102));
    });
    if (@as(i32, @intCast(ttUSHORT(@ptrCast(data + 0)))) != 1) {
        return 0;
    }
    if (@as(i32, @intCast(ttUSHORT(@ptrCast(data + 2)))) > 1) {
        return 0;
    }
    lookupListOffset = ttUSHORT(@ptrCast(data + 8));
    lookupList = (blk_103: {
        const _p_103 = data;
        const _off_103: isize = @intCast(@as(i32, @intCast(lookupListOffset)));
        const _mp_103 = switch (@typeInfo(@TypeOf(_p_103))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_103.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_103)) else _p_103,
            else => _p_103,
        };
        break :blk_103 if (_off_103 >= 0) _mp_103 + @as(usize, @intCast(_off_103)) else _mp_103 - @as(usize, @abs(_off_103));
    });
    lookupCount = ttUSHORT(lookupList);
    {
        i = 0;
        while (i < @as(i32, @intCast(lookupCount))) : (i += 1) {
            const lookupOffset: stbtt_uint16 = ttUSHORT(@ptrCast((blk_104: {
                const _p_104 = lookupList + 2;
                const _off_104: isize = @intCast(2 * i);
                const _mp_104 = switch (@typeInfo(@TypeOf(_p_104))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_104.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_104)) else _p_104,
                    else => _p_104,
                };
                break :blk_104 if (_off_104 >= 0) _mp_104 + @as(usize, @intCast(_off_104)) else _mp_104 - @as(usize, @abs(_off_104));
            })));
            const lookupTable: [*]stbtt_uint8 = @ptrCast(@alignCast((blk_105: {
                const _p_105 = lookupList;
                const _off_105: isize = @intCast(@as(i32, @intCast(lookupOffset)));
                const _mp_105 = switch (@typeInfo(@TypeOf(_p_105))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_105.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_105)) else _p_105,
                    else => _p_105,
                };
                break :blk_105 if (_off_105 >= 0) _mp_105 + @as(usize, @intCast(_off_105)) else _mp_105 - @as(usize, @abs(_off_105));
            })));
            const lookupType: stbtt_uint16 = ttUSHORT(lookupTable);
            const subTableCount: stbtt_uint16 = ttUSHORT(@ptrCast(lookupTable + 4));
            const subTableOffsets: [*]stbtt_uint8 = @ptrCast(@alignCast(lookupTable + 6));
            if (@as(i32, @intCast(lookupType)) != 2 and @as(i32, @intCast(lookupType)) != 9) {
                continue;
            }
            {
                sti = 0;
                while (sti < @as(i32, @intCast(subTableCount))) : (sti += 1) {
                    const subtableOffset: stbtt_uint16 = ttUSHORT(@ptrCast((blk_106: {
                        const _p_106 = subTableOffsets;
                        const _off_106: isize = @intCast(2 * sti);
                        const _mp_106 = switch (@typeInfo(@TypeOf(_p_106))) {
                            .pointer => |_zpi| if (_zpi.size == .slice) _p_106.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_106)) else _p_106,
                            else => _p_106,
                        };
                        break :blk_106 if (_off_106 >= 0) _mp_106 + @as(usize, @intCast(_off_106)) else _mp_106 - @as(usize, @abs(_off_106));
                    })));
                    var table: [*]stbtt_uint8 = @ptrCast(@alignCast((blk_107: {
                        const _p_107 = lookupTable;
                        const _off_107: isize = @intCast(@as(i32, @intCast(subtableOffset)));
                        const _mp_107 = switch (@typeInfo(@TypeOf(_p_107))) {
                            .pointer => |_zpi| if (_zpi.size == .slice) _p_107.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_107)) else _p_107,
                            else => _p_107,
                        };
                        break :blk_107 if (_off_107 >= 0) _mp_107 + @as(usize, @intCast(_off_107)) else _mp_107 - @as(usize, @abs(_off_107));
                    })));
                    var posFormat: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
                    var coverageOffset: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
                    var coverageIndex: stbtt_int32 = zestDefaultInit(stbtt_int32);
                    if (@as(i32, @intCast(lookupType)) == 9) {
                        var exOffset: stbtt_uint32 = zestDefaultInit(stbtt_uint32);
                        if (@as(i32, @intCast(ttUSHORT(@ptrCast(table + 0)))) != 1) {
                            continue;
                        }
                        if (@as(i32, @intCast(ttUSHORT(@ptrCast(table + 2)))) != 2) {
                            continue;
                        }
                        exOffset = ttULONG(@ptrCast(table + 4));
                        table += @as(usize, @intCast(exOffset));
                    }
                    posFormat = ttUSHORT(table);
                    coverageOffset = ttUSHORT(@ptrCast(table + 2));
                    coverageIndex = stbtt__GetCoverageIndex(@ptrCast((blk_108: {
                        const _p_108 = table;
                        const _off_108: isize = @intCast(@as(i32, @intCast(coverageOffset)));
                        const _mp_108 = switch (@typeInfo(@TypeOf(_p_108))) {
                            .pointer => |_zpi| if (_zpi.size == .slice) _p_108.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_108)) else _p_108,
                            else => _p_108,
                        };
                        break :blk_108 if (_off_108 >= 0) _mp_108 + @as(usize, @intCast(_off_108)) else _mp_108 - @as(usize, @abs(_off_108));
                    })), glyph1);
                    if (coverageIndex == -1) {
                        continue;
                    }
                    switch (@as(i32, @intCast(posFormat))) {
                        1 => sw_5: {
                            {
                                var l: stbtt_int32 = zestDefaultInit(stbtt_int32);
                                var r: stbtt_int32 = zestDefaultInit(stbtt_int32);
                                var m: stbtt_int32 = zestDefaultInit(stbtt_int32);
                                var straw: i32 = 0;
                                var needle: i32 = 0;
                                const valueFormat1: stbtt_uint16 = ttUSHORT(@ptrCast(table + 4));
                                const valueFormat2: stbtt_uint16 = ttUSHORT(@ptrCast(table + 6));
                                if ((@as(i32, @intCast(valueFormat1)) == 4 or @as(i32, @intCast(valueFormat1)) == 68) and @as(i32, @intCast(valueFormat2)) == 0) {
                                    const valueRecordPairSizeInBytes: stbtt_int32 = if (@as(i32, @intCast(valueFormat1)) == 68) @as(i32, 4) else @as(i32, 2);
                                    const pairSetCount: stbtt_uint16 = ttUSHORT(@ptrCast(table + 8));
                                    const pairPosOffset: stbtt_uint16 = ttUSHORT(@ptrCast((blk_109: {
                                        const _p_109 = table + 10;
                                        const _off_109: isize = @intCast(2 * coverageIndex);
                                        const _mp_109 = switch (@typeInfo(@TypeOf(_p_109))) {
                                            .pointer => |_zpi| if (_zpi.size == .slice) _p_109.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_109)) else _p_109,
                                            else => _p_109,
                                        };
                                        break :blk_109 if (_off_109 >= 0) _mp_109 + @as(usize, @intCast(_off_109)) else _mp_109 - @as(usize, @abs(_off_109));
                                    })));
                                    const pairValueTable: [*]stbtt_uint8 = @ptrCast(@alignCast((blk_110: {
                                        const _p_110 = table;
                                        const _off_110: isize = @intCast(@as(i32, @intCast(pairPosOffset)));
                                        const _mp_110 = switch (@typeInfo(@TypeOf(_p_110))) {
                                            .pointer => |_zpi| if (_zpi.size == .slice) _p_110.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_110)) else _p_110,
                                            else => _p_110,
                                        };
                                        break :blk_110 if (_off_110 >= 0) _mp_110 + @as(usize, @intCast(_off_110)) else _mp_110 - @as(usize, @abs(_off_110));
                                    })));
                                    const pairValueCount: stbtt_uint16 = ttUSHORT(pairValueTable);
                                    const pairValueArray: [*]stbtt_uint8 = @ptrCast(@alignCast(pairValueTable + 2));
                                    if (coverageIndex >= @as(i32, @intCast(pairSetCount))) {
                                        return 0;
                                    }
                                    needle = glyph2;
                                    r = @as(i32, @intCast(pairValueCount)) - 1;
                                    l = 0;
                                    // Binary search.
                                    while (l <= r) {
                                        var secondGlyph: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
                                        var pairValue: [*]stbtt_uint8 = undefined;
                                        m = (l + r) >> 1;
                                        pairValue = (blk_111: {
                                            const _p_111 = pairValueArray;
                                            const _off_111: isize = @intCast((2 + valueRecordPairSizeInBytes) * m);
                                            const _mp_111 = switch (@typeInfo(@TypeOf(_p_111))) {
                                                .pointer => |_zpi| if (_zpi.size == .slice) _p_111.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_111)) else _p_111,
                                                else => _p_111,
                                            };
                                            break :blk_111 if (_off_111 >= 0) _mp_111 + @as(usize, @intCast(_off_111)) else _mp_111 - @as(usize, @abs(_off_111));
                                        });
                                        secondGlyph = ttUSHORT(pairValue);
                                        straw = @as(i32, @intCast(secondGlyph));
                                        if (needle < straw) {
                                            r = m - 1;
                                        } else if (needle > straw) {
                                            l = m + 1;
                                        } else {
                                            const xAdvance: stbtt_int16 = ttSHORT(@ptrCast(pairValue + 2));
                                            return @as(i32, @intCast(xAdvance));
                                        }
                                    }
                                } else {
                                    return 0;
                                }
                                break :sw_5;
                            }
                        },
                        2 => {
                            {
                                const valueFormat1: stbtt_uint16 = ttUSHORT(@ptrCast(table + 4));
                                const valueFormat2: stbtt_uint16 = ttUSHORT(@ptrCast(table + 6));
                                if ((@as(i32, @intCast(valueFormat1)) == 4 or @as(i32, @intCast(valueFormat1)) == 68) and @as(i32, @intCast(valueFormat2)) == 0) {
                                    const classDef1Offset: stbtt_uint16 = ttUSHORT(@ptrCast(table + 8));
                                    const classDef2Offset: stbtt_uint16 = ttUSHORT(@ptrCast(table + 10));
                                    const glyph1class: i32 = stbtt__GetGlyphClass(@ptrCast((blk_112: {
                                        const _p_112 = table;
                                        const _off_112: isize = @intCast(@as(i32, @intCast(classDef1Offset)));
                                        const _mp_112 = switch (@typeInfo(@TypeOf(_p_112))) {
                                            .pointer => |_zpi| if (_zpi.size == .slice) _p_112.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_112)) else _p_112,
                                            else => _p_112,
                                        };
                                        break :blk_112 if (_off_112 >= 0) _mp_112 + @as(usize, @intCast(_off_112)) else _mp_112 - @as(usize, @abs(_off_112));
                                    })), glyph1);
                                    const glyph2class: i32 = stbtt__GetGlyphClass(@ptrCast((blk_113: {
                                        const _p_113 = table;
                                        const _off_113: isize = @intCast(@as(i32, @intCast(classDef2Offset)));
                                        const _mp_113 = switch (@typeInfo(@TypeOf(_p_113))) {
                                            .pointer => |_zpi| if (_zpi.size == .slice) _p_113.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_113)) else _p_113,
                                            else => _p_113,
                                        };
                                        break :blk_113 if (_off_113 >= 0) _mp_113 + @as(usize, @intCast(_off_113)) else _mp_113 - @as(usize, @abs(_off_113));
                                    })), glyph2);
                                    const class1Count: stbtt_uint16 = ttUSHORT(@ptrCast(table + 12));
                                    const class2Count: stbtt_uint16 = ttUSHORT(@ptrCast(table + 14));
                                    var class1Records: [*]stbtt_uint8 = undefined;
                                    var class2Records: [*]stbtt_uint8 = undefined;
                                    var xAdvance: stbtt_int16 = zestDefaultInit(stbtt_int16);
                                    var valueRecordPairSizeInBytes: stbtt_int32 = zestDefaultInit(stbtt_int32);
                                    if (glyph1class < 0 or glyph1class >= @as(i32, @intCast(class1Count))) {
                                        return 0;
                                    }
                                    if (glyph2class < 0 or glyph2class >= @as(i32, @intCast(class2Count))) {
                                        return 0;
                                    }
                                    valueRecordPairSizeInBytes = if (@as(i32, @intCast(valueFormat1)) == 68) @as(i32, 4) else @as(i32, 2);
                                    class1Records = table + 16;
                                    class2Records = (blk_114: {
                                        const _p_114 = class1Records;
                                        const _off_114: isize = @intCast(valueRecordPairSizeInBytes * (glyph1class * @as(i32, @intCast(class2Count))));
                                        const _mp_114 = switch (@typeInfo(@TypeOf(_p_114))) {
                                            .pointer => |_zpi| if (_zpi.size == .slice) _p_114.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_114)) else _p_114,
                                            else => _p_114,
                                        };
                                        break :blk_114 if (_off_114 >= 0) _mp_114 + @as(usize, @intCast(_off_114)) else _mp_114 - @as(usize, @abs(_off_114));
                                    });
                                    xAdvance = ttSHORT(@ptrCast((blk_115: {
                                        const _p_115 = class2Records;
                                        const _off_115: isize = @intCast(valueRecordPairSizeInBytes * glyph2class);
                                        const _mp_115 = switch (@typeInfo(@TypeOf(_p_115))) {
                                            .pointer => |_zpi| if (_zpi.size == .slice) _p_115.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_115)) else _p_115,
                                            else => _p_115,
                                        };
                                        break :blk_115 if (_off_115 >= 0) _mp_115 + @as(usize, @intCast(_off_115)) else _mp_115 - @as(usize, @abs(_off_115));
                                    })));
                                    return @as(i32, @intCast(xAdvance));
                                } else {
                                    return 0;
                                }
                            }
                        },
                        else => {
                            return 0;
                        },
                    }
                }
            }
        }
    }
    return 0;
}

pub fn stbtt_GetGlyphKernAdvance(info: ?*const stbtt_fontinfo, g1: i32, g2: i32) i32 {
    var xAdvance: i32 = 0;
    if ((info.?.gpos) != 0) {
        xAdvance = stbtt__GetGlyphGPOSInfoAdvance(info, g1, g2);
    }
    if ((info.?.kern) != 0 and xAdvance == 0) {
        xAdvance = stbtt__GetGlyphKernInfoAdvance(info, g1, g2);
    }
    return xAdvance;
}

pub fn stbtt_GetCodepointKernAdvance(info: ?*const stbtt_fontinfo, ch1: i32, ch2: i32) i32 {
    if (!((info.?.kern) != 0) and !((info.?.gpos) != 0)) {
        return 0;
    }
    return stbtt_GetGlyphKernAdvance(info, stbtt_FindGlyphIndex(info, ch1), stbtt_FindGlyphIndex(info, ch2));
}

pub fn stbtt_GetCodepointHMetrics(info: ?*const stbtt_fontinfo, codepoint: i32, advanceWidth: ?*i32, leftSideBearing: ?*i32) void {
    stbtt_GetGlyphHMetrics(info, stbtt_FindGlyphIndex(info, codepoint), advanceWidth, leftSideBearing);
}

pub fn stbtt_GetCodepointVMetrics(info: ?*const stbtt_fontinfo, codepoint: i32, advanceHeight: ?*i32, topSideBearing: ?*i32) void {
    stbtt_GetGlyphVMetrics(info, stbtt_FindGlyphIndex(info, codepoint), advanceHeight, topSideBearing);
}

pub fn stbtt_GetFontVMetrics(info: ?*const stbtt_fontinfo, ascent: ?*i32, descent: ?*i32, lineGap: ?*i32) void {
    if ((ascent) != null) {
        ascent.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_116: {
            const _p_116 = info.?.data;
            const _off_116: isize = @intCast(info.?.hhea);
            const _mp_116 = switch (@typeInfo(@TypeOf(_p_116))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_116.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_116)) else _p_116,
                else => _p_116,
            };
            break :blk_116 if (_off_116 >= 0) _mp_116 + @as(usize, @intCast(_off_116)) else _mp_116 - @as(usize, @abs(_off_116));
        }) + 4))));
    }
    if ((descent) != null) {
        descent.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_117: {
            const _p_117 = info.?.data;
            const _off_117: isize = @intCast(info.?.hhea);
            const _mp_117 = switch (@typeInfo(@TypeOf(_p_117))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_117.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_117)) else _p_117,
                else => _p_117,
            };
            break :blk_117 if (_off_117 >= 0) _mp_117 + @as(usize, @intCast(_off_117)) else _mp_117 - @as(usize, @abs(_off_117));
        }) + 6))));
    }
    if ((lineGap) != null) {
        lineGap.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_118: {
            const _p_118 = info.?.data;
            const _off_118: isize = @intCast(info.?.hhea);
            const _mp_118 = switch (@typeInfo(@TypeOf(_p_118))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_118.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_118)) else _p_118,
                else => _p_118,
            };
            break :blk_118 if (_off_118 >= 0) _mp_118 + @as(usize, @intCast(_off_118)) else _mp_118 - @as(usize, @abs(_off_118));
        }) + 8))));
    }
}

pub fn stbtt_GetFontHMetrics(info: ?*const stbtt_fontinfo, vertTypoAscender: ?*i32, vertTypoDescender: ?*i32, vertTypoLineGap: ?*i32) void {
    if ((vertTypoAscender) != null) {
        vertTypoAscender.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_119: {
            const _p_119 = info.?.data;
            const _off_119: isize = @intCast(info.?.vhea);
            const _mp_119 = switch (@typeInfo(@TypeOf(_p_119))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_119.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_119)) else _p_119,
                else => _p_119,
            };
            break :blk_119 if (_off_119 >= 0) _mp_119 + @as(usize, @intCast(_off_119)) else _mp_119 - @as(usize, @abs(_off_119));
        }) + 4))));
    }
    if ((vertTypoDescender) != null) {
        vertTypoDescender.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_120: {
            const _p_120 = info.?.data;
            const _off_120: isize = @intCast(info.?.vhea);
            const _mp_120 = switch (@typeInfo(@TypeOf(_p_120))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_120.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_120)) else _p_120,
                else => _p_120,
            };
            break :blk_120 if (_off_120 >= 0) _mp_120 + @as(usize, @intCast(_off_120)) else _mp_120 - @as(usize, @abs(_off_120));
        }) + 6))));
    }
    if ((vertTypoLineGap) != null) {
        vertTypoLineGap.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_121: {
            const _p_121 = info.?.data;
            const _off_121: isize = @intCast(info.?.vhea);
            const _mp_121 = switch (@typeInfo(@TypeOf(_p_121))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_121.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_121)) else _p_121,
                else => _p_121,
            };
            break :blk_121 if (_off_121 >= 0) _mp_121 + @as(usize, @intCast(_off_121)) else _mp_121 - @as(usize, @abs(_off_121));
        }) + 8))));
    }
}

pub fn stbtt_GetFontVMetricsOS2(info: ?*const stbtt_fontinfo, typoAscent: ?*i32, typoDescent: ?*i32, typoLineGap: ?*i32) i32 {
    const tab: i32 = @as(i32, @bitCast(stbtt__find_table(info.?.data, @as(u32, @bitCast(info.?.fontstart)), "OS/2")));
    if (!((tab) != 0)) {
        return 0;
    }
    if ((typoAscent) != null) {
        typoAscent.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_122: {
            const _p_122 = info.?.data;
            const _off_122: isize = @intCast(tab);
            const _mp_122 = switch (@typeInfo(@TypeOf(_p_122))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_122.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_122)) else _p_122,
                else => _p_122,
            };
            break :blk_122 if (_off_122 >= 0) _mp_122 + @as(usize, @intCast(_off_122)) else _mp_122 - @as(usize, @abs(_off_122));
        }) + 68))));
    }
    if ((typoDescent) != null) {
        typoDescent.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_123: {
            const _p_123 = info.?.data;
            const _off_123: isize = @intCast(tab);
            const _mp_123 = switch (@typeInfo(@TypeOf(_p_123))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_123.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_123)) else _p_123,
                else => _p_123,
            };
            break :blk_123 if (_off_123 >= 0) _mp_123 + @as(usize, @intCast(_off_123)) else _mp_123 - @as(usize, @abs(_off_123));
        }) + 70))));
    }
    if ((typoLineGap) != null) {
        typoLineGap.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_124: {
            const _p_124 = info.?.data;
            const _off_124: isize = @intCast(tab);
            const _mp_124 = switch (@typeInfo(@TypeOf(_p_124))) {
                .pointer => |_zpi| if (_zpi.size == .slice) _p_124.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_124)) else _p_124,
                else => _p_124,
            };
            break :blk_124 if (_off_124 >= 0) _mp_124 + @as(usize, @intCast(_off_124)) else _mp_124 - @as(usize, @abs(_off_124));
        }) + 72))));
    }
    return 1;
}

pub fn stbtt_GetFontBoundingBox(info: ?*const stbtt_fontinfo, x0: ?*i32, y0: ?*i32, x1: ?*i32, y1: ?*i32) void {
    x0.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_125: {
        const _p_125 = info.?.data;
        const _off_125: isize = @intCast(info.?.head);
        const _mp_125 = switch (@typeInfo(@TypeOf(_p_125))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_125.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_125)) else _p_125,
            else => _p_125,
        };
        break :blk_125 if (_off_125 >= 0) _mp_125 + @as(usize, @intCast(_off_125)) else _mp_125 - @as(usize, @abs(_off_125));
    }) + 36))));
    y0.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_126: {
        const _p_126 = info.?.data;
        const _off_126: isize = @intCast(info.?.head);
        const _mp_126 = switch (@typeInfo(@TypeOf(_p_126))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_126.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_126)) else _p_126,
            else => _p_126,
        };
        break :blk_126 if (_off_126 >= 0) _mp_126 + @as(usize, @intCast(_off_126)) else _mp_126 - @as(usize, @abs(_off_126));
    }) + 38))));
    x1.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_127: {
        const _p_127 = info.?.data;
        const _off_127: isize = @intCast(info.?.head);
        const _mp_127 = switch (@typeInfo(@TypeOf(_p_127))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_127.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_127)) else _p_127,
            else => _p_127,
        };
        break :blk_127 if (_off_127 >= 0) _mp_127 + @as(usize, @intCast(_off_127)) else _mp_127 - @as(usize, @abs(_off_127));
    }) + 40))));
    y1.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_128: {
        const _p_128 = info.?.data;
        const _off_128: isize = @intCast(info.?.head);
        const _mp_128 = switch (@typeInfo(@TypeOf(_p_128))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_128.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_128)) else _p_128,
            else => _p_128,
        };
        break :blk_128 if (_off_128 >= 0) _mp_128 + @as(usize, @intCast(_off_128)) else _mp_128 - @as(usize, @abs(_off_128));
    }) + 42))));
}

pub fn stbtt_GetFontUnderlineMetrics(info: ?*const stbtt_fontinfo, position: ?*i32, thickness: ?*i32) i32 {
    const tab: i32 = @as(i32, @bitCast(stbtt__find_table(info.?.data, @as(u32, @bitCast(info.?.fontstart)), "post")));
    if (!((tab) != 0)) {
        return 0;
    }
    position.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_129: {
        const _p_129 = info.?.data;
        const _off_129: isize = @intCast(tab);
        const _mp_129 = switch (@typeInfo(@TypeOf(_p_129))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_129.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_129)) else _p_129,
            else => _p_129,
        };
        break :blk_129 if (_off_129 >= 0) _mp_129 + @as(usize, @intCast(_off_129)) else _mp_129 - @as(usize, @abs(_off_129));
    }) + 8))));
    thickness.?.* = @as(i32, @intCast(ttSHORT(@ptrCast((blk_130: {
        const _p_130 = info.?.data;
        const _off_130: isize = @intCast(tab);
        const _mp_130 = switch (@typeInfo(@TypeOf(_p_130))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_130.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_130)) else _p_130,
            else => _p_130,
        };
        break :blk_130 if (_off_130 >= 0) _mp_130 + @as(usize, @intCast(_off_130)) else _mp_130 - @as(usize, @abs(_off_130));
    }) + 10))));
    return 1;
}

pub fn stbtt_ScaleForPixelHeight(info: ?*const stbtt_fontinfo, height: f32) f32 {
    const fheight: i32 = @as(i32, @intCast(ttSHORT(@ptrCast((blk_131: {
        const _p_131 = info.?.data;
        const _off_131: isize = @intCast(info.?.hhea);
        const _mp_131 = switch (@typeInfo(@TypeOf(_p_131))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_131.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_131)) else _p_131,
            else => _p_131,
        };
        break :blk_131 if (_off_131 >= 0) _mp_131 + @as(usize, @intCast(_off_131)) else _mp_131 - @as(usize, @abs(_off_131));
    }) + 4)))) - @as(i32, @intCast(ttSHORT(@ptrCast((blk_132: {
        const _p_132 = info.?.data;
        const _off_132: isize = @intCast(info.?.hhea);
        const _mp_132 = switch (@typeInfo(@TypeOf(_p_132))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_132.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_132)) else _p_132,
            else => _p_132,
        };
        break :blk_132 if (_off_132 >= 0) _mp_132 + @as(usize, @intCast(_off_132)) else _mp_132 - @as(usize, @abs(_off_132));
    }) + 6))));
    return height / @as(f32, @floatFromInt(fheight));
}

pub fn stbtt_ScaleForPixelWidth(info: ?*const stbtt_fontinfo, width: f32) f32 {
    const fwidth: i32 = @as(i32, @intCast(ttSHORT(@ptrCast((blk_133: {
        const _p_133 = info.?.data;
        const _off_133: isize = @intCast(info.?.hhea);
        const _mp_133 = switch (@typeInfo(@TypeOf(_p_133))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_133.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_133)) else _p_133,
            else => _p_133,
        };
        break :blk_133 if (_off_133 >= 0) _mp_133 + @as(usize, @intCast(_off_133)) else _mp_133 - @as(usize, @abs(_off_133));
    }) + 10)))) - @as(i32, @intCast(ttSHORT(@ptrCast((blk_134: {
        const _p_134 = info.?.data;
        const _off_134: isize = @intCast(info.?.hhea);
        const _mp_134 = switch (@typeInfo(@TypeOf(_p_134))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_134.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_134)) else _p_134,
            else => _p_134,
        };
        break :blk_134 if (_off_134 >= 0) _mp_134 + @as(usize, @intCast(_off_134)) else _mp_134 - @as(usize, @abs(_off_134));
    }) + 12))));
    return width / @as(f32, @floatFromInt(fwidth));
}

pub fn stbtt_ScaleForMappingEmToPixels(info: ?*const stbtt_fontinfo, pixels: f32) f32 {
    const unitsPerEm: i32 = @as(i32, @intCast(ttUSHORT(@ptrCast((blk_135: {
        const _p_135 = info.?.data;
        const _off_135: isize = @intCast(info.?.head);
        const _mp_135 = switch (@typeInfo(@TypeOf(_p_135))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_135.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_135)) else _p_135,
            else => _p_135,
        };
        break :blk_135 if (_off_135 >= 0) _mp_135 + @as(usize, @intCast(_off_135)) else _mp_135 - @as(usize, @abs(_off_135));
    }) + 18))));
    return pixels / @as(f32, @floatFromInt(unitsPerEm));
}

pub fn stbtt_FreeShape(info: ?*const stbtt_fontinfo, v: ?*stbtt_vertex) void {
    _ = (info.?.userdata);
    free(@as(?*anyopaque, @ptrCast(v)));
}

pub fn stbtt_FindSVGDoc(info: ?*const stbtt_fontinfo, gl: i32) ?*u8 {
    var i: i32 = 0;
    const data: [*]stbtt_uint8 = info.?.data;
    const svg_doc_list: [*]stbtt_uint8 = @ptrCast(@alignCast((blk_136: {
        const _p_136 = data;
        const _off_136: isize = @intCast(stbtt__get_svg(@constCast(info)));
        const _mp_136 = switch (@typeInfo(@TypeOf(_p_136))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_136.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_136)) else _p_136,
            else => _p_136,
        };
        break :blk_136 if (_off_136 >= 0) _mp_136 + @as(usize, @intCast(_off_136)) else _mp_136 - @as(usize, @abs(_off_136));
    })));
    const numEntries: i32 = @as(i32, @intCast(ttUSHORT(svg_doc_list)));
    const svg_docs: [*]stbtt_uint8 = @ptrCast(@alignCast(svg_doc_list + 2));
    {
        i = 0;
        while (i < numEntries) : (i += 1) {
            const svg_doc: [*]stbtt_uint8 = @ptrCast(@alignCast((blk_137: {
                const _p_137 = svg_docs;
                const _off_137: isize = @intCast((12 * i));
                const _mp_137 = switch (@typeInfo(@TypeOf(_p_137))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_137.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_137)) else _p_137,
                    else => _p_137,
                };
                break :blk_137 if (_off_137 >= 0) _mp_137 + @as(usize, @intCast(_off_137)) else _mp_137 - @as(usize, @abs(_off_137));
            })));
            if ((gl >= @as(i32, @intCast(ttUSHORT(svg_doc)))) and (gl <= @as(i32, @intCast(ttUSHORT(@ptrCast(svg_doc + 2)))))) {
                return @ptrCast(svg_doc);
            }
        }
    }
    return null;
}

pub fn stbtt_GetGlyphSVG(info: ?*const stbtt_fontinfo, gl: i32, svg: ?*?[*:0]const u8) i32 {
    const data: [*]stbtt_uint8 = info.?.data;
    var svg_doc: ?[*]stbtt_uint8 = null;
    if (info.?.svg == 0) {
        return 0;
    }
    svg_doc = @ptrCast(stbtt_FindSVGDoc(info, gl));
    if (svg_doc != null) {
        svg.?.* = (blk_138: {
            const _LhsT_139 = @TypeOf(svg.?.*);
            const _as_139 = (blk_139: {
                const _cp = (blk_140: {
                    const _p_140 = @as([*]u8, @ptrCast(@alignCast(@as(?*u8, @ptrCast(@alignCast(data))).?)));
                    const _off_140: isize = @intCast(info.?.svg);
                    const _mp_140 = switch (@typeInfo(@TypeOf(_p_140))) {
                        .pointer => |_zpi| if (_zpi.size == .slice) _p_140.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_140)) else _p_140,
                        else => _p_140,
                    };
                    break :blk_140 if (_off_140 >= 0) _mp_140 + @as(usize, @intCast(_off_140)) else _mp_140 - @as(usize, @abs(_off_140));
                }) + @as(usize, @intCast(ttULONG(@ptrCast((svg_doc).? + 4))));
                break :blk_139 switch (@typeInfo(@TypeOf(_cp))) {
                    .optional => if (_cp) |_p| (if (@typeInfo(@TypeOf(_p)) == .pointer and @typeInfo(@TypeOf(_p)).pointer.size == .slice) @as(?[]const u8, _p) else @as(?[]const u8, std.mem.sliceTo(@as([*:0]const u8, @ptrCast(_p)), 0))) else null,
                    .pointer => |_zpi| if (_zpi.size == .slice) @as(?[]const u8, _cp) else @as(?[]const u8, std.mem.sliceTo(@as([*:0]const u8, @ptrCast(_cp)), 0)),
                    else => null,
                };
            });
            const _lhs_is_slice_139 = comptime (@typeInfo(_LhsT_139) == .optional and @typeInfo(@typeInfo(_LhsT_139).optional.child) == .pointer and @typeInfo(@typeInfo(_LhsT_139).optional.child).pointer.size == .slice);
            const _lhs_is_cstr_139 = comptime (@typeInfo(_LhsT_139) == .optional and @typeInfo(@typeInfo(_LhsT_139).optional.child) == .pointer and @typeInfo(@typeInfo(_LhsT_139).optional.child).pointer.size == .many and @typeInfo(@typeInfo(_LhsT_139).optional.child).pointer.sentinel_ptr != null);
            const _lhs_is_char_ptr_139 = comptime (@typeInfo(_LhsT_139) == .optional and @typeInfo(@typeInfo(_LhsT_139).optional.child) == .pointer and @typeInfo(@typeInfo(_LhsT_139).optional.child).pointer.size == .one and (@typeInfo(@typeInfo(_LhsT_139).optional.child).pointer.child == u8 or @typeInfo(@typeInfo(_LhsT_139).optional.child).pointer.child == i32));
            break :blk_138 if (_lhs_is_slice_139) switch (@typeInfo(@TypeOf(_as_139))) {
                .optional => |_zoi| if (@typeInfo(_zoi.child) == .pointer and @typeInfo(_zoi.child).pointer.size == .many and @typeInfo(_zoi.child).pointer.sentinel_ptr != null) (if (_as_139) |_p| @as(?[]const u8, std.mem.span(_p)) else null) else if (@typeInfo(_zoi.child) == .pointer and @typeInfo(_zoi.child).pointer.size != .slice) (if (_as_139) |_p| @as(?[]const u8, std.mem.span(@as([*:0]const u8, @ptrCast(_p)))) else null) else _as_139,
                .pointer => |_zpi| if (_zpi.size == .many and _zpi.sentinel_ptr != null) @as(?[]const u8, std.mem.span(_as_139)) else if (_zpi.size != .slice) @as(?[]const u8, std.mem.span(@as([*:0]const u8, @ptrCast(_as_139)))) else _as_139,
                else => _as_139,
            } else if (_lhs_is_cstr_139) switch (@typeInfo(@TypeOf(_as_139))) {
                .optional => |_zoi| if (@typeInfo(_zoi.child) == .pointer and @typeInfo(_zoi.child).pointer.size == .slice) (if (_as_139) |_s| (if (_s.len == 0) @as(?[*:0]const u8, &[_:0]u8{}) else @as(?[*:0]const u8, @ptrCast(_s.ptr))) else null) else _as_139,
                .pointer => |_zpi| if (_zpi.size == .slice) (if (_as_139.len == 0) @as(?[*:0]const u8, &[_:0]u8{}) else @as(?[*:0]const u8, @ptrCast(_as_139.ptr))) else _as_139,
                else => _as_139,
            } else if (_lhs_is_char_ptr_139) switch (@typeInfo(@TypeOf(_as_139))) {
                .optional => |_zoi| if (@typeInfo(_zoi.child) == .pointer and @typeInfo(_zoi.child).pointer.size == .slice) (if (_as_139) |_s| (if (_s.len == 0) @as(_LhsT_139, @ptrCast(@constCast(&[_:0]u8{}))) else @as(_LhsT_139, @ptrCast(@constCast(_s.ptr)))) else null) else _as_139,
                .pointer => |_zpi| if (_zpi.size == .slice) (if (_as_139.len == 0) @as(_LhsT_139, @ptrCast(@constCast(&[_:0]u8{}))) else @as(_LhsT_139, @ptrCast(@constCast(_as_139.ptr)))) else _as_139,
                else => _as_139,
            } else _as_139;
        });
        return @as(i32, @bitCast(ttULONG(@ptrCast((svg_doc).? + 8))));
    } else {
        return 0;
    }
}

pub fn stbtt_GetCodepointSVG(info: ?*const stbtt_fontinfo, unicode_codepoint: i32, svg: ?*?[*:0]const u8) i32 {
    return stbtt_GetGlyphSVG(info, stbtt_FindGlyphIndex(info, unicode_codepoint), svg);
}

pub fn stbtt_GetGlyphBitmapBoxSubpixel(font: ?*const stbtt_fontinfo, glyph: i32, scale_x: f32, scale_y: f32, shift_x: f32, shift_y: f32, ix0: ?*i32, iy0: ?*i32, ix1: ?*i32, iy1: ?*i32) void {
    var x0: i32 = 0;
    var y0: i32 = 0;
    var x1: i32 = 0;
    var y1: i32 = 0;
    if (!((stbtt_GetGlyphBox(font, glyph, &x0, &y0, &x1, &y1)) != 0)) {
        // e.g. space character
        if ((ix0) != null) {
            ix0.?.* = 0;
        }
        if ((iy0) != null) {
            iy0.?.* = 0;
        }
        if ((ix1) != null) {
            ix1.?.* = 0;
        }
        if ((iy1) != null) {
            iy1.?.* = 0;
        }
    } else {
        // move to integral bboxes (treating pixels as little squares, what pixels get touched)?
        if ((ix0) != null) {
            ix0.?.* = (@as(i32, @intFromFloat(@floor(@as(f64, @floatCast(@as(f32, @floatFromInt(x0)) * scale_x + shift_x))))));
        }
        if ((iy0) != null) {
            iy0.?.* = (@as(i32, @intFromFloat(@floor(@as(f64, @floatCast(@as(f32, @floatFromInt(-y1)) * scale_y + shift_y))))));
        }
        if ((ix1) != null) {
            ix1.?.* = (@as(i32, @intFromFloat(@ceil(@as(f64, @floatCast(@as(f32, @floatFromInt(x1)) * scale_x + shift_x))))));
        }
        if ((iy1) != null) {
            iy1.?.* = (@as(i32, @intFromFloat(@ceil(@as(f64, @floatCast(@as(f32, @floatFromInt(-y0)) * scale_y + shift_y))))));
        }
    }
}

pub fn stbtt_GetGlyphBitmapBox(font: ?*const stbtt_fontinfo, glyph: i32, scale_x: f32, scale_y: f32, ix0: ?*i32, iy0: ?*i32, ix1: ?*i32, iy1: ?*i32) void {
    stbtt_GetGlyphBitmapBoxSubpixel(font, glyph, scale_x, scale_y, 0.0, 0.0, ix0, iy0, ix1, iy1);
}

pub fn stbtt_GetCodepointBitmapBoxSubpixel(font: ?*const stbtt_fontinfo, codepoint: i32, scale_x: f32, scale_y: f32, shift_x: f32, shift_y: f32, ix0: ?*i32, iy0: ?*i32, ix1: ?*i32, iy1: ?*i32) void {
    stbtt_GetGlyphBitmapBoxSubpixel(font, stbtt_FindGlyphIndex(font, codepoint), scale_x, scale_y, shift_x, shift_y, ix0, iy0, ix1, iy1);
}

pub fn stbtt_GetCodepointBitmapBox(font: ?*const stbtt_fontinfo, codepoint: i32, scale_x: f32, scale_y: f32, ix0: ?*i32, iy0: ?*i32, ix1: ?*i32, iy1: ?*i32) void {
    stbtt_GetCodepointBitmapBoxSubpixel(font, codepoint, scale_x, scale_y, 0.0, 0.0, ix0, iy0, ix1, iy1);
}

pub fn stbtt__hheap_alloc(hh: ?*stbtt__hheap, size: usize, userdata: ?*anyopaque) ?*anyopaque {
    _ = userdata;
    if ((hh.?.first_free) != null) {
        const p: ?*anyopaque = hh.?.first_free;
        hh.?.first_free = @as(?*?*anyopaque, @ptrCast(@alignCast(p))).?.*;
        return p;
    } else {
        if (hh.?.num_remaining_in_head_chunk == 0) {
            const count: i32 = (if (size < 32) 2000 else if (size < 128) @as(i32, 800) else @as(i32, 100));
            const c: ?*stbtt__hheap_chunk = @as(?*stbtt__hheap_chunk, @ptrCast(@alignCast(((blk_141: {
                break :blk_141 malloc(@sizeOf(stbtt__hheap_chunk) +% size *% @as(usize, @bitCast(@as(isize, @intCast(count)))));
            })))));
            if (c == null) {
                return (null);
            }
            c.?.next = hh.?.head;
            hh.?.head = c;
            hh.?.num_remaining_in_head_chunk = count;
        }
        hh.?.num_remaining_in_head_chunk -= 1;
        return @ptrCast(@as(?*anyopaque, @ptrCast(@as([*]u8, @ptrCast(@alignCast(@as(?*u8, @ptrCast(@alignCast((hh.?.head)))).?))) + @sizeOf(stbtt__hheap_chunk) + (size *% @as(usize, @bitCast(@as(isize, @intCast(hh.?.num_remaining_in_head_chunk))))))));
    }
}

pub fn stbtt__hheap_free(hh: ?*stbtt__hheap, p: ?*anyopaque) void {
    @as(?*?*anyopaque, @ptrCast(@alignCast(p))).?.* = hh.?.first_free;
    hh.?.first_free = p;
}

pub fn stbtt__hheap_cleanup(hh: ?*stbtt__hheap, userdata: ?*anyopaque) void {
    _ = userdata;
    var c: ?*stbtt__hheap_chunk = hh.?.head;
    while ((c) != null) {
        const n: ?*stbtt__hheap_chunk = c.?.next;
        free(@as(?*anyopaque, @ptrCast(c)));
        c = n;
    }
}

pub fn stbtt__new_active(hh: ?*stbtt__hheap, e: [*]stbtt__edge, off_x: i32, start_point: f32, userdata: ?*anyopaque) ?*stbtt__active_edge {
    const z: ?*stbtt__active_edge = @as(?*stbtt__active_edge, @ptrCast(@alignCast(stbtt__hheap_alloc(hh, @sizeOf(stbtt__active_edge), userdata))));
    const dxdy: f32 = (e[0].x1 - e[0].x0) / (e[0].y1 - e[0].y0);
    // STBTT_assert(e->y0 <= start_point);
    if (!((z) != null)) {
        return z;
    }
    z.?.fdx = dxdy;
    z.?.fdy = if (dxdy != 0.0) @as(f32, (1.0 / dxdy)) else @as(f32, 0.0);
    z.?.fx = e[0].x0 + dxdy * (start_point - e[0].y0);
    z.?.fx -= @as(f32, @floatFromInt(off_x));
    z.?.direction = if ((e[0].invert) != 0) @as(f32, 1.0) else @as(f32, -1.0);
    z.?.sy = e[0].y0;
    z.?.ey = e[0].y1;
    z.?.next = null;
    return z;
}

// the edge passed in here does not cross the vertical line at x or the vertical line at x+1
// (i.e. it has already been clipped to those)
pub fn stbtt__handle_clipped_edge(scanline: [*]f32, x: i32, e: ?*stbtt__active_edge, x0_arg: f32, y0_arg: f32, x1_arg: f32, y1_arg: f32) void {
    var x0 = x0_arg;
    var y0 = y0_arg;
    var x1 = x1_arg;
    var y1 = y1_arg;
    if (y0 == y1) {
        return;
    }
    if (y0 > e.?.ey) {
        return;
    }
    if (y1 < e.?.sy) {
        return;
    }
    if (y0 < e.?.sy) {
        x0 += (x1 - x0) * (e.?.sy - y0) / (y1 - y0);
        y0 = e.?.sy;
    }
    if (y1 > e.?.ey) {
        x1 += (x1 - x0) * (e.?.ey - y1) / (y1 - y0);
        y1 = e.?.ey;
    }
    if (x0 == @as(f32, @floatFromInt(x))) {} else if (x0 == @as(f32, @floatFromInt(x + 1))) {} else if (x0 <= @as(f32, @floatFromInt(x))) {} else if (x0 >= @as(f32, @floatFromInt(x + 1))) {} else {}
    if (x0 <= @as(f32, @floatFromInt(x)) and x1 <= @as(f32, @floatFromInt(x))) {
        scanline[@as(usize, @intCast(x))] += e.?.direction * (y1 - y0);
    } else if (x0 >= @as(f32, @floatFromInt(x + 1)) and x1 >= @as(f32, @floatFromInt(x + 1))) {} else {
        scanline[@as(usize, @intCast(x))] += e.?.direction * (y1 - y0) * (1.0 - ((x0 - @as(f32, @floatFromInt(x))) + (x1 - @as(f32, @floatFromInt(x)))) / 2.0);
    }
}

pub fn stbtt__fill_active_edges_new(scanline: [*]f32, scanline_fill: [*]f32, len: i32, e_arg: ?*stbtt__active_edge, y_top: f32) void {
    var e = e_arg;
    const y_bottom: f32 = y_top + 1.0;
    while ((e) != null) {
        // compute intersection points with top & bottom
        if (e.?.fdx == 0.0) {
            const x0: f32 = e.?.fx;
            if (x0 < @as(f32, @floatFromInt(len))) {
                if (x0 >= 0.0) {
                    stbtt__handle_clipped_edge(scanline, @as(i32, @intFromFloat(x0)), e, x0, y_top, x0, y_bottom);
                    stbtt__handle_clipped_edge(@ptrCast(scanline_fill - 1), @as(i32, @intFromFloat(x0)) + 1, e, x0, y_top, x0, y_bottom);
                } else {
                    stbtt__handle_clipped_edge(@ptrCast(scanline_fill - 1), 0, e, x0, y_top, x0, y_bottom);
                }
            }
        } else {
            var x0: f32 = e.?.fx;
            var dx: f32 = e.?.fdx;
            var xb: f32 = x0 + dx;
            var x_top: f32 = 0.0;
            var x_bottom: f32 = 0.0;
            var sy0: f32 = 0.0;
            var sy1: f32 = 0.0;
            var dy: f32 = e.?.fdy;
            // compute endpoints of line segment clipped to this scanline (if the
            // line segment starts on this scanline. x0 is the intersection of the
            // line with y_top, but that may be off the line segment.
            if (e.?.sy > y_top) {
                x_top = x0 + dx * (e.?.sy - y_top);
                sy0 = e.?.sy;
            } else {
                x_top = x0;
                sy0 = y_top;
            }
            if (e.?.ey < y_bottom) {
                x_bottom = x0 + dx * (e.?.ey - y_top);
                sy1 = e.?.ey;
            } else {
                x_bottom = xb;
                sy1 = y_bottom;
            }
            if (x_top >= 0.0 and x_bottom >= 0.0 and x_top < @as(f32, @floatFromInt(len)) and x_bottom < @as(f32, @floatFromInt(len))) {
                if (@as(i32, @intFromFloat(x_top)) == @as(i32, @intFromFloat(x_bottom))) {
                    var height: f32 = 0.0;
                    // simple case, only spans one pixel
                    const x: i32 = @as(i32, @intFromFloat(x_top));
                    height = (sy1 - sy0) * e.?.direction;
                    scanline[@as(usize, @intCast(x))] += stbtt__position_trapezoid_area(height, x_top, @as(f32, @floatFromInt(x)) + 1.0, x_bottom, @as(f32, @floatFromInt(x)) + 1.0);
                    scanline_fill[@as(usize, @intCast(x))] += height;
                } else {
                    var x: i32 = 0;
                    var x1: i32 = 0;
                    var x2: i32 = 0;
                    var y_crossing: f32 = 0.0;
                    var y_final: f32 = 0.0;
                    var step: f32 = 0.0;
                    var sign: f32 = 0.0;
                    var area: f32 = 0.0;
                    // covers 2+ pixels
                    if (x_top > x_bottom) {
                        // flip scanline vertically; signed area is the same
                        var t: f32 = 0.0;
                        sy0 = y_bottom - (sy0 - y_top);
                        sy1 = y_bottom - (sy1 - y_top);
                        t = sy0;
                        sy0 = sy1;
                        sy1 = t;
                        t = x_bottom;
                        x_bottom = x_top;
                        x_top = t;
                        dx = -dx;
                        dy = -dy;
                        t = x0;
                        x0 = xb;
                        xb = t;
                    }
                    x1 = @as(i32, @intFromFloat(x_top));
                    x2 = @as(i32, @intFromFloat(x_bottom));
                    // compute intersection with y axis at x1+1
                    y_crossing = y_top + dy * (@as(f32, @floatFromInt(x1 + 1)) - x0);
                    // compute intersection with y axis at x2
                    y_final = y_top + dy * (@as(f32, @floatFromInt(x2)) - x0);
                    // if x2 is right at the right edge of x1, y_crossing can blow up, github #1057
                    // @TODO: maybe test against sy1 rather than y_bottom?
                    if (y_crossing > y_bottom) {
                        y_crossing = y_bottom;
                    }
                    sign = e.?.direction;
                    // area of the rectangle covered from sy0..y_crossing
                    area = sign * (y_crossing - sy0);
                    // area of the triangle (x_top,sy0), (x1+1,sy0), (x1+1,y_crossing)
                    scanline[@as(usize, @intCast(x1))] += stbtt__sized_triangle_area(area, @as(f32, @floatFromInt(x1 + 1)) - x_top);
                    // check if final y_crossing is blown up; no test case for this
                    if (y_final > y_bottom) {
                        const denom: i32 = (x2 - (x1 + 1));
                        y_final = y_bottom;
                        if (denom != 0) {
                            dy = (y_final - y_crossing) / @as(f32, @floatFromInt(denom));
                        }
                    }
                    step = sign * dy * 1.0;
                    {
                        x = x1 + 1;
                        while (x < x2) : (x += 1) {
                            scanline[@as(usize, @intCast(x))] += area + step / 2.0;
                            area += step;
                        }
                    }
                    // area covered in the last pixel is the rectangle from all the pixels to the left,
                    // plus the trapezoid filled by the line segment in this pixel all the way to the right edge
                    scanline[@as(usize, @intCast(x2))] += area + sign * stbtt__position_trapezoid_area(sy1 - y_final, @as(f32, @floatFromInt(x2)), @as(f32, @floatFromInt(x2)) + 1.0, x_bottom, @as(f32, @floatFromInt(x2)) + 1.0);
                    // the rest of the line is filled based on the total height of the line segment in this pixel
                    scanline_fill[@as(usize, @intCast(x2))] += sign * (sy1 - sy0);
                }
            } else {
                // if edge goes outside of box we're drawing, we require
                // clipping logic. since this does not match the intended use
                // of this library, we use a different, very slow brute
                // force implementation
                // note though that this does happen some of the time because
                // x_top and x_bottom can be extrapolated at the top & bottom of
                // the shape and actually lie outside the bounding box
                var x: i32 = 0;
                {
                    x = 0;
                    while (x < len) : (x += 1) {
                        // rename variables to clearly-defined pairs
                        const y0: f32 = y_top;
                        const x1: f32 = @as(f32, @floatFromInt((x)));
                        const x2: f32 = @as(f32, @floatFromInt((x + 1)));
                        const x3: f32 = xb;
                        const y3: f32 = y_bottom;
                        // x = e->x + e->dx * (y-y_top)
                        // (y-y_top) = (x - e->x) / e->dx
                        // y = (x - e->x) / e->dx + y_top
                        const y1: f32 = (@as(f32, @floatFromInt(x)) - x0) / dx + y_top;
                        const y2: f32 = (@as(f32, @floatFromInt(x + 1)) - x0) / dx + y_top;
                        if (x0 < x1 and x3 > x2) {
                            stbtt__handle_clipped_edge(scanline, x, e, x0, y0, x1, y1);
                            stbtt__handle_clipped_edge(scanline, x, e, x1, y1, x2, y2);
                            stbtt__handle_clipped_edge(scanline, x, e, x2, y2, x3, y3);
                        } else if (x3 < x1 and x0 > x2) {
                            stbtt__handle_clipped_edge(scanline, x, e, x0, y0, x2, y2);
                            stbtt__handle_clipped_edge(scanline, x, e, x2, y2, x1, y1);
                            stbtt__handle_clipped_edge(scanline, x, e, x1, y1, x3, y3);
                        } else if (x0 < x1 and x3 > x1) {
                            stbtt__handle_clipped_edge(scanline, x, e, x0, y0, x1, y1);
                            stbtt__handle_clipped_edge(scanline, x, e, x1, y1, x3, y3);
                        } else if (x3 < x1 and x0 > x1) {
                            stbtt__handle_clipped_edge(scanline, x, e, x0, y0, x1, y1);
                            stbtt__handle_clipped_edge(scanline, x, e, x1, y1, x3, y3);
                        } else if (x0 < x2 and x3 > x2) {
                            stbtt__handle_clipped_edge(scanline, x, e, x0, y0, x2, y2);
                            stbtt__handle_clipped_edge(scanline, x, e, x2, y2, x3, y3);
                        } else if (x3 < x2 and x0 > x2) {
                            stbtt__handle_clipped_edge(scanline, x, e, x0, y0, x2, y2);
                            stbtt__handle_clipped_edge(scanline, x, e, x2, y2, x3, y3);
                        } else {
                            stbtt__handle_clipped_edge(scanline, x, e, x0, y0, x3, y3);
                        }
                    }
                }
            }
        }
        e = e.?.next;
    }
}

// directly AA rasterize edges w/o supersampling
pub fn stbtt__rasterize_sorted_edges(result: ?*stbtt__bitmap, e_arg: [*]stbtt__edge, n: i32, vsubsample: i32, off_x: i32, off_y: i32, userdata: ?*anyopaque) void {
    var e = e_arg;
    var hh: stbtt__hheap = .{ .head = null, .first_free = null, .num_remaining_in_head_chunk = 0 };
    var active: ?*stbtt__active_edge = null;
    var y: i32 = 0;
    var j: i32 = 0;
    var i: i32 = 0;
    var scanline_data: [129]f32 = @splat(0.0);
    var scanline: [*]f32 = undefined;
    var scanline2: [*]f32 = undefined;
    _ = @sizeOf(@TypeOf((vsubsample)));
    if (result.?.w > 64) {
        scanline = @as([*]f32, @ptrCast(@alignCast((((blk_142: {
            break :blk_142 malloc(@as(usize, @bitCast(@as(isize, @intCast((result.?.w * 2 + 1))))) *% @sizeOf(f32));
        }))).?)));
    } else {
        scanline = &scanline_data;
    }
    scanline2 = (blk_143: {
        const _p_143 = scanline;
        const _off_143: isize = @intCast(result.?.w);
        const _mp_143 = switch (@typeInfo(@TypeOf(_p_143))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_143.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_143)) else _p_143,
            else => _p_143,
        };
        break :blk_143 if (_off_143 >= 0) _mp_143 + @as(usize, @intCast(_off_143)) else _mp_143 - @as(usize, @abs(_off_143));
    });
    y = off_y;
    e[@as(usize, @intCast(n))].y0 = @as(f32, @floatFromInt((off_y + result.?.h))) + 1.0;
    while (j < result.?.h) {
        // find center of pixel for this scanline
        const scan_y_top: f32 = @as(f32, @floatFromInt(y)) + 0.0;
        const scan_y_bottom: f32 = @as(f32, @floatFromInt(y)) + 1.0;
        var step: ?*?*stbtt__active_edge = &active;
        @memset(scanline[0..@as(usize, @bitCast(@as(isize, @intCast(result.?.w))))], 0);
        @memset(scanline2[0..@as(usize, @bitCast(@as(isize, @intCast((result.?.w + 1)))))], 0);
        // update all active edges;
        // remove all active edges that terminate before the top of this scanline
        while ((step.?.*) != null) {
            const z: ?*stbtt__active_edge = step.?.*;
            if (z.?.ey <= scan_y_top) {
                step.?.* = z.?.next;
                z.?.direction = 0.0;
                stbtt__hheap_free(&hh, @as(?*anyopaque, @ptrCast(z)));
            } else {
                step = &((step.?.*).?.next);
            }
        }
        // insert all edges that start before the bottom of this scanline
        while (e[0].y0 <= scan_y_bottom) {
            if (e[0].y0 != e[0].y1) {
                const z: ?*stbtt__active_edge = stbtt__new_active(&hh, e, off_x, scan_y_top, userdata);
                if (z != null) {
                    if (j == 0 and off_y != 0) {
                        if (z.?.ey < scan_y_top) {
                            // this can happen due to subpixel positioning and some kind of fp rounding error i think
                            z.?.ey = scan_y_top;
                        }
                    }
                    // insert at front
                    z.?.next = active;
                    active = z;
                }
            }
            e += 1;
        }
        // now process all active edges
        if ((active) != null) {
            stbtt__fill_active_edges_new(scanline, @ptrCast(scanline2 + 1), result.?.w, active, scan_y_top);
        }
        {
            var sum: f32 = 0.0;
            {
                i = 0;
                while (i < result.?.w) : (i += 1) {
                    var k: f32 = 0.0;
                    var m: i32 = 0;
                    sum += scanline2[@as(usize, @intCast(i))];
                    k = scanline[@as(usize, @intCast(i))] + sum;
                    k = @as(f32, @floatCast(@abs(@as(f64, @floatCast(k))))) * 255.0 + 0.5;
                    m = @as(i32, @intFromFloat(k));
                    if (m > 255) {
                        m = 255;
                    }
                    result.?.pixels.?[@as(usize, @intCast(j * result.?.stride + i))] = @as(u8, @truncate(@as(u32, @bitCast(m))));
                }
            }
        }
        // advance all the edges
        step = &active;
        while ((step.?.*) != null) {
            const z: ?*stbtt__active_edge = step.?.*;
            z.?.fx += z.?.fdx;
            step = &((step.?.*).?.next);
        }
        y += 1;
        j += 1;
    }
    stbtt__hheap_cleanup(&hh, userdata);
    if (scanline != &scanline_data) {
        free(@ptrCast(@as(?*anyopaque, @ptrCast(scanline))));
    }
}

pub fn stbtt__sort_edges_ins_sort(p: [*]stbtt__edge, n: i32) void {
    var i: i32 = 0;
    var j: i32 = 0;
    {
        i = 1;
        while (i < n) : (i += 1) {
            var t: stbtt__edge = p[@as(usize, @intCast(i))];
            const a: ?*stbtt__edge = &t;
            j = i;
            while (j > 0) {
                const b: ?*stbtt__edge = &p[@as(usize, @intCast(j - 1))];
                const c: i32 = @as(i32, @intFromBool(((a).?.y0 < (b).?.y0)));
                if (!((c) != 0)) {
                    break;
                }
                {
                    const _rhs_144: @TypeOf(p[@as(usize, @intCast(j))]) = p[@as(usize, @intCast(j - 1))];
                    p[@as(usize, @intCast(j))] = _rhs_144;
                }
                j -= 1;
            }
            if (i != j) {
                p[@as(usize, @intCast(j))] = t;
            }
        }
    }
}

pub fn stbtt__sort_edges_quicksort(p_arg: [*]stbtt__edge, n_arg: i32) void {
    var p = p_arg;
    var n = n_arg;
    // threshold for transitioning to insertion sort
    while (n > 12) {
        var t: stbtt__edge = zestDefaultInit(stbtt__edge);
        var c01: i32 = 0;
        var c12: i32 = 0;
        var c: i32 = 0;
        var m: i32 = 0;
        var i: i32 = 0;
        var j: i32 = 0;
        // compute median of three
        m = n >> 1;
        c01 = @as(i32, @intFromBool(((&p[0]).y0 < (&p[@as(usize, @intCast(m))]).y0)));
        c12 = @as(i32, @intFromBool(((&p[@as(usize, @intCast(m))]).y0 < (&p[@as(usize, @intCast(n - 1))]).y0)));
        // if 0 >= mid >= end, or 0 < mid < end, then use mid
        if (c01 != c12) {
            // otherwise, we'll need to swap something else to middle
            var z: i32 = 0;
            c = @as(i32, @intFromBool(((&p[0]).y0 < (&p[@as(usize, @intCast(n - 1))]).y0)));
            // 0>mid && mid<n:  0>n => n; 0<n => 0
            // 0<mid && mid>n:  0>n => 0; 0<n => n
            z = if ((c == c12)) 0 else n - 1;
            t = p[@as(usize, @intCast(z))];
            {
                const _rhs_145: @TypeOf(p[@as(usize, @intCast(z))]) = p[@as(usize, @intCast(m))];
                p[@as(usize, @intCast(z))] = _rhs_145;
            }
            p[@as(usize, @intCast(m))] = t;
        }
        // now p[m] is the median-of-three
        // swap it to the beginning so it won't move around
        t = p[0];
        {
            const _rhs_146: @TypeOf(p[0]) = p[@as(usize, @intCast(m))];
            p[0] = _rhs_146;
        }
        p[@as(usize, @intCast(m))] = t;
        // partition loop
        i = 1;
        j = n - 1;
        while (true) {
            // handling of equality is crucial here
            // for sentinels & efficiency with duplicates
            while (true) : (i += 1) {
                if (!(((&p[@as(usize, @intCast(i))]).y0 < (&p[0]).y0))) {
                    break;
                }
            }
            while (true) : (j -= 1) {
                if (!(((&p[0]).y0 < (&p[@as(usize, @intCast(j))]).y0))) {
                    break;
                }
            }
            // make sure we haven't crossed
            if (i >= j) {
                break;
            }
            t = p[@as(usize, @intCast(i))];
            {
                const _rhs_147: @TypeOf(p[@as(usize, @intCast(i))]) = p[@as(usize, @intCast(j))];
                p[@as(usize, @intCast(i))] = _rhs_147;
            }
            p[@as(usize, @intCast(j))] = t;
            i += 1;
            j -= 1;
        }
        // recurse on smaller side, iterate on larger
        if (j < (n - i)) {
            stbtt__sort_edges_quicksort(p, j);
            p = (blk_148: {
                const _p_148 = p;
                const _off_148: isize = @intCast(i);
                const _mp_148 = switch (@typeInfo(@TypeOf(_p_148))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_148.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_148)) else _p_148,
                    else => _p_148,
                };
                break :blk_148 if (_off_148 >= 0) _mp_148 + @as(usize, @intCast(_off_148)) else _mp_148 - @as(usize, @abs(_off_148));
            });
            n = n - i;
        } else {
            stbtt__sort_edges_quicksort(@ptrCast((blk_149: {
                const _p_149 = p;
                const _off_149: isize = @intCast(i);
                const _mp_149 = switch (@typeInfo(@TypeOf(_p_149))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_149.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_149)) else _p_149,
                    else => _p_149,
                };
                break :blk_149 if (_off_149 >= 0) _mp_149 + @as(usize, @intCast(_off_149)) else _mp_149 - @as(usize, @abs(_off_149));
            })), n - i);
            n = j;
        }
    }
}

pub fn stbtt__sort_edges(p: [*]stbtt__edge, n: i32) void {
    stbtt__sort_edges_quicksort(p, n);
    stbtt__sort_edges_ins_sort(p, n);
}

pub fn stbtt__rasterize(result: ?*stbtt__bitmap, pts: [*]stbtt__point, wcount: [*]i32, windings: i32, scale_x: f32, scale_y: f32, shift_x: f32, shift_y: f32, off_x: i32, off_y: i32, invert: i32, userdata: ?*anyopaque) void {
    const y_scale_inv: f32 = if ((invert) != 0) -scale_y else scale_y;
    var e: ?[*]stbtt__edge = null;
    var n: i32 = 0;
    var i: i32 = 0;
    var j: i32 = 0;
    var k: i32 = 0;
    var m: i32 = 0;
    const vsubsample: i32 = 1;
    // now we have to blow out the windings into explicit edge lists
    n = 0;
    {
        i = 0;
        while (i < windings) : (i += 1) {
            n += wcount[@as(usize, @intCast(i))];
        }
    }
    e = @as(?[*]stbtt__edge, @ptrCast(@alignCast(((blk_150: {
        break :blk_150 malloc(@sizeOf(stbtt__edge) *% @as(usize, @bitCast(@as(isize, @intCast((n + 1))))));
    })))));
    if (e == null) {
        return;
    }
    n = 0;
    m = 0;
    {
        i = 0;
        while (i < windings) : (i += 1) {
            const p: [*]stbtt__point = @ptrCast(@alignCast((blk_151: {
                const _p_151 = pts;
                const _off_151: isize = @intCast(m);
                const _mp_151 = switch (@typeInfo(@TypeOf(_p_151))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_151.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_151)) else _p_151,
                    else => _p_151,
                };
                break :blk_151 if (_off_151 >= 0) _mp_151 + @as(usize, @intCast(_off_151)) else _mp_151 - @as(usize, @abs(_off_151));
            })));
            m += wcount[@as(usize, @intCast(i))];
            j = wcount[@as(usize, @intCast(i))] - 1;
            {
                k = 0;
                while (k < wcount[@as(usize, @intCast(i))]) : (j = (blk_152: {
                    const _old = k;
                    k += 1;
                    break :blk_152 _old;
                })) {
                    var a: i32 = k;
                    var b: i32 = j;
                    // skip the edge if horizontal
                    if (p[@as(usize, @intCast(j))].y == p[@as(usize, @intCast(k))].y) {
                        continue;
                    }
                    // add edge from j to k to the list
                    e.?[@as(usize, @intCast(n))].invert = 0;
                    if (if ((invert) != 0) p[@as(usize, @intCast(j))].y > p[@as(usize, @intCast(k))].y else p[@as(usize, @intCast(j))].y < p[@as(usize, @intCast(k))].y) {
                        e.?[@as(usize, @intCast(n))].invert = 1;
                        a = j;
                        b = k;
                    }
                    e.?[@as(usize, @intCast(n))].x0 = p[@as(usize, @intCast(a))].x * scale_x + shift_x;
                    e.?[@as(usize, @intCast(n))].y0 = (p[@as(usize, @intCast(a))].y * y_scale_inv + shift_y) * @as(f32, @floatFromInt(vsubsample));
                    e.?[@as(usize, @intCast(n))].x1 = p[@as(usize, @intCast(b))].x * scale_x + shift_x;
                    e.?[@as(usize, @intCast(n))].y1 = (p[@as(usize, @intCast(b))].y * y_scale_inv + shift_y) * @as(f32, @floatFromInt(vsubsample));
                    n += 1;
                }
            }
        }
    }
    // now sort the edges by their highest point (should snap to integer, and then by x)
    // STBTT_sort(e, n, sizeof(e[0]), stbtt__edge_compare);
    stbtt__sort_edges(e.?, n);
    // now, traverse the scanlines and find the intersections on each scanline, use xor winding rule
    stbtt__rasterize_sorted_edges(result, e.?, n, vsubsample, off_x, off_y, userdata);
    free(@ptrCast(@as(?*anyopaque, @ptrCast(e))));
}

pub fn stbtt__add_point(points: ?[*]stbtt__point, n: i32, x: f32, y: f32) void {
    if (!((points) != null)) {
        return;
    }
    points.?[@as(usize, @intCast(n))].x = x;
    points.?[@as(usize, @intCast(n))].y = y;
}

// tessellate until threshold p is happy... @TODO warped to compensate for non-linear stretching
pub fn stbtt__tesselate_curve(points: ?*stbtt__point, num_points: ?*i32, x0: f32, y0: f32, x1: f32, y1: f32, x2: f32, y2: f32, objspace_flatness_squared: f32, n: i32) i32 {
    // midpoint
    const mx: f32 = (x0 + 2.0 * x1 + x2) / 4.0;
    const my: f32 = (y0 + 2.0 * y1 + y2) / 4.0;
    // versus directly drawn line
    const dx: f32 = (x0 + x2) / 2.0 - mx;
    const dy: f32 = (y0 + y2) / 2.0 - my;
    if (n > 16) {
        return 1;
    }
    if (dx * dx + dy * dy > objspace_flatness_squared) {
        _ = stbtt__tesselate_curve(points, num_points, x0, y0, (x0 + x1) / 2.0, (y0 + y1) / 2.0, mx, my, objspace_flatness_squared, n + 1);
        _ = stbtt__tesselate_curve(points, num_points, mx, my, (x1 + x2) / 2.0, (y1 + y2) / 2.0, x2, y2, objspace_flatness_squared, n + 1);
    } else {
        stbtt__add_point(@ptrCast(points), num_points.?.*, x2, y2);
        num_points.?.* = num_points.?.* + 1;
    }
    return 1;
}

pub fn stbtt__tesselate_cubic(points: ?*stbtt__point, num_points: ?*i32, x0: f32, y0: f32, x1: f32, y1: f32, x2: f32, y2: f32, x3: f32, y3: f32, objspace_flatness_squared: f32, n: i32) void {
    // @TODO this "flatness" calculation is just made-up nonsense that seems to work well enough
    const dx0: f32 = x1 - x0;
    const dy0: f32 = y1 - y0;
    const dx1: f32 = x2 - x1;
    const dy1: f32 = y2 - y1;
    const dx2: f32 = x3 - x2;
    const dy2: f32 = y3 - y2;
    const dx: f32 = x3 - x0;
    const dy: f32 = y3 - y0;
    const longlen: f32 = @as(f32, @floatCast((@sqrt(@as(f64, @floatCast(dx0 * dx0 + dy0 * dy0))) + @sqrt(@as(f64, @floatCast(dx1 * dx1 + dy1 * dy1))) + @sqrt(@as(f64, @floatCast(dx2 * dx2 + dy2 * dy2))))));
    const shortlen: f32 = @as(f32, @floatCast(@sqrt(@as(f64, @floatCast(dx * dx + dy * dy)))));
    const flatness_squared: f32 = longlen * longlen - shortlen * shortlen;
    if (n > 16) {
        return;
    }
    if (flatness_squared > objspace_flatness_squared) {
        const x01: f32 = (x0 + x1) / 2.0;
        const y01: f32 = (y0 + y1) / 2.0;
        const x12: f32 = (x1 + x2) / 2.0;
        const y12: f32 = (y1 + y2) / 2.0;
        const x23: f32 = (x2 + x3) / 2.0;
        const y23: f32 = (y2 + y3) / 2.0;
        const xa: f32 = (x01 + x12) / 2.0;
        const ya: f32 = (y01 + y12) / 2.0;
        const xb: f32 = (x12 + x23) / 2.0;
        const yb: f32 = (y12 + y23) / 2.0;
        const mx: f32 = (xa + xb) / 2.0;
        const my: f32 = (ya + yb) / 2.0;
        stbtt__tesselate_cubic(points, num_points, x0, y0, x01, y01, xa, ya, mx, my, objspace_flatness_squared, n + 1);
        stbtt__tesselate_cubic(points, num_points, mx, my, xb, yb, x23, y23, x3, y3, objspace_flatness_squared, n + 1);
    } else {
        stbtt__add_point(@ptrCast(points), num_points.?.*, x3, y3);
        num_points.?.* = num_points.?.* + 1;
    }
}

// returns number of contours
pub fn stbtt_FlattenCurves(vertices: [*]stbtt_vertex, num_verts: i32, objspace_flatness: f32, contour_lengths: ?*?*i32, num_contours: ?*i32, userdata: ?*anyopaque) ?*stbtt__point {
    _ = userdata;
    var points: ?*stbtt__point = null;
    var num_points: i32 = 0;
    const objspace_flatness_squared: f32 = objspace_flatness * objspace_flatness;
    var i: i32 = 0;
    var n: i32 = 0;
    var start: i32 = 0;
    var pass: i32 = 0;
    // count how many "moves" there are to get the contour count
    {
        i = 0;
        while (i < num_verts) : (i += 1) {
            if (@as(i32, @intCast(vertices[@as(usize, @intCast(i))].type)) == STBTT_vmove) {
                n += 1;
            }
        }
    }
    num_contours.?.* = n;
    if (n == 0) {
        return null;
    }
    contour_lengths.?.* = @as(?*i32, @ptrCast(@alignCast(((blk_153: {
        break :blk_153 malloc(@sizeOf(i32) *% @as(usize, @bitCast(@as(isize, @intCast(n)))));
    })))));
    if (contour_lengths.?.* == null) {
        num_contours.?.* = 0;
        return null;
    }
    var _goto_pc_0: enum { s0, s1 } = .s0;
    _goto_0: while (true) {
        switch (_goto_pc_0) {
            .s0 => {
                // make two passes through the points so we don't need to realloc
                {
                    pass = 0;
                    while (pass < 2) : (pass += 1) {
                        var x: f32 = 0.0;
                        var y: f32 = 0.0;
                        if (pass == 1) {
                            points = @as(?*stbtt__point, @ptrCast(@alignCast(((blk_154: {
                                break :blk_154 malloc(@as(usize, @bitCast(@as(isize, @intCast(num_points)))) *% @sizeOf(stbtt__point));
                            })))));
                            if (points == null) {
                                _goto_pc_0 = .s1;
                                continue :_goto_0;
                            }
                        }
                        num_points = 0;
                        n = -1;
                        {
                            i = 0;
                            while (i < num_verts) : (i += 1) {
                                switch (@as(i32, @intCast(vertices[@as(usize, @intCast(i))].type))) {
                                    STBTT_vmove => {
                                        // start the next contour
                                        if (n >= 0) {
                                            @as([*]i32, @ptrCast(@alignCast((contour_lengths.?.*).?)))[@as(usize, @intCast(n))] = num_points - start;
                                        }
                                        n += 1;
                                        start = num_points;
                                        x = @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].x));
                                        y = @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].y));
                                        stbtt__add_point(@ptrCast(points), (blk_155: {
                                            const _old = num_points;
                                            num_points += 1;
                                            break :blk_155 _old;
                                        }), x, y);
                                    },
                                    STBTT_vline => {
                                        x = @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].x));
                                        y = @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].y));
                                        stbtt__add_point(@ptrCast(points), (blk_156: {
                                            const _old = num_points;
                                            num_points += 1;
                                            break :blk_156 _old;
                                        }), x, y);
                                    },
                                    STBTT_vcurve => {
                                        _ = stbtt__tesselate_curve(points, &num_points, x, y, @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].cx)), @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].cy)), @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].x)), @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].y)), objspace_flatness_squared, 0);
                                        x = @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].x));
                                        y = @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].y));
                                    },
                                    STBTT_vcubic => {
                                        stbtt__tesselate_cubic(points, &num_points, x, y, @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].cx)), @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].cy)), @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].cx1)), @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].cy1)), @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].x)), @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].y)), objspace_flatness_squared, 0);
                                        x = @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].x));
                                        y = @as(f32, @floatFromInt(vertices[@as(usize, @intCast(i))].y));
                                    },
                                    else => {},
                                }
                            }
                        }
                        @as([*]i32, @ptrCast(@alignCast((contour_lengths.?.*).?)))[@as(usize, @intCast(n))] = num_points - start;
                    }
                }
                return points;
            },
            .s1 => {
                free(@as(?*anyopaque, @ptrCast(points)));
                free(@as(?*anyopaque, @ptrCast(contour_lengths.?.*)));
                contour_lengths.?.* = null;
                num_contours.?.* = 0;
                return null;
            },
        }
    }
}

// rasterize a shape with quadratic beziers into a bitmap
pub fn stbtt_Rasterize(result: ?*stbtt__bitmap, flatness_in_pixels: f32, vertices: ?*stbtt_vertex, num_verts: i32, scale_x: f32, scale_y: f32, shift_x: f32, shift_y: f32, x_off: i32, y_off: i32, invert: i32, userdata: ?*anyopaque) void {
    const scale: f32 = if (scale_x > scale_y) scale_y else scale_x;
    var winding_count: i32 = 0;
    var winding_lengths: ?*i32 = null;
    const windings: ?*stbtt__point = stbtt_FlattenCurves(@ptrCast(vertices.?), num_verts, flatness_in_pixels / scale, &winding_lengths, &winding_count, userdata);
    if ((windings) != null) {
        stbtt__rasterize(result, @ptrCast(windings.?), @ptrCast(winding_lengths.?), winding_count, scale_x, scale_y, shift_x, shift_y, x_off, y_off, invert, userdata);
        free(@as(?*anyopaque, @ptrCast(winding_lengths)));
        free(@as(?*anyopaque, @ptrCast(windings)));
    }
}

pub fn stbtt_FreeBitmap(bitmap: ?*u8, userdata: ?*anyopaque) void {
    _ = userdata;
    free(@as(?*anyopaque, @ptrCast(bitmap)));
}

pub fn stbtt_GetGlyphBitmapSubpixel(info: ?*const stbtt_fontinfo, scale_x_arg: f32, scale_y_arg: f32, shift_x: f32, shift_y: f32, glyph: i32, width: ?*i32, height: ?*i32, xoff: ?*i32, yoff: ?*i32) ?*u8 {
    var scale_x = scale_x_arg;
    var scale_y = scale_y_arg;
    var ix0: i32 = 0;
    var iy0: i32 = 0;
    var ix1: i32 = 0;
    var iy1: i32 = 0;
    var gbm: stbtt__bitmap = zestDefaultInit(stbtt__bitmap);
    var vertices: ?*stbtt_vertex = null;
    const num_verts: i32 = stbtt_GetGlyphShape(info, glyph, &vertices);
    if (scale_x == 0.0) {
        scale_x = scale_y;
    }
    if (scale_y == 0.0) {
        if (scale_x == 0.0) {
            _ = (info.?.userdata);
            free(@as(?*anyopaque, @ptrCast(vertices)));
            return null;
        }
        scale_y = scale_x;
    }
    stbtt_GetGlyphBitmapBoxSubpixel(info, glyph, scale_x, scale_y, shift_x, shift_y, &ix0, &iy0, &ix1, &iy1);
    // now we get the size
    gbm.w = (ix1 - ix0);
    gbm.h = (iy1 - iy0);
    gbm.pixels = null;
    if ((width) != null) {
        width.?.* = gbm.w;
    }
    if ((height) != null) {
        height.?.* = gbm.h;
    }
    if ((xoff) != null) {
        xoff.?.* = ix0;
    }
    if ((yoff) != null) {
        yoff.?.* = iy0;
    }
    if ((gbm.w) != 0 and (gbm.h) != 0) {
        gbm.pixels = @as(?[*]u8, @ptrCast(@alignCast(((blk_157: {
            _ = (info.?.userdata);
            break :blk_157 malloc(@as(usize, @bitCast(@as(isize, @intCast(gbm.w * gbm.h)))));
        })))));
        if ((gbm.pixels) != null) {
            gbm.stride = gbm.w;
            stbtt_Rasterize(&gbm, 0.349999994, vertices, num_verts, scale_x, scale_y, shift_x, shift_y, ix0, iy0, 1, info.?.userdata);
        }
    }
    _ = (info.?.userdata);
    free(@as(?*anyopaque, @ptrCast(vertices)));
    return @ptrCast(gbm.pixels);
}

// the following functions are equivalent to the above functions, but operate
// on glyph indices instead of Unicode codepoints (for efficiency)
pub fn stbtt_GetGlyphBitmap(info: ?*const stbtt_fontinfo, scale_x: f32, scale_y: f32, glyph: i32, width: ?*i32, height: ?*i32, xoff: ?*i32, yoff: ?*i32) ?*u8 {
    return stbtt_GetGlyphBitmapSubpixel(info, scale_x, scale_y, 0.0, 0.0, glyph, width, height, xoff, yoff);
}

pub fn stbtt_MakeGlyphBitmapSubpixel(info: ?*const stbtt_fontinfo, output: [*]u8, out_w: i32, out_h: i32, out_stride: i32, scale_x: f32, scale_y: f32, shift_x: f32, shift_y: f32, glyph: i32) void {
    var ix0: i32 = 0;
    var iy0: i32 = 0;
    var vertices: ?*stbtt_vertex = null;
    const num_verts: i32 = stbtt_GetGlyphShape(info, glyph, &vertices);
    var gbm: stbtt__bitmap = zestDefaultInit(stbtt__bitmap);
    stbtt_GetGlyphBitmapBoxSubpixel(info, glyph, scale_x, scale_y, shift_x, shift_y, &ix0, &iy0, null, null);
    gbm.pixels = output;
    gbm.w = out_w;
    gbm.h = out_h;
    gbm.stride = out_stride;
    if ((gbm.w) != 0 and (gbm.h) != 0) {
        stbtt_Rasterize(&gbm, 0.349999994, vertices, num_verts, scale_x, scale_y, shift_x, shift_y, ix0, iy0, 1, info.?.userdata);
    }
    _ = (info.?.userdata);
    free(@as(?*anyopaque, @ptrCast(vertices)));
}

pub fn stbtt_MakeGlyphBitmap(info: ?*const stbtt_fontinfo, output: ?*u8, out_w: i32, out_h: i32, out_stride: i32, scale_x: f32, scale_y: f32, glyph: i32) void {
    stbtt_MakeGlyphBitmapSubpixel(info, @ptrCast(output.?), out_w, out_h, out_stride, scale_x, scale_y, 0.0, 0.0, glyph);
}

pub fn stbtt_GetCodepointBitmapSubpixel(info: ?*const stbtt_fontinfo, scale_x: f32, scale_y: f32, shift_x: f32, shift_y: f32, codepoint: i32, width: ?*i32, height: ?*i32, xoff: ?*i32, yoff: ?*i32) ?*u8 {
    return stbtt_GetGlyphBitmapSubpixel(info, scale_x, scale_y, shift_x, shift_y, stbtt_FindGlyphIndex(info, codepoint), width, height, xoff, yoff);
}

pub fn stbtt_MakeCodepointBitmapSubpixelPrefilter(info: ?*const stbtt_fontinfo, output: ?*u8, out_w: i32, out_h: i32, out_stride: i32, scale_x: f32, scale_y: f32, shift_x: f32, shift_y: f32, oversample_x: i32, oversample_y: i32, sub_x: ?*f32, sub_y: ?*f32, codepoint: i32) void {
    stbtt_MakeGlyphBitmapSubpixelPrefilter(info, output, out_w, out_h, out_stride, scale_x, scale_y, shift_x, shift_y, oversample_x, oversample_y, sub_x, sub_y, stbtt_FindGlyphIndex(info, codepoint));
}

pub fn stbtt_MakeCodepointBitmapSubpixel(info: ?*const stbtt_fontinfo, output: ?*u8, out_w: i32, out_h: i32, out_stride: i32, scale_x: f32, scale_y: f32, shift_x: f32, shift_y: f32, codepoint: i32) void {
    stbtt_MakeGlyphBitmapSubpixel(info, @ptrCast(output.?), out_w, out_h, out_stride, scale_x, scale_y, shift_x, shift_y, stbtt_FindGlyphIndex(info, codepoint));
}

pub fn stbtt_GetCodepointBitmap(info: ?*const stbtt_fontinfo, scale_x: f32, scale_y: f32, codepoint: i32, width: ?*i32, height: ?*i32, xoff: ?*i32, yoff: ?*i32) ?*u8 {
    return stbtt_GetCodepointBitmapSubpixel(info, scale_x, scale_y, 0.0, 0.0, codepoint, width, height, xoff, yoff);
}

pub fn stbtt_MakeCodepointBitmap(info: ?*const stbtt_fontinfo, output: ?*u8, out_w: i32, out_h: i32, out_stride: i32, scale_x: f32, scale_y: f32, codepoint: i32) void {
    stbtt_MakeCodepointBitmapSubpixel(info, output, out_w, out_h, out_stride, scale_x, scale_y, 0.0, 0.0, codepoint);
}

pub fn stbtt_BakeFontBitmap_internal(data: ?*u8, offset: i32, pixel_height: f32, pixels: [*]u8, pw: i32, ph: i32, first_char: i32, num_chars: i32, chardata: []stbtt_bakedchar) i32 {
    var scale: f32 = 0.0;
    var x: i32 = 0;
    var y: i32 = 0;
    var bottom_y: i32 = 0;
    var i: i32 = 0;
    var f: stbtt_fontinfo = zestDefaultInit(stbtt_fontinfo);
    f.userdata = (null);
    if (!((stbtt_InitFont(&f, (if (data) |_zp_158| @as(?*const @TypeOf(_zp_158.*), _zp_158) else null), offset)) != 0)) {
        return -1;
    }
    (struct {
        fn _zrun(_d_in: anytype, _v: u8, _n: usize) void {
            if (_n == 0) return;
            const _ds = switch (@typeInfo(@TypeOf(_d_in))) {
                .optional => _d_in.?,
                else => _d_in,
            };
            if (comptime @typeInfo(@TypeOf(_ds)) == .pointer and @typeInfo(@TypeOf(_ds)).pointer.size == .one and zestCanMemZero(@typeInfo(@TypeOf(_ds)).pointer.child)) {
                if (_n == @sizeOf(@typeInfo(@TypeOf(_ds)).pointer.child)) {
                    _ds.* = zestZeroValue(@typeInfo(@TypeOf(_ds)).pointer.child);
                    return;
                }
            }
            const _md: []u8 = switch (@typeInfo(@TypeOf(_ds))) {
                .pointer => |_zpi| switch (_zpi.size) {
                    .slice => if (_zpi.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds)[0.._n],
                    .one => if (@typeInfo(_zpi.child) == .array) (if (@typeInfo(_zpi.child).array.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds[0..])[0.._n]) else if (@typeInfo(_zpi.child) != .@"opaque" and _n <= @sizeOf(_zpi.child)) std.mem.asBytes(_ds)[0.._n] else @as([*]u8, @ptrCast(_ds))[0.._n],
                    .many, .c => @as([*]u8, @ptrCast(_ds))[0.._n],
                },
                else => @as([*]u8, @ptrCast(_ds))[0.._n],
            };
            @memset(_md, _v);
        }
    })._zrun(pixels, 0, @as(usize, @bitCast(@as(isize, @intCast(pw * ph)))));
    y = 1;
    x = y;
    bottom_y = 1;
    scale = stbtt_ScaleForPixelHeight(&f, pixel_height);
    {
        i = 0;
        while (i < num_chars) : (i += 1) {
            var advance: i32 = 0;
            var lsb: i32 = 0;
            var x0: i32 = 0;
            var y0: i32 = 0;
            var x1: i32 = 0;
            var y1: i32 = 0;
            var gw: i32 = 0;
            var gh: i32 = 0;
            const g: i32 = stbtt_FindGlyphIndex(&f, first_char + i);
            stbtt_GetGlyphHMetrics(&f, g, &advance, &lsb);
            stbtt_GetGlyphBitmapBox(&f, g, scale, scale, &x0, &y0, &x1, &y1);
            gw = x1 - x0;
            gh = y1 - y0;
            if (x + gw + 1 >= pw) {
                y = bottom_y;
                x = 1;
            }
            if (y + gh + 1 >= ph) {
                return -i;
            }
            stbtt_MakeGlyphBitmap(&f, @ptrCast((blk_159: {
                const _p_159 = (blk_160: {
                    const _p_160 = pixels;
                    const _off_160: isize = @intCast(x);
                    const _mp_160 = switch (@typeInfo(@TypeOf(_p_160))) {
                        .pointer => |_zpi| if (_zpi.size == .slice) _p_160.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_160)) else _p_160,
                        else => _p_160,
                    };
                    break :blk_160 if (_off_160 >= 0) _mp_160 + @as(usize, @intCast(_off_160)) else _mp_160 - @as(usize, @abs(_off_160));
                });
                const _off_159: isize = @intCast(y * pw);
                const _mp_159 = switch (@typeInfo(@TypeOf(_p_159))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_159.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_159)) else _p_159,
                    else => _p_159,
                };
                break :blk_159 if (_off_159 >= 0) _mp_159 + @as(usize, @intCast(_off_159)) else _mp_159 - @as(usize, @abs(_off_159));
            })), gw, gh, pw, scale, scale, g);
            chardata[@as(usize, @intCast(i))].x0 = @as(u16, @bitCast(@as(i16, @truncate(x))));
            chardata[@as(usize, @intCast(i))].y0 = @as(u16, @bitCast(@as(i16, @truncate(y))));
            chardata[@as(usize, @intCast(i))].x1 = @as(u16, @bitCast(@as(i16, @truncate((x + gw)))));
            chardata[@as(usize, @intCast(i))].y1 = @as(u16, @bitCast(@as(i16, @truncate((y + gh)))));
            chardata[@as(usize, @intCast(i))].xadvance = scale * @as(f32, @floatFromInt(advance));
            chardata[@as(usize, @intCast(i))].xoff = @as(f32, @floatFromInt(x0));
            chardata[@as(usize, @intCast(i))].yoff = @as(f32, @floatFromInt(y0));
            x = x + gw + 1;
            if (y + gh + 1 > bottom_y) {
                bottom_y = y + gh + 1;
            }
        }
    }
    return bottom_y;
}

pub fn stbtt_GetBakedQuad(chardata: [*]const stbtt_bakedchar, pw: i32, ph: i32, char_index: i32, xpos: ?*f32, ypos: ?*f32, q: ?*stbtt_aligned_quad, opengl_fillrule: i32) void {
    const d3d_bias: f32 = if ((opengl_fillrule) != 0) @as(f32, 0.0) else @as(f32, -0.5);
    const ipw: f32 = 1.0 / @as(f32, @floatFromInt(pw));
    const iph: f32 = 1.0 / @as(f32, @floatFromInt(ph));
    const b: ?*const stbtt_bakedchar = @ptrCast(@alignCast((blk_161: {
        const _p_161 = chardata;
        const _off_161: isize = @intCast(char_index);
        const _mp_161 = switch (@typeInfo(@TypeOf(_p_161))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_161.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_161)) else _p_161,
            else => _p_161,
        };
        break :blk_161 if (_off_161 >= 0) _mp_161 + @as(usize, @intCast(_off_161)) else _mp_161 - @as(usize, @abs(_off_161));
    })));
    const round_x: i32 = (@as(i32, @intFromFloat(@floor(@as(f64, @floatCast((xpos.?.* + b.?.xoff) + 0.5))))));
    const round_y: i32 = (@as(i32, @intFromFloat(@floor(@as(f64, @floatCast((ypos.?.* + b.?.yoff) + 0.5))))));
    q.?.x0 = @as(f32, @floatFromInt(round_x)) + d3d_bias;
    q.?.y0 = @as(f32, @floatFromInt(round_y)) + d3d_bias;
    q.?.x1 = @as(f32, @floatFromInt(round_x + @as(i32, @intCast(b.?.x1)) - @as(i32, @intCast(b.?.x0)))) + d3d_bias;
    q.?.y1 = @as(f32, @floatFromInt(round_y + @as(i32, @intCast(b.?.y1)) - @as(i32, @intCast(b.?.y0)))) + d3d_bias;
    q.?.s0 = @as(f32, @floatFromInt(@as(i32, @intCast(b.?.x0)))) * ipw;
    q.?.t0 = @as(f32, @floatFromInt(@as(i32, @intCast(b.?.y0)))) * iph;
    q.?.s1 = @as(f32, @floatFromInt(@as(i32, @intCast(b.?.x1)))) * ipw;
    q.?.t1 = @as(f32, @floatFromInt(@as(i32, @intCast(b.?.y1)))) * iph;
    xpos.?.* += b.?.xadvance;
}

pub fn stbrp_pack_rects(con: ?*stbrp_context, rects: [*]stbrp_rect, num_rects: i32) void {
    var i: i32 = 0;
    {
        i = 0;
        while (i < num_rects) : (i += 1) {
            if (con.?.x + rects[@as(usize, @intCast(i))].w > con.?.width) {
                con.?.x = 0;
                con.?.y = con.?.bottom_y;
            }
            if (con.?.y + rects[@as(usize, @intCast(i))].h > con.?.height) {
                break;
            }
            rects[@as(usize, @intCast(i))].x = con.?.x;
            rects[@as(usize, @intCast(i))].y = con.?.y;
            rects[@as(usize, @intCast(i))].was_packed = 1;
            con.?.x += rects[@as(usize, @intCast(i))].w;
            if (con.?.y + rects[@as(usize, @intCast(i))].h > con.?.bottom_y) {
                con.?.bottom_y = con.?.y + rects[@as(usize, @intCast(i))].h;
            }
        }
    }
    while (i < num_rects) : (i += 1) {
        rects[@as(usize, @intCast(i))].was_packed = 0;
    }
}

pub fn stbtt_PackBegin(spc: ?*stbtt_pack_context, pixels: ?[*]u8, pw: i32, ph: i32, stride_in_bytes: i32, padding: i32, alloc_context: ?*anyopaque) i32 {
    const context: ?*stbrp_context = @as(?*stbrp_context, @ptrCast(@alignCast(((blk_162: {
        break :blk_162 malloc(@sizeOf(stbrp_context));
    })))));
    const num_nodes: i32 = pw - padding;
    const nodes: ?*stbrp_node = @as(?*stbrp_node, @ptrCast(@alignCast(((blk_163: {
        break :blk_163 malloc(@sizeOf(stbrp_node) *% @as(usize, @bitCast(@as(isize, @intCast(num_nodes)))));
    })))));
    if (context == null or nodes == null) {
        if (context != null) {
            free(@as(?*anyopaque, @ptrCast(context)));
        }
        if (nodes != null) {
            free(@as(?*anyopaque, @ptrCast(nodes)));
        }
        return 0;
    }
    spc.?.user_allocator_context = alloc_context;
    spc.?.width = pw;
    spc.?.height = ph;
    spc.?.pixels = pixels;
    spc.?.pack_info = @as(?*anyopaque, @ptrCast(context));
    spc.?.nodes = @as(?*anyopaque, @ptrCast(nodes));
    spc.?.padding = padding;
    spc.?.stride_in_bytes = if (stride_in_bytes != 0) stride_in_bytes else pw;
    spc.?.h_oversample = 1;
    spc.?.v_oversample = 1;
    spc.?.skip_missing = 0;
    stbrp_init_target(context, pw - padding, ph - padding, nodes, num_nodes);
    if ((pixels) != null) {
        (struct {
            fn _zrun(_d_in: anytype, _v: u8, _n: usize) void {
                if (_n == 0) return;
                const _ds = switch (@typeInfo(@TypeOf(_d_in))) {
                    .optional => _d_in.?,
                    else => _d_in,
                };
                if (comptime @typeInfo(@TypeOf(_ds)) == .pointer and @typeInfo(@TypeOf(_ds)).pointer.size == .one and zestCanMemZero(@typeInfo(@TypeOf(_ds)).pointer.child)) {
                    if (_n == @sizeOf(@typeInfo(@TypeOf(_ds)).pointer.child)) {
                        _ds.* = zestZeroValue(@typeInfo(@TypeOf(_ds)).pointer.child);
                        return;
                    }
                }
                const _md: []u8 = switch (@typeInfo(@TypeOf(_ds))) {
                    .pointer => |_zpi| switch (_zpi.size) {
                        .slice => if (_zpi.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds)[0.._n],
                        .one => if (@typeInfo(_zpi.child) == .array) (if (@typeInfo(_zpi.child).array.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds[0..])[0.._n]) else if (@typeInfo(_zpi.child) != .@"opaque" and _n <= @sizeOf(_zpi.child)) std.mem.asBytes(_ds)[0.._n] else @as([*]u8, @ptrCast(_ds))[0.._n],
                        .many, .c => @as([*]u8, @ptrCast(_ds))[0.._n],
                    },
                    else => @as([*]u8, @ptrCast(_ds))[0.._n],
                };
                @memset(_md, _v);
            }
        })._zrun(pixels, 0, @as(usize, @bitCast(@as(isize, @intCast(pw * ph)))));
    }
    return 1;
}

pub fn stbtt_PackEnd(spc: ?*stbtt_pack_context) void {
    _ = (spc.?.user_allocator_context);
    free(spc.?.nodes);
    _ = (spc.?.user_allocator_context);
    free(spc.?.pack_info);
}

pub fn stbtt_PackSetOversampling(spc: ?*stbtt_pack_context, h_oversample: u32, v_oversample: u32) void {
    if (h_oversample <= 8) {
        spc.?.h_oversample = h_oversample;
    }
    if (v_oversample <= 8) {
        spc.?.v_oversample = v_oversample;
    }
}

pub fn stbtt_PackSetSkipMissingCodepoints(spc: ?*stbtt_pack_context, skip: i32) void {
    spc.?.skip_missing = skip;
}

pub fn stbtt__h_prefilter(pixels_arg: [*]u8, w: i32, h: i32, stride_in_bytes: i32, kernel_width: u32) void {
    var pixels = pixels_arg;
    var buffer: [8]u8 = @splat(0);
    const safe_w: i32 = @as(i32, @bitCast(@as(u32, @bitCast(w)) -% kernel_width));
    var j: i32 = 0;
    (struct {
        fn _zrun(_d_in: anytype, _v: u8, _n: usize) void {
            if (_n == 0) return;
            const _ds = switch (@typeInfo(@TypeOf(_d_in))) {
                .optional => _d_in.?,
                else => _d_in,
            };
            if (comptime @typeInfo(@TypeOf(_ds)) == .pointer and @typeInfo(@TypeOf(_ds)).pointer.size == .one and zestCanMemZero(@typeInfo(@TypeOf(_ds)).pointer.child)) {
                if (_n == @sizeOf(@typeInfo(@TypeOf(_ds)).pointer.child)) {
                    _ds.* = zestZeroValue(@typeInfo(@TypeOf(_ds)).pointer.child);
                    return;
                }
            }
            const _md: []u8 = switch (@typeInfo(@TypeOf(_ds))) {
                .pointer => |_zpi| switch (_zpi.size) {
                    .slice => if (_zpi.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds)[0.._n],
                    .one => if (@typeInfo(_zpi.child) == .array) (if (@typeInfo(_zpi.child).array.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds[0..])[0.._n]) else if (@typeInfo(_zpi.child) != .@"opaque" and _n <= @sizeOf(_zpi.child)) std.mem.asBytes(_ds)[0.._n] else @as([*]u8, @ptrCast(_ds))[0.._n],
                    .many, .c => @as([*]u8, @ptrCast(_ds))[0.._n],
                },
                else => @as([*]u8, @ptrCast(_ds))[0.._n],
            };
            @memset(_md, _v);
        }
    })._zrun(buffer[0..], 0, 8);
    {
        j = 0;
        while (j < h) : (j += 1) {
            var i: i32 = 0;
            var total: u32 = 0;
            (struct {
                fn _zrun(_d_in: anytype, _v: u8, _n: usize) void {
                    if (_n == 0) return;
                    const _ds = switch (@typeInfo(@TypeOf(_d_in))) {
                        .optional => _d_in.?,
                        else => _d_in,
                    };
                    if (comptime @typeInfo(@TypeOf(_ds)) == .pointer and @typeInfo(@TypeOf(_ds)).pointer.size == .one and zestCanMemZero(@typeInfo(@TypeOf(_ds)).pointer.child)) {
                        if (_n == @sizeOf(@typeInfo(@TypeOf(_ds)).pointer.child)) {
                            _ds.* = zestZeroValue(@typeInfo(@TypeOf(_ds)).pointer.child);
                            return;
                        }
                    }
                    const _md: []u8 = switch (@typeInfo(@TypeOf(_ds))) {
                        .pointer => |_zpi| switch (_zpi.size) {
                            .slice => if (_zpi.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds)[0.._n],
                            .one => if (@typeInfo(_zpi.child) == .array) (if (@typeInfo(_zpi.child).array.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds[0..])[0.._n]) else if (@typeInfo(_zpi.child) != .@"opaque" and _n <= @sizeOf(_zpi.child)) std.mem.asBytes(_ds)[0.._n] else @as([*]u8, @ptrCast(_ds))[0.._n],
                            .many, .c => @as([*]u8, @ptrCast(_ds))[0.._n],
                        },
                        else => @as([*]u8, @ptrCast(_ds))[0.._n],
                    };
                    @memset(_md, _v);
                }
            })._zrun(buffer[0..], 0, @as(usize, @intCast(kernel_width)));
            total = 0;
            // make kernel_width a constant in common cases so compiler can optimize out the divide
            switch (kernel_width) {
                2 => {
                    {
                        i = 0;
                        while (i <= safe_w) : (i += 1) {
                            total +%= @as(u32, @bitCast(@as(i32, @intCast(pixels[@as(usize, @intCast(i))])) - @as(i32, @intCast(buffer[@as(usize, @intCast(i & (8 - 1)))]))));
                            {
                                const _rhs_164: @TypeOf(buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))]) = pixels[@as(usize, @intCast(i))];
                                buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))] = _rhs_164;
                            }
                            pixels[@as(usize, @intCast(i))] = @as(u8, @truncate((total / 2)));
                        }
                    }
                },
                3 => {
                    {
                        i = 0;
                        while (i <= safe_w) : (i += 1) {
                            total +%= @as(u32, @bitCast(@as(i32, @intCast(pixels[@as(usize, @intCast(i))])) - @as(i32, @intCast(buffer[@as(usize, @intCast(i & (8 - 1)))]))));
                            {
                                const _rhs_165: @TypeOf(buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))]) = pixels[@as(usize, @intCast(i))];
                                buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))] = _rhs_165;
                            }
                            pixels[@as(usize, @intCast(i))] = @as(u8, @truncate((total / 3)));
                        }
                    }
                },
                4 => {
                    {
                        i = 0;
                        while (i <= safe_w) : (i += 1) {
                            total +%= @as(u32, @bitCast(@as(i32, @intCast(pixels[@as(usize, @intCast(i))])) - @as(i32, @intCast(buffer[@as(usize, @intCast(i & (8 - 1)))]))));
                            {
                                const _rhs_166: @TypeOf(buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))]) = pixels[@as(usize, @intCast(i))];
                                buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))] = _rhs_166;
                            }
                            pixels[@as(usize, @intCast(i))] = @as(u8, @truncate((total / 4)));
                        }
                    }
                },
                5 => {
                    {
                        i = 0;
                        while (i <= safe_w) : (i += 1) {
                            total +%= @as(u32, @bitCast(@as(i32, @intCast(pixels[@as(usize, @intCast(i))])) - @as(i32, @intCast(buffer[@as(usize, @intCast(i & (8 - 1)))]))));
                            {
                                const _rhs_167: @TypeOf(buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))]) = pixels[@as(usize, @intCast(i))];
                                buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))] = _rhs_167;
                            }
                            pixels[@as(usize, @intCast(i))] = @as(u8, @truncate((total / 5)));
                        }
                    }
                },
                else => {
                    {
                        i = 0;
                        while (i <= safe_w) : (i += 1) {
                            total +%= @as(u32, @bitCast(@as(i32, @intCast(pixels[@as(usize, @intCast(i))])) - @as(i32, @intCast(buffer[@as(usize, @intCast(i & (8 - 1)))]))));
                            {
                                const _rhs_168: @TypeOf(buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))]) = pixels[@as(usize, @intCast(i))];
                                buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))] = _rhs_168;
                            }
                            pixels[@as(usize, @intCast(i))] = @as(u8, @truncate((total / kernel_width)));
                        }
                    }
                },
            }
            while (i < w) : (i += 1) {
                total -%= @as(u32, @intCast(buffer[@as(usize, @intCast(i & (8 - 1)))]));
                pixels[@as(usize, @intCast(i))] = @as(u8, @truncate((total / kernel_width)));
            }
            (blk_169: {
                const _lhs_169 = &(pixels);
                const _off_169: isize = @intCast(stride_in_bytes);
                if (_off_169 >= 0) _lhs_169.* += @as(usize, @intCast(_off_169)) else _lhs_169.* -= @as(usize, @abs(_off_169));
                break :blk_169;
            });
        }
    }
}

pub fn stbtt__v_prefilter(pixels_arg: [*]u8, w: i32, h: i32, stride_in_bytes: i32, kernel_width: u32) void {
    var pixels = pixels_arg;
    var buffer: [8]u8 = @splat(0);
    const safe_h: i32 = @as(i32, @bitCast(@as(u32, @bitCast(h)) -% kernel_width));
    var j: i32 = 0;
    (struct {
        fn _zrun(_d_in: anytype, _v: u8, _n: usize) void {
            if (_n == 0) return;
            const _ds = switch (@typeInfo(@TypeOf(_d_in))) {
                .optional => _d_in.?,
                else => _d_in,
            };
            if (comptime @typeInfo(@TypeOf(_ds)) == .pointer and @typeInfo(@TypeOf(_ds)).pointer.size == .one and zestCanMemZero(@typeInfo(@TypeOf(_ds)).pointer.child)) {
                if (_n == @sizeOf(@typeInfo(@TypeOf(_ds)).pointer.child)) {
                    _ds.* = zestZeroValue(@typeInfo(@TypeOf(_ds)).pointer.child);
                    return;
                }
            }
            const _md: []u8 = switch (@typeInfo(@TypeOf(_ds))) {
                .pointer => |_zpi| switch (_zpi.size) {
                    .slice => if (_zpi.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds)[0.._n],
                    .one => if (@typeInfo(_zpi.child) == .array) (if (@typeInfo(_zpi.child).array.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds[0..])[0.._n]) else if (@typeInfo(_zpi.child) != .@"opaque" and _n <= @sizeOf(_zpi.child)) std.mem.asBytes(_ds)[0.._n] else @as([*]u8, @ptrCast(_ds))[0.._n],
                    .many, .c => @as([*]u8, @ptrCast(_ds))[0.._n],
                },
                else => @as([*]u8, @ptrCast(_ds))[0.._n],
            };
            @memset(_md, _v);
        }
    })._zrun(buffer[0..], 0, 8);
    {
        j = 0;
        while (j < w) : (j += 1) {
            var i: i32 = 0;
            var total: u32 = 0;
            (struct {
                fn _zrun(_d_in: anytype, _v: u8, _n: usize) void {
                    if (_n == 0) return;
                    const _ds = switch (@typeInfo(@TypeOf(_d_in))) {
                        .optional => _d_in.?,
                        else => _d_in,
                    };
                    if (comptime @typeInfo(@TypeOf(_ds)) == .pointer and @typeInfo(@TypeOf(_ds)).pointer.size == .one and zestCanMemZero(@typeInfo(@TypeOf(_ds)).pointer.child)) {
                        if (_n == @sizeOf(@typeInfo(@TypeOf(_ds)).pointer.child)) {
                            _ds.* = zestZeroValue(@typeInfo(@TypeOf(_ds)).pointer.child);
                            return;
                        }
                    }
                    const _md: []u8 = switch (@typeInfo(@TypeOf(_ds))) {
                        .pointer => |_zpi| switch (_zpi.size) {
                            .slice => if (_zpi.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds)[0.._n],
                            .one => if (@typeInfo(_zpi.child) == .array) (if (@typeInfo(_zpi.child).array.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds[0..])[0.._n]) else if (@typeInfo(_zpi.child) != .@"opaque" and _n <= @sizeOf(_zpi.child)) std.mem.asBytes(_ds)[0.._n] else @as([*]u8, @ptrCast(_ds))[0.._n],
                            .many, .c => @as([*]u8, @ptrCast(_ds))[0.._n],
                        },
                        else => @as([*]u8, @ptrCast(_ds))[0.._n],
                    };
                    @memset(_md, _v);
                }
            })._zrun(buffer[0..], 0, @as(usize, @intCast(kernel_width)));
            total = 0;
            // make kernel_width a constant in common cases so compiler can optimize out the divide
            switch (kernel_width) {
                2 => {
                    {
                        i = 0;
                        while (i <= safe_h) : (i += 1) {
                            total +%= @as(u32, @bitCast(@as(i32, @intCast(pixels[@as(usize, @intCast(i * stride_in_bytes))])) - @as(i32, @intCast(buffer[@as(usize, @intCast(i & (8 - 1)))]))));
                            {
                                const _rhs_170: @TypeOf(buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))]) = pixels[@as(usize, @intCast(i * stride_in_bytes))];
                                buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))] = _rhs_170;
                            }
                            pixels[@as(usize, @intCast(i * stride_in_bytes))] = @as(u8, @truncate((total / 2)));
                        }
                    }
                },
                3 => {
                    {
                        i = 0;
                        while (i <= safe_h) : (i += 1) {
                            total +%= @as(u32, @bitCast(@as(i32, @intCast(pixels[@as(usize, @intCast(i * stride_in_bytes))])) - @as(i32, @intCast(buffer[@as(usize, @intCast(i & (8 - 1)))]))));
                            {
                                const _rhs_171: @TypeOf(buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))]) = pixels[@as(usize, @intCast(i * stride_in_bytes))];
                                buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))] = _rhs_171;
                            }
                            pixels[@as(usize, @intCast(i * stride_in_bytes))] = @as(u8, @truncate((total / 3)));
                        }
                    }
                },
                4 => {
                    {
                        i = 0;
                        while (i <= safe_h) : (i += 1) {
                            total +%= @as(u32, @bitCast(@as(i32, @intCast(pixels[@as(usize, @intCast(i * stride_in_bytes))])) - @as(i32, @intCast(buffer[@as(usize, @intCast(i & (8 - 1)))]))));
                            {
                                const _rhs_172: @TypeOf(buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))]) = pixels[@as(usize, @intCast(i * stride_in_bytes))];
                                buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))] = _rhs_172;
                            }
                            pixels[@as(usize, @intCast(i * stride_in_bytes))] = @as(u8, @truncate((total / 4)));
                        }
                    }
                },
                5 => {
                    {
                        i = 0;
                        while (i <= safe_h) : (i += 1) {
                            total +%= @as(u32, @bitCast(@as(i32, @intCast(pixels[@as(usize, @intCast(i * stride_in_bytes))])) - @as(i32, @intCast(buffer[@as(usize, @intCast(i & (8 - 1)))]))));
                            {
                                const _rhs_173: @TypeOf(buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))]) = pixels[@as(usize, @intCast(i * stride_in_bytes))];
                                buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))] = _rhs_173;
                            }
                            pixels[@as(usize, @intCast(i * stride_in_bytes))] = @as(u8, @truncate((total / 5)));
                        }
                    }
                },
                else => {
                    {
                        i = 0;
                        while (i <= safe_h) : (i += 1) {
                            total +%= @as(u32, @bitCast(@as(i32, @intCast(pixels[@as(usize, @intCast(i * stride_in_bytes))])) - @as(i32, @intCast(buffer[@as(usize, @intCast(i & (8 - 1)))]))));
                            {
                                const _rhs_174: @TypeOf(buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))]) = pixels[@as(usize, @intCast(i * stride_in_bytes))];
                                buffer[@as(usize, @intCast((@as(u32, @bitCast(i)) +% kernel_width) & @as(u32, @bitCast(@as(i32, (8 - 1))))))] = _rhs_174;
                            }
                            pixels[@as(usize, @intCast(i * stride_in_bytes))] = @as(u8, @truncate((total / kernel_width)));
                        }
                    }
                },
            }
            while (i < h) : (i += 1) {
                total -%= @as(u32, @intCast(buffer[@as(usize, @intCast(i & (8 - 1)))]));
                pixels[@as(usize, @intCast(i * stride_in_bytes))] = @as(u8, @truncate((total / kernel_width)));
            }
            pixels += 1;
        }
    }
}

// rects array must be big enough to accommodate all characters in the given ranges
pub fn stbtt_PackFontRangesGatherRects(spc: ?*stbtt_pack_context, info: ?*const stbtt_fontinfo, ranges: [*]stbtt_pack_range, num_ranges: i32, rects: [*]stbrp_rect) i32 {
    var i: i32 = 0;
    var j: i32 = 0;
    var k: i32 = 0;
    var missing_glyph_added: i32 = 0;
    k = 0;
    {
        i = 0;
        while (i < num_ranges) : (i += 1) {
            const fh: f32 = ranges[@as(usize, @intCast(i))].font_size;
            const scale: f32 = if (fh > 0.0) stbtt_ScaleForPixelHeight(info, fh) else stbtt_ScaleForMappingEmToPixels(info, -fh);
            ranges[@as(usize, @intCast(i))].h_oversample = @as(u8, @truncate(spc.?.h_oversample));
            ranges[@as(usize, @intCast(i))].v_oversample = @as(u8, @truncate(spc.?.v_oversample));
            {
                j = 0;
                while (j < ranges[@as(usize, @intCast(i))].num_chars) : (j += 1) {
                    var x0: i32 = 0;
                    var y0: i32 = 0;
                    var x1: i32 = 0;
                    var y1: i32 = 0;
                    const codepoint: i32 = if (ranges[@as(usize, @intCast(i))].array_of_unicode_codepoints == null) ranges[@as(usize, @intCast(i))].first_unicode_codepoint_in_range + j else ranges[@as(usize, @intCast(i))].array_of_unicode_codepoints.?[@as(usize, @intCast(j))];
                    const glyph: i32 = stbtt_FindGlyphIndex(info, codepoint);
                    if (glyph == 0 and ((spc.?.skip_missing) != 0 or (missing_glyph_added) != 0)) {
                        rects[@as(usize, @intCast(k))].h = 0;
                        rects[@as(usize, @intCast(k))].w = rects[@as(usize, @intCast(k))].h;
                    } else {
                        stbtt_GetGlyphBitmapBoxSubpixel(info, glyph, scale * @as(f32, @floatFromInt(spc.?.h_oversample)), scale * @as(f32, @floatFromInt(spc.?.v_oversample)), 0.0, 0.0, &x0, &y0, &x1, &y1);
                        rects[@as(usize, @intCast(k))].w = @as(i32, @bitCast((@as(u32, @bitCast(x1 - x0 + spc.?.padding)) +% spc.?.h_oversample -% 1)));
                        rects[@as(usize, @intCast(k))].h = @as(i32, @bitCast((@as(u32, @bitCast(y1 - y0 + spc.?.padding)) +% spc.?.v_oversample -% 1)));
                        if (glyph == 0) {
                            missing_glyph_added = 1;
                        }
                    }
                    k += 1;
                }
            }
        }
    }
    return k;
}

pub fn stbtt_MakeGlyphBitmapSubpixelPrefilter(info: ?*const stbtt_fontinfo, output: ?*u8, out_w: i32, out_h: i32, out_stride: i32, scale_x: f32, scale_y: f32, shift_x: f32, shift_y: f32, prefilter_x: i32, prefilter_y: i32, sub_x: ?*f32, sub_y: ?*f32, glyph: i32) void {
    stbtt_MakeGlyphBitmapSubpixel(info, @ptrCast(output.?), out_w - (prefilter_x - 1), out_h - (prefilter_y - 1), out_stride, scale_x, scale_y, shift_x, shift_y, glyph);
    if (prefilter_x > 1) {
        stbtt__h_prefilter(@ptrCast(output.?), out_w, out_h, out_stride, @as(u32, @bitCast(prefilter_x)));
    }
    if (prefilter_y > 1) {
        stbtt__v_prefilter(@ptrCast(output.?), out_w, out_h, out_stride, @as(u32, @bitCast(prefilter_y)));
    }
    sub_x.?.* = stbtt__oversample_shift(prefilter_x);
    sub_y.?.* = stbtt__oversample_shift(prefilter_y);
}

// rects array must be big enough to accommodate all characters in the given ranges
pub fn stbtt_PackFontRangesRenderIntoRects(spc: ?*stbtt_pack_context, info: ?*const stbtt_fontinfo, ranges: [*]stbtt_pack_range, num_ranges: i32, rects: [*]stbrp_rect) i32 {
    var i: i32 = 0;
    var j: i32 = 0;
    var k: i32 = 0;
    var missing_range: i32 = -1;
    var missing_glyph: i32 = -1;
    var return_value: i32 = 1;
    // save current values
    const old_h_over: i32 = @as(i32, @bitCast(spc.?.h_oversample));
    const old_v_over: i32 = @as(i32, @bitCast(spc.?.v_oversample));
    k = 0;
    {
        i = 0;
        while (i < num_ranges) : (i += 1) {
            const fh: f32 = ranges[@as(usize, @intCast(i))].font_size;
            const scale: f32 = if (fh > 0.0) stbtt_ScaleForPixelHeight(info, fh) else stbtt_ScaleForMappingEmToPixels(info, -fh);
            var recip_h: f32 = 0.0;
            var recip_v: f32 = 0.0;
            var sub_x: f32 = 0.0;
            var sub_y: f32 = 0.0;
            spc.?.h_oversample = @as(u32, @intCast(ranges[@as(usize, @intCast(i))].h_oversample));
            spc.?.v_oversample = @as(u32, @intCast(ranges[@as(usize, @intCast(i))].v_oversample));
            recip_h = 1.0 / @as(f32, @floatFromInt(spc.?.h_oversample));
            recip_v = 1.0 / @as(f32, @floatFromInt(spc.?.v_oversample));
            sub_x = stbtt__oversample_shift(@as(i32, @bitCast(spc.?.h_oversample)));
            sub_y = stbtt__oversample_shift(@as(i32, @bitCast(spc.?.v_oversample)));
            {
                j = 0;
                while (j < ranges[@as(usize, @intCast(i))].num_chars) : (j += 1) {
                    const r: ?*stbrp_rect = &rects[@as(usize, @intCast(k))];
                    if ((r.?.was_packed) != 0 and r.?.w != 0 and r.?.h != 0) {
                        const bc: ?*stbtt_packedchar = &ranges[@as(usize, @intCast(i))].chardata_for_range[@as(usize, @intCast(j))];
                        var advance: i32 = 0;
                        var lsb: i32 = 0;
                        var x0: i32 = 0;
                        var y0: i32 = 0;
                        var x1: i32 = 0;
                        var y1: i32 = 0;
                        const codepoint: i32 = if (ranges[@as(usize, @intCast(i))].array_of_unicode_codepoints == null) ranges[@as(usize, @intCast(i))].first_unicode_codepoint_in_range + j else ranges[@as(usize, @intCast(i))].array_of_unicode_codepoints.?[@as(usize, @intCast(j))];
                        const glyph: i32 = stbtt_FindGlyphIndex(info, codepoint);
                        const pad: stbrp_coord = spc.?.padding;
                        // pad on left and top
                        r.?.x += pad;
                        r.?.y += pad;
                        r.?.w -= pad;
                        r.?.h -= pad;
                        stbtt_GetGlyphHMetrics(info, glyph, &advance, &lsb);
                        stbtt_GetGlyphBitmapBox(info, glyph, scale * @as(f32, @floatFromInt(spc.?.h_oversample)), scale * @as(f32, @floatFromInt(spc.?.v_oversample)), &x0, &y0, &x1, &y1);
                        stbtt_MakeGlyphBitmapSubpixel(info, @ptrCast((blk_175: {
                            const _p_175 = (blk_176: {
                                const _p_176 = (spc.?.pixels).?;
                                const _off_176: isize = @intCast(r.?.x);
                                const _mp_176 = switch (@typeInfo(@TypeOf(_p_176))) {
                                    .pointer => |_zpi| if (_zpi.size == .slice) _p_176.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_176)) else _p_176,
                                    else => _p_176,
                                };
                                break :blk_176 if (_off_176 >= 0) _mp_176 + @as(usize, @intCast(_off_176)) else _mp_176 - @as(usize, @abs(_off_176));
                            });
                            const _off_175: isize = @intCast(r.?.y * spc.?.stride_in_bytes);
                            const _mp_175 = switch (@typeInfo(@TypeOf(_p_175))) {
                                .pointer => |_zpi| if (_zpi.size == .slice) _p_175.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_175)) else _p_175,
                                else => _p_175,
                            };
                            break :blk_175 if (_off_175 >= 0) _mp_175 + @as(usize, @intCast(_off_175)) else _mp_175 - @as(usize, @abs(_off_175));
                        })), @as(i32, @bitCast(@as(u32, @bitCast(r.?.w)) -% spc.?.h_oversample +% 1)), @as(i32, @bitCast(@as(u32, @bitCast(r.?.h)) -% spc.?.v_oversample +% 1)), spc.?.stride_in_bytes, scale * @as(f32, @floatFromInt(spc.?.h_oversample)), scale * @as(f32, @floatFromInt(spc.?.v_oversample)), 0.0, 0.0, glyph);
                        if (spc.?.h_oversample > 1) {
                            stbtt__h_prefilter(@ptrCast((blk_177: {
                                const _p_177 = (blk_178: {
                                    const _p_178 = (spc.?.pixels).?;
                                    const _off_178: isize = @intCast(r.?.x);
                                    const _mp_178 = switch (@typeInfo(@TypeOf(_p_178))) {
                                        .pointer => |_zpi| if (_zpi.size == .slice) _p_178.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_178)) else _p_178,
                                        else => _p_178,
                                    };
                                    break :blk_178 if (_off_178 >= 0) _mp_178 + @as(usize, @intCast(_off_178)) else _mp_178 - @as(usize, @abs(_off_178));
                                });
                                const _off_177: isize = @intCast(r.?.y * spc.?.stride_in_bytes);
                                const _mp_177 = switch (@typeInfo(@TypeOf(_p_177))) {
                                    .pointer => |_zpi| if (_zpi.size == .slice) _p_177.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_177)) else _p_177,
                                    else => _p_177,
                                };
                                break :blk_177 if (_off_177 >= 0) _mp_177 + @as(usize, @intCast(_off_177)) else _mp_177 - @as(usize, @abs(_off_177));
                            })), r.?.w, r.?.h, spc.?.stride_in_bytes, spc.?.h_oversample);
                        }
                        if (spc.?.v_oversample > 1) {
                            stbtt__v_prefilter(@ptrCast((blk_179: {
                                const _p_179 = (blk_180: {
                                    const _p_180 = (spc.?.pixels).?;
                                    const _off_180: isize = @intCast(r.?.x);
                                    const _mp_180 = switch (@typeInfo(@TypeOf(_p_180))) {
                                        .pointer => |_zpi| if (_zpi.size == .slice) _p_180.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_180)) else _p_180,
                                        else => _p_180,
                                    };
                                    break :blk_180 if (_off_180 >= 0) _mp_180 + @as(usize, @intCast(_off_180)) else _mp_180 - @as(usize, @abs(_off_180));
                                });
                                const _off_179: isize = @intCast(r.?.y * spc.?.stride_in_bytes);
                                const _mp_179 = switch (@typeInfo(@TypeOf(_p_179))) {
                                    .pointer => |_zpi| if (_zpi.size == .slice) _p_179.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_179)) else _p_179,
                                    else => _p_179,
                                };
                                break :blk_179 if (_off_179 >= 0) _mp_179 + @as(usize, @intCast(_off_179)) else _mp_179 - @as(usize, @abs(_off_179));
                            })), r.?.w, r.?.h, spc.?.stride_in_bytes, spc.?.v_oversample);
                        }
                        bc.?.x0 = @as(u16, @bitCast(@as(i16, @truncate(r.?.x))));
                        bc.?.y0 = @as(u16, @bitCast(@as(i16, @truncate(r.?.y))));
                        bc.?.x1 = @as(u16, @bitCast(@as(i16, @truncate((r.?.x + r.?.w)))));
                        bc.?.y1 = @as(u16, @bitCast(@as(i16, @truncate((r.?.y + r.?.h)))));
                        bc.?.xadvance = scale * @as(f32, @floatFromInt(advance));
                        bc.?.xoff = @as(f32, @floatFromInt(x0)) * recip_h + sub_x;
                        bc.?.yoff = @as(f32, @floatFromInt(y0)) * recip_v + sub_y;
                        bc.?.xoff2 = @as(f32, @floatFromInt((x0 + r.?.w))) * recip_h + sub_x;
                        bc.?.yoff2 = @as(f32, @floatFromInt((y0 + r.?.h))) * recip_v + sub_y;
                        if (glyph == 0) {
                            missing_range = i;
                            missing_glyph = j;
                        }
                    } else if ((spc.?.skip_missing) != 0) {
                        return_value = 0;
                    } else if ((r.?.was_packed) != 0 and r.?.w == 0 and r.?.h == 0 and missing_glyph >= 0) {
                        {
                            const _rhs_181: @TypeOf(ranges[@as(usize, @intCast(i))].chardata_for_range[@as(usize, @intCast(j))]) = ranges[@as(usize, @intCast(missing_range))].chardata_for_range[@as(usize, @intCast(missing_glyph))];
                            ranges[@as(usize, @intCast(i))].chardata_for_range[@as(usize, @intCast(j))] = _rhs_181;
                        }
                    } else {
                        return_value = 0;
                    }
                    k += 1;
                }
            }
        }
    }
    // restore original values
    spc.?.h_oversample = @as(u32, @bitCast(old_h_over));
    spc.?.v_oversample = @as(u32, @bitCast(old_v_over));
    return return_value;
}

pub fn stbtt_PackFontRangesPackRects(spc: ?*stbtt_pack_context, rects: ?*stbrp_rect, num_rects: i32) void {
    stbrp_pack_rects(@as(?*stbrp_context, @ptrCast(@alignCast(spc.?.pack_info))), @ptrCast(rects.?), num_rects);
}

pub fn stbtt_PackFontRanges(spc: ?*stbtt_pack_context, fontdata: ?*const u8, font_index: i32, ranges: [*]stbtt_pack_range, num_ranges: i32) i32 {
    var info: stbtt_fontinfo = zestDefaultInit(stbtt_fontinfo);
    var i: i32 = 0;
    var j: i32 = 0;
    var n: i32 = 0;
    var return_value: i32 = 0;
    // stbrp_context *context = (stbrp_context *) spc->pack_info;
    var rects: ?*stbrp_rect = null;
    // flag all characters as NOT packed
    {
        i = 0;
        while (i < num_ranges) : (i += 1) {
            {
                j = 0;
                while (j < ranges[@as(usize, @intCast(i))].num_chars) : (j += 1) {
                    ranges[@as(usize, @intCast(i))].chardata_for_range[@as(usize, @intCast(j))].y1 = 0;
                    ranges[@as(usize, @intCast(i))].chardata_for_range[@as(usize, @intCast(j))].x1 = ranges[@as(usize, @intCast(i))].chardata_for_range[@as(usize, @intCast(j))].y1;
                    ranges[@as(usize, @intCast(i))].chardata_for_range[@as(usize, @intCast(j))].y0 = ranges[@as(usize, @intCast(i))].chardata_for_range[@as(usize, @intCast(j))].x1;
                    ranges[@as(usize, @intCast(i))].chardata_for_range[@as(usize, @intCast(j))].x0 = ranges[@as(usize, @intCast(i))].chardata_for_range[@as(usize, @intCast(j))].y0;
                }
            }
        }
    }
    n = 0;
    {
        i = 0;
        while (i < num_ranges) : (i += 1) {
            n += ranges[@as(usize, @intCast(i))].num_chars;
        }
    }
    rects = @as(?*stbrp_rect, @ptrCast(@alignCast(((blk_182: {
        _ = (spc.?.user_allocator_context);
        break :blk_182 malloc(@sizeOf(stbrp_rect) *% @as(usize, @bitCast(@as(isize, @intCast(n)))));
    })))));
    if (rects == null) {
        return 0;
    }
    info.userdata = spc.?.user_allocator_context;
    _ = stbtt_InitFont(&info, fontdata, stbtt_GetFontOffsetForIndex(fontdata, font_index));
    n = stbtt_PackFontRangesGatherRects(spc, &info, ranges, num_ranges, @ptrCast(rects.?));
    stbtt_PackFontRangesPackRects(spc, rects, n);
    return_value = stbtt_PackFontRangesRenderIntoRects(spc, &info, ranges, num_ranges, @ptrCast(rects.?));
    _ = (spc.?.user_allocator_context);
    free(@as(?*anyopaque, @ptrCast(rects)));
    return return_value;
}

pub fn stbtt_PackFontRange(spc: ?*stbtt_pack_context, fontdata: ?*const u8, font_index: i32, font_size: f32, first_unicode_codepoint_in_range: i32, num_chars_in_range: i32, chardata_for_range: [*]stbtt_packedchar) i32 {
    var range: stbtt_pack_range = zestDefaultInit(stbtt_pack_range);
    range.first_unicode_codepoint_in_range = first_unicode_codepoint_in_range;
    range.array_of_unicode_codepoints = null;
    range.num_chars = num_chars_in_range;
    range.chardata_for_range = chardata_for_range;
    range.font_size = font_size;
    return stbtt_PackFontRanges(spc, fontdata, font_index, @ptrCast(&range), 1);
}

pub fn stbtt_GetScaledFontVMetrics(fontdata: ?*const u8, index: i32, size: f32, ascent: ?*f32, descent: ?*f32, lineGap: ?*f32) void {
    var i_ascent: i32 = 0;
    var i_descent: i32 = 0;
    var i_lineGap: i32 = 0;
    var scale: f32 = 0.0;
    var info: stbtt_fontinfo = zestDefaultInit(stbtt_fontinfo);
    _ = stbtt_InitFont(&info, fontdata, stbtt_GetFontOffsetForIndex(fontdata, index));
    scale = if (size > 0.0) stbtt_ScaleForPixelHeight(&info, size) else stbtt_ScaleForMappingEmToPixels(&info, -size);
    stbtt_GetFontVMetrics(&info, &i_ascent, &i_descent, &i_lineGap);
    ascent.?.* = @as(f32, @floatFromInt(i_ascent)) * scale;
    descent.?.* = @as(f32, @floatFromInt(i_descent)) * scale;
    lineGap.?.* = @as(f32, @floatFromInt(i_lineGap)) * scale;
}

pub fn stbtt_GetPackedQuad(chardata: [*]const stbtt_packedchar, pw: i32, ph: i32, char_index: i32, xpos: ?*f32, ypos: ?*f32, q: ?*stbtt_aligned_quad, align_to_integer: i32) void {
    const ipw: f32 = 1.0 / @as(f32, @floatFromInt(pw));
    const iph: f32 = 1.0 / @as(f32, @floatFromInt(ph));
    const b: ?*const stbtt_packedchar = @ptrCast(@alignCast((blk_183: {
        const _p_183 = chardata;
        const _off_183: isize = @intCast(char_index);
        const _mp_183 = switch (@typeInfo(@TypeOf(_p_183))) {
            .pointer => |_zpi| if (_zpi.size == .slice) _p_183.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_183)) else _p_183,
            else => _p_183,
        };
        break :blk_183 if (_off_183 >= 0) _mp_183 + @as(usize, @intCast(_off_183)) else _mp_183 - @as(usize, @abs(_off_183));
    })));
    if ((align_to_integer) != 0) {
        const x: f32 = @as(f32, @floatFromInt((@as(i32, @intFromFloat(@floor(@as(f64, @floatCast((xpos.?.* + b.?.xoff) + 0.5))))))));
        const y: f32 = @as(f32, @floatFromInt((@as(i32, @intFromFloat(@floor(@as(f64, @floatCast((ypos.?.* + b.?.yoff) + 0.5))))))));
        q.?.x0 = x;
        q.?.y0 = y;
        q.?.x1 = x + b.?.xoff2 - b.?.xoff;
        q.?.y1 = y + b.?.yoff2 - b.?.yoff;
    } else {
        q.?.x0 = xpos.?.* + b.?.xoff;
        q.?.y0 = ypos.?.* + b.?.yoff;
        q.?.x1 = xpos.?.* + b.?.xoff2;
        q.?.y1 = ypos.?.* + b.?.yoff2;
    }
    q.?.s0 = @as(f32, @floatFromInt(@as(i32, @intCast(b.?.x0)))) * ipw;
    q.?.t0 = @as(f32, @floatFromInt(@as(i32, @intCast(b.?.y0)))) * iph;
    q.?.s1 = @as(f32, @floatFromInt(@as(i32, @intCast(b.?.x1)))) * ipw;
    q.?.t1 = @as(f32, @floatFromInt(@as(i32, @intCast(b.?.y1)))) * iph;
    xpos.?.* += b.?.xadvance;
}

pub fn stbtt__ray_intersect_bezier(orig: []f32, ray: []f32, q0: []f32, q1: []f32, q2: []f32, hits: [*][2]f32) i32 {
    const q0perp: f32 = q0[1] * ray[0] - q0[0] * ray[1];
    const q1perp: f32 = q1[1] * ray[0] - q1[0] * ray[1];
    const q2perp: f32 = q2[1] * ray[0] - q2[0] * ray[1];
    const roperp: f32 = orig[1] * ray[0] - orig[0] * ray[1];
    const a: f32 = q0perp - 2.0 * q1perp + q2perp;
    const b: f32 = q1perp - q0perp;
    const c: f32 = q0perp - roperp;
    var s0: f32 = 0.0;
    var s1: f32 = 0.0;
    var num_s: i32 = 0;
    if (@as(f64, @floatCast(a)) != 0.0) {
        const discr: f32 = b * b - a * c;
        if (@as(f64, @floatCast(discr)) > 0.0) {
            const rcpna: f32 = @as(f32, @floatFromInt(-1)) / a;
            const d: f32 = @as(f32, @floatCast(@sqrt(@as(f64, @floatCast(discr)))));
            s0 = (b + d) * rcpna;
            s1 = (b - d) * rcpna;
            if (@as(f64, @floatCast(s0)) >= 0.0 and @as(f64, @floatCast(s0)) <= 1.0) {
                num_s = 1;
            }
            if (@as(f64, @floatCast(d)) > 0.0 and @as(f64, @floatCast(s1)) >= 0.0 and @as(f64, @floatCast(s1)) <= 1.0) {
                if (num_s == 0) {
                    s0 = s1;
                }
                num_s += 1;
            }
        }
    } else {
        // 2*b*s + c = 0
        // s = -c / (2*b)
        s0 = c / (@as(f32, @floatFromInt(-2)) * b);
        if (@as(f64, @floatCast(s0)) >= 0.0 and @as(f64, @floatCast(s0)) <= 1.0) {
            num_s = 1;
        }
    }
    if (num_s == 0) {
        return 0;
    } else {
        const rcp_len2: f32 = 1.0 / (ray[0] * ray[0] + ray[1] * ray[1]);
        const rayn_x: f32 = ray[0] * rcp_len2;
        const rayn_y: f32 = ray[1] * rcp_len2;
        const q0d: f32 = q0[0] * rayn_x + q0[1] * rayn_y;
        const q1d: f32 = q1[0] * rayn_x + q1[1] * rayn_y;
        const q2d: f32 = q2[0] * rayn_x + q2[1] * rayn_y;
        const rod: f32 = orig[0] * rayn_x + orig[1] * rayn_y;
        const q10d: f32 = q1d - q0d;
        const q20d: f32 = q2d - q0d;
        const q0rd: f32 = q0d - rod;
        hits[0][0] = q0rd + s0 * (2.0 - 2.0 * s0) * q10d + s0 * s0 * q20d;
        hits[0][1] = a * s0 + b;
        if (num_s > 1) {
            hits[1][0] = q0rd + s1 * (2.0 - 2.0 * s1) * q10d + s1 * s1 * q20d;
            hits[1][1] = a * s1 + b;
            return 2;
        } else {
            return 1;
        }
    }
}

pub fn stbtt__compute_crossings_x(x: f32, y_arg: f32, nverts: i32, verts: [*]stbtt_vertex) i32 {
    var y = y_arg;
    var i: i32 = 0;
    var orig: [2]f32 = @splat(0.0);
    var ray: [2]f32 = .{ 1.0, 0.0 };
    var y_frac: f32 = 0.0;
    var winding: i32 = 0;
    // make sure y never passes through a vertex of the shape
    y_frac = @as(f32, @floatCast(@rem(@as(f64, @floatCast(y)), 1.0)));
    if (y_frac < 0.00999999977) {
        y += 0.00999999977;
    } else if (y_frac > 0.990000009) {
        y -= 0.00999999977;
    }
    orig[0] = x;
    orig[1] = y;
    // test a ray from (-infinity,y) to (x,y)
    {
        i = 0;
        while (i < nverts) : (i += 1) {
            if (@as(i32, @intCast(verts[@as(usize, @intCast(i))].type)) == STBTT_vline) {
                const x0: i32 = @as(i32, @intCast(verts[@as(usize, @intCast(i - 1))].x));
                const y0: i32 = @as(i32, @intCast(verts[@as(usize, @intCast(i - 1))].y));
                const x1: i32 = @as(i32, @intCast(verts[@as(usize, @intCast(i))].x));
                const y1: i32 = @as(i32, @intCast(verts[@as(usize, @intCast(i))].y));
                if (y > @as(f32, @floatFromInt((if ((y0) < (y1)) (y0) else (y1)))) and y < @as(f32, @floatFromInt((if ((y0) < (y1)) (y1) else (y0)))) and x > @as(f32, @floatFromInt((if ((x0) < (x1)) (x0) else (x1))))) {
                    const x_inter: f32 = (y - @as(f32, @floatFromInt(y0))) / @as(f32, @floatFromInt((y1 - y0))) * @as(f32, @floatFromInt((x1 - x0))) + @as(f32, @floatFromInt(x0));
                    if (x_inter < x) {
                        winding += if ((y0 < y1)) @as(i32, 1) else @as(i32, -1);
                    }
                }
            }
            if (@as(i32, @intCast(verts[@as(usize, @intCast(i))].type)) == STBTT_vcurve) {
                var x0: i32 = @as(i32, @intCast(verts[@as(usize, @intCast(i - 1))].x));
                var y0: i32 = @as(i32, @intCast(verts[@as(usize, @intCast(i - 1))].y));
                var x1: i32 = @as(i32, @intCast(verts[@as(usize, @intCast(i))].cx));
                var y1: i32 = @as(i32, @intCast(verts[@as(usize, @intCast(i))].cy));
                const x2: i32 = @as(i32, @intCast(verts[@as(usize, @intCast(i))].x));
                const y2: i32 = @as(i32, @intCast(verts[@as(usize, @intCast(i))].y));
                const ax: i32 = (if ((x0) < ((if ((x1) < (x2)) (x1) else (x2)))) (x0) else ((if ((x1) < (x2)) (x1) else (x2))));
                const ay: i32 = (if ((y0) < ((if ((y1) < (y2)) (y1) else (y2)))) (y0) else ((if ((y1) < (y2)) (y1) else (y2))));
                const by: i32 = (if ((y0) < ((if ((y1) < (y2)) (y2) else (y1)))) ((if ((y1) < (y2)) (y2) else (y1))) else (y0));
                if (y > @as(f32, @floatFromInt(ay)) and y < @as(f32, @floatFromInt(by)) and x > @as(f32, @floatFromInt(ax))) {
                    var q0: [2]f32 = @splat(0.0);
                    var q1: [2]f32 = @splat(0.0);
                    var q2: [2]f32 = @splat(0.0);
                    var hits: [2][2]f32 = @splat(@splat(0.0));
                    q0[0] = @as(f32, @floatFromInt(x0));
                    q0[1] = @as(f32, @floatFromInt(y0));
                    q1[0] = @as(f32, @floatFromInt(x1));
                    q1[1] = @as(f32, @floatFromInt(y1));
                    q2[0] = @as(f32, @floatFromInt(x2));
                    q2[1] = @as(f32, @floatFromInt(y2));
                    if ((stbtt__equal(&q0, &q1)) != 0 or (stbtt__equal(&q1, &q2)) != 0) {
                        x0 = @as(i32, @intCast(verts[@as(usize, @intCast(i - 1))].x));
                        y0 = @as(i32, @intCast(verts[@as(usize, @intCast(i - 1))].y));
                        x1 = @as(i32, @intCast(verts[@as(usize, @intCast(i))].x));
                        y1 = @as(i32, @intCast(verts[@as(usize, @intCast(i))].y));
                        if (y > @as(f32, @floatFromInt((if ((y0) < (y1)) (y0) else (y1)))) and y < @as(f32, @floatFromInt((if ((y0) < (y1)) (y1) else (y0)))) and x > @as(f32, @floatFromInt((if ((x0) < (x1)) (x0) else (x1))))) {
                            const x_inter: f32 = (y - @as(f32, @floatFromInt(y0))) / @as(f32, @floatFromInt((y1 - y0))) * @as(f32, @floatFromInt((x1 - x0))) + @as(f32, @floatFromInt(x0));
                            if (x_inter < x) {
                                winding += if ((y0 < y1)) @as(i32, 1) else @as(i32, -1);
                            }
                        }
                    } else {
                        const num_hits: i32 = stbtt__ray_intersect_bezier(&orig, &ray, &q0, &q1, &q2, &hits);
                        if (num_hits >= 1) {
                            if (hits[0][0] < 0.0) {
                                winding += (if (hits[0][1] < 0.0) @as(i32, -1) else @as(i32, 1));
                            }
                        }
                        if (num_hits >= 2) {
                            if (hits[1][0] < 0.0) {
                                winding += (if (hits[1][1] < 0.0) @as(i32, -1) else @as(i32, 1));
                            }
                        }
                    }
                }
            }
        }
    }
    return winding;
}

pub fn stbtt_GetGlyphSDF(info: ?*const stbtt_fontinfo, scale: f32, glyph: i32, padding: i32, onedge_value: u8, pixel_dist_scale: f32, width: ?*i32, height: ?*i32, xoff: ?*i32, yoff: ?*i32) ?*u8 {
    const scale_x: f32 = scale;
    var scale_y: f32 = scale;
    var ix0: i32 = 0;
    var iy0: i32 = 0;
    var ix1: i32 = 0;
    var iy1: i32 = 0;
    var w: i32 = 0;
    var h: i32 = 0;
    var data: [*]u8 = undefined;
    if (scale == 0.0) {
        return null;
    }
    stbtt_GetGlyphBitmapBoxSubpixel(info, glyph, scale, scale, 0.0, 0.0, &ix0, &iy0, &ix1, &iy1);
    // if empty, return NULL
    if (ix0 == ix1 or iy0 == iy1) {
        if ((width) != null) {
            width.?.* = 0;
        }
        if ((height) != null) {
            height.?.* = 0;
        }
        if ((xoff) != null) {
            xoff.?.* = 0;
        }
        if ((yoff) != null) {
            yoff.?.* = 0;
        }
        return null;
    }
    ix0 -= padding;
    iy0 -= padding;
    ix1 += padding;
    iy1 += padding;
    w = (ix1 - ix0);
    h = (iy1 - iy0);
    if ((width) != null) {
        width.?.* = w;
    }
    if ((height) != null) {
        height.?.* = h;
    }
    if ((xoff) != null) {
        xoff.?.* = ix0;
    }
    if ((yoff) != null) {
        yoff.?.* = iy0;
    }
    // invert for y-downwards bitmaps
    scale_y = -scale_y;
    {
        // distance from singular values (in the same units as the pixel grid)
        const eps: f32 = @as(f32, @floatCast(1.0 / 1024.0));
        const eps2: f32 = eps * eps;
        var x: i32 = 0;
        var y: i32 = 0;
        var i: i32 = 0;
        var j: i32 = 0;
        var precompute: [*]f32 = undefined;
        var verts: [*]stbtt_vertex = undefined;
        const num_verts: i32 = stbtt_GetGlyphShape(info, glyph, @ptrCast(&verts));
        data = @as([*]u8, @ptrCast(@alignCast((((blk_184: {
            _ = (info.?.userdata);
            break :blk_184 malloc(@as(usize, @bitCast(@as(isize, @intCast(w * h)))));
        }))).?)));
        precompute = @as([*]f32, @ptrCast(@alignCast((((blk_185: {
            _ = (info.?.userdata);
            break :blk_185 malloc(@as(usize, @bitCast(@as(isize, @intCast(num_verts)))) *% @sizeOf(f32));
        }))).?)));
        {
            i = 0;
            j = num_verts - 1;
            while (i < num_verts) : (j = (blk_186: {
                const _old = i;
                i += 1;
                break :blk_186 _old;
            })) {
                if (@as(i32, @intCast(verts[@as(usize, @intCast(i))].type)) == STBTT_vline) {
                    const x0: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(i))].x)))) * scale_x;
                    const y0: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(i))].y)))) * scale_y;
                    const x1: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(j))].x)))) * scale_x;
                    const y1: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(j))].y)))) * scale_y;
                    const dist: f32 = @as(f32, @floatCast(@sqrt(@as(f64, @floatCast((x1 - x0) * (x1 - x0) + (y1 - y0) * (y1 - y0))))));
                    precompute[@as(usize, @intCast(i))] = if ((dist < eps)) @as(f32, 0.0) else @as(f32, 1.0 / dist);
                } else if (@as(i32, @intCast(verts[@as(usize, @intCast(i))].type)) == STBTT_vcurve) {
                    const x2: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(j))].x)))) * scale_x;
                    const y2: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(j))].y)))) * scale_y;
                    const x1: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(i))].cx)))) * scale_x;
                    const y1: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(i))].cy)))) * scale_y;
                    const x0: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(i))].x)))) * scale_x;
                    const y0: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(i))].y)))) * scale_y;
                    const bx: f32 = x0 - 2.0 * x1 + x2;
                    const by: f32 = y0 - 2.0 * y1 + y2;
                    const len2: f32 = bx * bx + by * by;
                    if (len2 >= eps2) {
                        precompute[@as(usize, @intCast(i))] = 1.0 / len2;
                    } else {
                        precompute[@as(usize, @intCast(i))] = 0.0;
                    }
                } else {
                    precompute[@as(usize, @intCast(i))] = 0.0;
                }
            }
        }
        {
            y = iy0;
            while (y < iy1) : (y += 1) {
                {
                    x = ix0;
                    while (x < ix1) : (x += 1) {
                        var val: f32 = 0.0;
                        var min_dist: f32 = 999999.0;
                        const sx: f32 = @as(f32, @floatFromInt(x)) + 0.5;
                        const sy: f32 = @as(f32, @floatFromInt(y)) + 0.5;
                        const x_gspace: f32 = (sx / scale_x);
                        const y_gspace: f32 = (sy / scale_y);
                        const winding: i32 = stbtt__compute_crossings_x(x_gspace, y_gspace, num_verts, verts);
                        {
                            i = 0;
                            while (i < num_verts) : (i += 1) {
                                const x0: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(i))].x)))) * scale_x;
                                const y0: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(i))].y)))) * scale_y;
                                if (@as(i32, @intCast(verts[@as(usize, @intCast(i))].type)) == STBTT_vline and precompute[@as(usize, @intCast(i))] != 0.0) {
                                    const x1: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(i - 1))].x)))) * scale_x;
                                    const y1: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(i - 1))].y)))) * scale_y;
                                    var dist: f32 = 0.0;
                                    const dist2: f32 = (x0 - sx) * (x0 - sx) + (y0 - sy) * (y0 - sy);
                                    if (dist2 < min_dist * min_dist) {
                                        min_dist = @as(f32, @floatCast(@sqrt(@as(f64, @floatCast(dist2)))));
                                    }
                                    // coarse culling against bbox
                                    // if (sx > STBTT_min(x0,x1)-min_dist && sx < STBTT_max(x0,x1)+min_dist &&
                                    //    sy > STBTT_min(y0,y1)-min_dist && sy < STBTT_max(y0,y1)+min_dist)
                                    dist = @as(f32, @floatCast(@abs(@as(f64, @floatCast((x1 - x0) * (y0 - sy) - (y1 - y0) * (x0 - sx)))))) * precompute[@as(usize, @intCast(i))];
                                    if (dist < min_dist) {
                                        // check position along line
                                        // x' = x0 + t*(x1-x0), y' = y0 + t*(y1-y0)
                                        // minimize (x'-sx)*(x'-sx)+(y'-sy)*(y'-sy)
                                        const dx: f32 = x1 - x0;
                                        const dy: f32 = y1 - y0;
                                        const px: f32 = x0 - sx;
                                        const py: f32 = y0 - sy;
                                        // minimize (px+t*dx)^2 + (py+t*dy)^2 = px*px + 2*px*dx*t + t^2*dx*dx + py*py + 2*py*dy*t + t^2*dy*dy
                                        // derivative: 2*px*dx + 2*py*dy + (2*dx*dx+2*dy*dy)*t, set to 0 and solve
                                        const t: f32 = -(px * dx + py * dy) / (dx * dx + dy * dy);
                                        if (t >= 0.0 and t <= 1.0) {
                                            min_dist = dist;
                                        }
                                    }
                                } else if (@as(i32, @intCast(verts[@as(usize, @intCast(i))].type)) == STBTT_vcurve) {
                                    const x2: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(i - 1))].x)))) * scale_x;
                                    const y2: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(i - 1))].y)))) * scale_y;
                                    const x1: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(i))].cx)))) * scale_x;
                                    const y1: f32 = @as(f32, @floatFromInt(@as(i32, @intCast(verts[@as(usize, @intCast(i))].cy)))) * scale_y;
                                    const box_x0: f32 = (if (((if ((x0) < (x1)) (x0) else (x1))) < (x2)) ((if ((x0) < (x1)) (x0) else (x1))) else (x2));
                                    const box_y0: f32 = (if (((if ((y0) < (y1)) (y0) else (y1))) < (y2)) ((if ((y0) < (y1)) (y0) else (y1))) else (y2));
                                    const box_x1: f32 = (if (((if ((x0) < (x1)) (x1) else (x0))) < (x2)) (x2) else ((if ((x0) < (x1)) (x1) else (x0))));
                                    const box_y1: f32 = (if (((if ((y0) < (y1)) (y1) else (y0))) < (y2)) (y2) else ((if ((y0) < (y1)) (y1) else (y0))));
                                    // coarse culling against bbox to avoid computing cubic unnecessarily
                                    if (sx > box_x0 - min_dist and sx < box_x1 + min_dist and sy > box_y0 - min_dist and sy < box_y1 + min_dist) {
                                        var num: i32 = 0;
                                        const ax: f32 = x1 - x0;
                                        const ay: f32 = y1 - y0;
                                        const bx: f32 = x0 - 2.0 * x1 + x2;
                                        const by: f32 = y0 - 2.0 * y1 + y2;
                                        const mx: f32 = x0 - sx;
                                        const my: f32 = y0 - sy;
                                        var res: [3]f32 = .{ 0.0, 0.0, 0.0 };
                                        var px: f32 = 0.0;
                                        var py: f32 = 0.0;
                                        var t: f32 = 0.0;
                                        var it: f32 = 0.0;
                                        var dist2: f32 = 0.0;
                                        const a_inv: f32 = precompute[@as(usize, @intCast(i))];
                                        if (@as(f64, @floatCast(a_inv)) == 0.0) {
                                            const a: f32 = 3.0 * (ax * bx + ay * by);
                                            const b: f32 = 2.0 * (ax * ax + ay * ay) + (mx * bx + my * by);
                                            const c: f32 = mx * ax + my * ay;
                                            if (@abs(@as(f64, @floatCast(a))) < @as(f64, @floatCast(eps2))) {
                                                if (@abs(@as(f64, @floatCast(b))) >= @as(f64, @floatCast(eps2))) {
                                                    res[
                                                        @as(usize, @intCast((blk_187: {
                                                            const _old = num;
                                                            num += 1;
                                                            break :blk_187 _old;
                                                        })))
                                                    ] = -c / b;
                                                }
                                            } else {
                                                const discriminant: f32 = b * b - 4.0 * a * c;
                                                if (discriminant < 0.0) {
                                                    num = 0;
                                                } else {
                                                    const root: f32 = @as(f32, @floatCast(@sqrt(@as(f64, @floatCast(discriminant)))));
                                                    res[0] = (-b - root) / (2.0 * a);
                                                    res[1] = (-b + root) / (2.0 * a);
                                                    num = 2;
                                                }
                                            }
                                        } else {
                                            const b: f32 = 3.0 * (ax * bx + ay * by) * a_inv;
                                            const c: f32 = (2.0 * (ax * ax + ay * ay) + (mx * bx + my * by)) * a_inv;
                                            const d: f32 = (mx * ax + my * ay) * a_inv;
                                            num = stbtt__solve_cubic(b, c, d, &res);
                                        }
                                        dist2 = (x0 - sx) * (x0 - sx) + (y0 - sy) * (y0 - sy);
                                        if (dist2 < min_dist * min_dist) {
                                            min_dist = @as(f32, @floatCast(@sqrt(@as(f64, @floatCast(dist2)))));
                                        }
                                        if (num >= 1 and res[0] >= 0.0 and res[0] <= 1.0) {
                                            t = res[0];
                                            it = 1.0 - t;
                                            px = it * it * x0 + 2.0 * t * it * x1 + t * t * x2;
                                            py = it * it * y0 + 2.0 * t * it * y1 + t * t * y2;
                                            dist2 = (px - sx) * (px - sx) + (py - sy) * (py - sy);
                                            if (dist2 < min_dist * min_dist) {
                                                min_dist = @as(f32, @floatCast(@sqrt(@as(f64, @floatCast(dist2)))));
                                            }
                                        }
                                        if (num >= 2 and res[1] >= 0.0 and res[1] <= 1.0) {
                                            t = res[1];
                                            it = 1.0 - t;
                                            px = it * it * x0 + 2.0 * t * it * x1 + t * t * x2;
                                            py = it * it * y0 + 2.0 * t * it * y1 + t * t * y2;
                                            dist2 = (px - sx) * (px - sx) + (py - sy) * (py - sy);
                                            if (dist2 < min_dist * min_dist) {
                                                min_dist = @as(f32, @floatCast(@sqrt(@as(f64, @floatCast(dist2)))));
                                            }
                                        }
                                        if (num >= 3 and res[2] >= 0.0 and res[2] <= 1.0) {
                                            t = res[2];
                                            it = 1.0 - t;
                                            px = it * it * x0 + 2.0 * t * it * x1 + t * t * x2;
                                            py = it * it * y0 + 2.0 * t * it * y1 + t * t * y2;
                                            dist2 = (px - sx) * (px - sx) + (py - sy) * (py - sy);
                                            if (dist2 < min_dist * min_dist) {
                                                min_dist = @as(f32, @floatCast(@sqrt(@as(f64, @floatCast(dist2)))));
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        if (winding == 0) {
                            min_dist = -min_dist;
                        }
                        val = @as(f32, @floatFromInt(@as(i32, @intCast(onedge_value)))) + pixel_dist_scale * min_dist;
                        if (val < 0.0) {
                            val = 0.0;
                        } else if (val > 255.0) {
                            val = 255.0;
                        }
                        data[@as(usize, @intCast((y - iy0) * w + (x - ix0)))] = @as(u8, @intFromFloat(val));
                    }
                }
            }
        }
        _ = (info.?.userdata);
        free(@ptrCast(@as(?*anyopaque, @ptrCast(precompute))));
        _ = (info.?.userdata);
        free(@ptrCast(@as(?*anyopaque, @ptrCast(verts))));
    }
    return @ptrCast(data);
}

pub fn stbtt_GetCodepointSDF(info: ?*const stbtt_fontinfo, scale: f32, codepoint: i32, padding: i32, onedge_value: u8, pixel_dist_scale: f32, width: ?*i32, height: ?*i32, xoff: ?*i32, yoff: ?*i32) ?*u8 {
    return stbtt_GetGlyphSDF(info, scale, stbtt_FindGlyphIndex(info, codepoint), padding, onedge_value, pixel_dist_scale, width, height, xoff, yoff);
}

pub fn stbtt_FreeSDF(bitmap: ?*u8, userdata: ?*anyopaque) void {
    _ = userdata;
    free(@as(?*anyopaque, @ptrCast(bitmap)));
}

// check if a utf8 string contains a prefix which is the utf16 string; if so return length of matching utf8 string
pub fn stbtt__CompareUTF8toUTF16_bigendian_prefix(s1: [*]stbtt_uint8, len1: stbtt_int32, s2_arg: [*]stbtt_uint8, len2_arg: stbtt_int32) stbtt_int32 {
    var s2 = s2_arg;
    var len2 = len2_arg;
    var i: stbtt_int32 = 0;
    // convert utf16 to utf8 and compare the results while converting
    while ((len2) != 0) {
        const ch: stbtt_uint16 = @as(u16, @truncate(@as(u32, @bitCast(@as(i32, @intCast(s2[0])) * 256 + @as(i32, @intCast(s2[1]))))));
        if (@as(i32, @intCast(ch)) < 128) {
            if (i >= len1) {
                return -1;
            }
            if (@as(i32, @intCast(s1[
                @as(usize, @intCast((blk_188: {
                    const _old = i;
                    i += 1;
                    break :blk_188 _old;
                })))
            ])) != @as(i32, @intCast(ch))) {
                return -1;
            }
        } else if (@as(i32, @intCast(ch)) < 2048) {
            if (i + 1 >= len1) {
                return -1;
            }
            if (@as(i32, @intCast(s1[
                @as(usize, @intCast((blk_189: {
                    const _old = i;
                    i += 1;
                    break :blk_189 _old;
                })))
            ])) != 192 + (@as(i32, @intCast(ch)) >> 6)) {
                return -1;
            }
            if (@as(i32, @intCast(s1[
                @as(usize, @intCast((blk_190: {
                    const _old = i;
                    i += 1;
                    break :blk_190 _old;
                })))
            ])) != 128 + (@as(i32, @intCast(ch)) & 63)) {
                return -1;
            }
        } else if (@as(i32, @intCast(ch)) >= 55296 and @as(i32, @intCast(ch)) < 56320) {
            var c: stbtt_uint32 = zestDefaultInit(stbtt_uint32);
            const ch2: stbtt_uint16 = @as(u16, @truncate(@as(u32, @bitCast(@as(i32, @intCast(s2[2])) * 256 + @as(i32, @intCast(s2[3]))))));
            if (i + 3 >= len1) {
                return -1;
            }
            c = @as(u32, @bitCast(((@as(i32, @intCast(ch)) - 55296) << 10) + (@as(i32, @intCast(ch2)) - 56320) + 65536));
            if (@as(u32, @intCast(s1[
                @as(usize, @intCast((blk_191: {
                    const _old = i;
                    i += 1;
                    break :blk_191 _old;
                })))
            ])) != 240 +% (c >> 18)) {
                return -1;
            }
            if (@as(u32, @intCast(s1[
                @as(usize, @intCast((blk_192: {
                    const _old = i;
                    i += 1;
                    break :blk_192 _old;
                })))
            ])) != 128 +% ((c >> 12) & 63)) {
                return -1;
            }
            if (@as(u32, @intCast(s1[
                @as(usize, @intCast((blk_193: {
                    const _old = i;
                    i += 1;
                    break :blk_193 _old;
                })))
            ])) != 128 +% ((c >> 6) & 63)) {
                return -1;
            }
            if (@as(u32, @intCast(s1[
                @as(usize, @intCast((blk_194: {
                    const _old = i;
                    i += 1;
                    break :blk_194 _old;
                })))
            ])) != 128 +% ((c) & 63)) {
                return -1;
            }
            s2 += 2;
            len2 -= 2;
        } else if (@as(i32, @intCast(ch)) >= 56320 and @as(i32, @intCast(ch)) < 57344) {
            return -1;
        } else {
            if (i + 2 >= len1) {
                return -1;
            }
            if (@as(i32, @intCast(s1[
                @as(usize, @intCast((blk_195: {
                    const _old = i;
                    i += 1;
                    break :blk_195 _old;
                })))
            ])) != 224 + (@as(i32, @intCast(ch)) >> 12)) {
                return -1;
            }
            if (@as(i32, @intCast(s1[
                @as(usize, @intCast((blk_196: {
                    const _old = i;
                    i += 1;
                    break :blk_196 _old;
                })))
            ])) != 128 + ((@as(i32, @intCast(ch)) >> 6) & 63)) {
                return -1;
            }
            if (@as(i32, @intCast(s1[
                @as(usize, @intCast((blk_197: {
                    const _old = i;
                    i += 1;
                    break :blk_197 _old;
                })))
            ])) != 128 + (@as(i32, @intCast((ch))) & 63)) {
                return -1;
            }
        }
        s2 += 2;
        len2 -= 2;
    }
    return i;
}

pub fn stbtt_CompareUTF8toUTF16_bigendian_internal(s1: ?*u8, len1: i32, s2: ?*u8, len2: i32) i32 {
    return @as(i32, @intFromBool(len1 == stbtt__CompareUTF8toUTF16_bigendian_prefix(@as([*]stbtt_uint8, @ptrCast(@alignCast((s1).?))), len1, @as([*]stbtt_uint8, @ptrCast(@alignCast((s2).?))), len2)));
}

// returns results in whatever encoding you request... but note that 2-byte encodings
// will be BIG-ENDIAN... use stbtt_CompareUTF8toUTF16_bigendian() to compare
pub fn stbtt_GetFontNameString(font: ?*const stbtt_fontinfo, length: ?*i32, platformID: i32, encodingID: i32, languageID: i32, nameID: i32) ?[]const u8 {
    var i: stbtt_int32 = zestDefaultInit(stbtt_int32);
    var count: stbtt_int32 = zestDefaultInit(stbtt_int32);
    var stringOffset: stbtt_int32 = zestDefaultInit(stbtt_int32);
    const fc: [*]stbtt_uint8 = font.?.data;
    const offset: stbtt_uint32 = @as(u32, @bitCast(font.?.fontstart));
    const nm: stbtt_uint32 = stbtt__find_table(fc, offset, "name");
    if (!((nm) != 0)) {
        return null;
    }
    count = @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(nm)) + 2))));
    stringOffset = @as(i32, @bitCast(nm +% @as(u32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(nm)) + 4))))));
    {
        i = 0;
        while (i < count) : (i += 1) {
            const loc: stbtt_uint32 = nm +% 6 +% @as(u32, @bitCast(12 * i));
            if (platformID == @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 0)))) and encodingID == @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 2)))) and languageID == @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 4)))) and nameID == @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 6))))) {
                length.?.* = @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 8))));
                return (blk_198: {
                    const _bc = ((blk_199: {
                        const _p_199 = (blk_200: {
                            const _p_200 = fc;
                            const _off_200: isize = @intCast(stringOffset);
                            const _mp_200 = switch (@typeInfo(@TypeOf(_p_200))) {
                                .pointer => |_zpi| if (_zpi.size == .slice) _p_200.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_200)) else _p_200,
                                else => _p_200,
                            };
                            break :blk_200 if (_off_200 >= 0) _mp_200 + @as(usize, @intCast(_off_200)) else _mp_200 - @as(usize, @abs(_off_200));
                        });
                        const _off_199: isize = @intCast(@as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 10)))));
                        const _mp_199 = switch (@typeInfo(@TypeOf(_p_199))) {
                            .pointer => |_zpi| if (_zpi.size == .slice) _p_199.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_199)) else _p_199,
                            else => _p_199,
                        };
                        break :blk_199 if (_off_199 >= 0) _mp_199 + @as(usize, @intCast(_off_199)) else _mp_199 - @as(usize, @abs(_off_199));
                    }));
                    break :blk_198 switch (@typeInfo(@TypeOf(_bc))) {
                        .optional => if (_bc) |_p| @as(?[]const u8, std.mem.span(@as([*:0]const u8, @ptrCast(@alignCast(_p))))) else null,
                        .pointer => |_zpi| if (_zpi.size == .slice) @as(?[]const u8, _bc) else @as(?[]const u8, std.mem.span(@as([*:0]const u8, @ptrCast(@alignCast(_bc))))),
                        else => null,
                    };
                });
            }
        }
    }
    return null;
}

// convert utf16 to utf8 and return the length required to output NUL-terminated; buffer_len of 0 means to just query length
// if you pass a buffer that's too small, it'll NULL terminate and return the actual length computed
pub fn stbtt__ConvertUTF16BEtoUTF8(buffer: [*]u8, buffer_len: usize, src: [*]u8, src_len_raw: usize) i32 {
    const src_len: i32 = @as(i32, @bitCast(@as(u32, @truncate(src_len_raw))));
    var write_max: i32 = 0;
    var i: i32 = 0;
    var write: i32 = 0;
    var off: i32 = 0;
    write = @as(i32, @intFromBool((buffer_len != 0)));
    write_max = @as(i32, @bitCast(@as(u32, @truncate((buffer_len -% 1)))));
    if (@as(usize, @bitCast(@as(isize, @intCast(src_len)))) != src_len_raw) {
        return -1;
    }
    if ((write) != 0) {
        if (write_max < 0 or (@as(usize, @bitCast(@as(isize, @intCast(write_max)))) +% 1 != buffer_len and write_max != 0)) {
            return -1;
        }
    }
    if (buffer_len == 1) {
        buffer[0] = 0;
        return 1;
    }
    while (off < src_len) {
        const ch: stbtt_uint16 = @as(u16, @truncate(@as(u32, @bitCast(@as(i32, @intCast(src[@as(usize, @intCast(off + 0))])) * 256 + @as(i32, @intCast(src[@as(usize, @intCast(off + 1))]))))));
        off += 2;
        if (@as(i32, @intCast(ch)) < 128) {
            if ((write) != 0) {
                if (i >= write_max) {
                    buffer[@as(usize, @intCast(i))] = 0;
                    return i + 1;
                }
                buffer[@as(usize, @intCast(i))] = @as(u8, @truncate(ch));
            }
            i += 1;
        } else if (@as(i32, @intCast(ch)) < 2048) {
            if ((write) != 0) {
                if (i + 1 >= write_max) {
                    buffer[@as(usize, @intCast(i))] = 0;
                    return i + 1;
                }
                buffer[@as(usize, @intCast(i + 0))] = @as(u8, @truncate(@as(u32, @bitCast((192 + (@as(i32, @intCast(ch)) >> 6))))));
                buffer[@as(usize, @intCast(i + 1))] = @as(u8, @truncate(@as(u32, @bitCast((128 + (@as(i32, @intCast(ch)) & 63))))));
            }
            i += 2;
        } else if (@as(i32, @intCast(ch)) >= 55296 and @as(i32, @intCast(ch)) < 56320) {
            var c: stbtt_uint32 = zestDefaultInit(stbtt_uint32);
            const ch2: stbtt_uint16 = @as(u16, @truncate(@as(u32, @bitCast(@as(i32, @intCast(src[@as(usize, @intCast(off + 0))])) * 256 + @as(i32, @intCast(src[@as(usize, @intCast(off + 1))]))))));
            off += 2;
            if ((write) != 0) {
                if (i + 3 >= write_max) {
                    buffer[@as(usize, @intCast(i))] = 0;
                    return i + 1;
                }
                c = @as(u32, @bitCast(((@as(i32, @intCast(ch)) - 55296) << 10) + (@as(i32, @intCast(ch2)) - 56320) + 65536));
                buffer[@as(usize, @intCast(i + 0))] = @as(u8, @truncate((240 +% (c >> 18))));
                buffer[@as(usize, @intCast(i + 1))] = @as(u8, @truncate((128 +% ((c >> 12) & 63))));
                buffer[@as(usize, @intCast(i + 2))] = @as(u8, @truncate((128 +% ((c >> 6) & 63))));
                buffer[@as(usize, @intCast(i + 3))] = @as(u8, @truncate((128 +% ((c) & 63))));
            }
            i += 4;
        } else if (@as(i32, @intCast(ch)) >= 56320 and @as(i32, @intCast(ch)) < 57344) {
            if ((write) != 0) {
                buffer[@as(usize, @intCast(i))] = 0;
            }
            return -1;
        } else {
            if ((write) != 0) {
                if (i + 2 >= write_max) {
                    buffer[@as(usize, @intCast(i))] = 0;
                    return i + 1;
                }
                buffer[@as(usize, @intCast(i + 0))] = @as(u8, @truncate(@as(u32, @bitCast((224 + (@as(i32, @intCast(ch)) >> 12))))));
                buffer[@as(usize, @intCast(i + 1))] = @as(u8, @truncate(@as(u32, @bitCast((128 + ((@as(i32, @intCast(ch)) >> 6) & 63))))));
                buffer[@as(usize, @intCast(i + 2))] = @as(u8, @truncate(@as(u32, @bitCast((128 + (@as(i32, @intCast((ch))) & 63))))));
            }
            i += 3;
        }
    }
    if ((write) != 0) {
        buffer[@as(usize, @intCast(i))] = 0;
    }
    return i + 1;
}

// Returns the english full name of the font as UTF-8
pub fn stbtt_GetFontNameDefault(font: ?*const stbtt_fontinfo, buffer: ?[*]u8, buffer_len: usize) i32 {
    var i: stbtt_int32 = zestDefaultInit(stbtt_int32);
    var count: stbtt_int32 = zestDefaultInit(stbtt_int32);
    var stringOffset: stbtt_int32 = zestDefaultInit(stbtt_int32);
    const fc: [*]stbtt_uint8 = font.?.data;
    const offset: stbtt_uint32 = @as(u32, @bitCast(font.?.fontstart));
    const nm: stbtt_uint32 = stbtt__find_table(fc, offset, "name");
    if (!((nm) != 0)) {
        return -1;
    }
    count = @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(nm)) + 2))));
    stringOffset = @as(i32, @bitCast(nm +% @as(u32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(nm)) + 4))))));
    {
        i = 0;
        while (i < count) : (i += 1) {
            var str: ?*u8 = null;
            var platformId: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
            var encodingId: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
            var languageId: stbtt_uint16 = zestDefaultInit(stbtt_uint16);
            var length: usize = 0;
            const loc: stbtt_uint32 = nm +% 6 +% @as(u32, @bitCast(12 * i));
            if (@as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 6)))) != 4) {
                continue;
            }
            platformId = ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 0));
            encodingId = ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 2));
            languageId = ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 4));
            if (!((@as(i32, @intCast(platformId)) == STBTT_PLATFORM_ID_MAC and @as(i32, @intCast(languageId)) == STBTT_MAC_LANG_ENGLISH)) and !((@as(i32, @intCast(platformId)) == STBTT_PLATFORM_ID_MICROSOFT and @as(i32, @intCast(languageId)) == STBTT_MS_LANG_ENGLISH))) {
                continue;
            }
            length = @as(usize, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 8))));
            str = @as(?*u8, @ptrCast(@alignCast(((blk_201: {
                const _p_201 = (blk_202: {
                    const _p_202 = fc;
                    const _off_202: isize = @intCast(stringOffset);
                    const _mp_202 = switch (@typeInfo(@TypeOf(_p_202))) {
                        .pointer => |_zpi| if (_zpi.size == .slice) _p_202.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_202)) else _p_202,
                        else => _p_202,
                    };
                    break :blk_202 if (_off_202 >= 0) _mp_202 + @as(usize, @intCast(_off_202)) else _mp_202 - @as(usize, @abs(_off_202));
                });
                const _off_201: isize = @intCast(@as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 10)))));
                const _mp_201 = switch (@typeInfo(@TypeOf(_p_201))) {
                    .pointer => |_zpi| if (_zpi.size == .slice) _p_201.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_201)) else _p_201,
                    else => _p_201,
                };
                break :blk_201 if (_off_201 >= 0) _mp_201 + @as(usize, @intCast(_off_201)) else _mp_201 - @as(usize, @abs(_off_201));
            })))));
            if (@as(i32, @intCast(platformId)) == STBTT_PLATFORM_ID_UNICODE or (@as(i32, @intCast(platformId)) == STBTT_PLATFORM_ID_MICROSOFT and (@as(i32, @intCast(encodingId)) == 1 or @as(i32, @intCast(encodingId)) == 10))) {
                return stbtt__ConvertUTF16BEtoUTF8(buffer.?, buffer_len, @as([*]u8, @ptrCast(@alignCast((str).?))), length);
            } else {
                if (buffer == null) {
                    return @as(i32, @bitCast(@as(u32, @truncate(length))));
                }
                if (length < buffer_len) {
                    (struct {
                        fn _copy(_ds: anytype, _ss: anytype, _n: usize) void {
                            const _md: []u8 = switch (@typeInfo(@TypeOf(_ds))) {
                                .pointer => |_zpi| switch (_zpi.size) {
                                    .slice => if (_zpi.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds)[0.._n],
                                    .one => if (@typeInfo(_zpi.child) == .array) (if (@typeInfo(_zpi.child).array.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds[0..])[0.._n]) else if (@typeInfo(_zpi.child) != .@"opaque" and _n <= @sizeOf(_zpi.child)) std.mem.asBytes(_ds)[0.._n] else @as([*]u8, @ptrCast(_ds))[0.._n],
                                    .many, .c => @as([*]u8, @ptrCast(_ds))[0.._n],
                                },
                                else => @as([*]u8, @ptrCast(_ds))[0.._n],
                            };
                            if (comptime @typeInfo(@TypeOf(_ss)) == .pointer and @typeInfo(@TypeOf(_ss)).pointer.size == .slice) {
                                const _raw_ms: []const u8 = if (@typeInfo(@TypeOf(_ss)).pointer.child == u8) _ss else std.mem.sliceAsBytes(_ss);
                                const _cn = @min(_n, _raw_ms.len);
                                @memcpy(_md[0.._cn], _raw_ms[0.._cn]);
                                if (_cn < _n) @memset(_md[_cn.._n], 0);
                                return;
                            }
                            const _ms: []const u8 = switch (@typeInfo(@TypeOf(_ss))) {
                                .pointer => |_zpi| switch (_zpi.size) {
                                    .slice => if (_zpi.child == u8) _ss[0.._n] else std.mem.sliceAsBytes(_ss)[0.._n],
                                    .one => if (@typeInfo(_zpi.child) == .array) (if (@typeInfo(_zpi.child).array.child == u8) _ss[0.._n] else std.mem.sliceAsBytes(_ss[0..])[0.._n]) else if (@typeInfo(_zpi.child) != .@"opaque" and _n <= @sizeOf(_zpi.child)) std.mem.asBytes(_ss)[0.._n] else @as([*]const u8, @ptrCast(_ss))[0.._n],
                                    .many, .c => @as([*]const u8, @ptrCast(_ss))[0.._n],
                                },
                                .array => |_zai| if (_zai.child == u8) _ss[0.._n] else std.mem.sliceAsBytes(&_ss)[0.._n],
                                else => @as([*]const u8, @ptrCast(_ss))[0.._n],
                            };
                            @memcpy(_md, _ms);
                        }
                        fn _zrun(_d_in: anytype, _s_in: anytype, _n: usize) void {
                            if (_n == 0) return;
                            _copy(switch (@typeInfo(@TypeOf(_d_in))) {
                                .optional => _d_in.?,
                                else => _d_in,
                            }, switch (@typeInfo(@TypeOf(_s_in))) {
                                .optional => _s_in.?,
                                else => _s_in,
                            }, _n);
                        }
                    })._zrun(buffer, str, length);
                    buffer.?[length] = 0;
                    return @as(i32, @bitCast(@as(u32, @truncate(length))));
                } else {
                    (struct {
                        fn _copy(_ds: anytype, _ss: anytype, _n: usize) void {
                            const _md: []u8 = switch (@typeInfo(@TypeOf(_ds))) {
                                .pointer => |_zpi| switch (_zpi.size) {
                                    .slice => if (_zpi.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds)[0.._n],
                                    .one => if (@typeInfo(_zpi.child) == .array) (if (@typeInfo(_zpi.child).array.child == u8) _ds[0.._n] else std.mem.sliceAsBytes(_ds[0..])[0.._n]) else if (@typeInfo(_zpi.child) != .@"opaque" and _n <= @sizeOf(_zpi.child)) std.mem.asBytes(_ds)[0.._n] else @as([*]u8, @ptrCast(_ds))[0.._n],
                                    .many, .c => @as([*]u8, @ptrCast(_ds))[0.._n],
                                },
                                else => @as([*]u8, @ptrCast(_ds))[0.._n],
                            };
                            if (comptime @typeInfo(@TypeOf(_ss)) == .pointer and @typeInfo(@TypeOf(_ss)).pointer.size == .slice) {
                                const _raw_ms: []const u8 = if (@typeInfo(@TypeOf(_ss)).pointer.child == u8) _ss else std.mem.sliceAsBytes(_ss);
                                const _cn = @min(_n, _raw_ms.len);
                                @memcpy(_md[0.._cn], _raw_ms[0.._cn]);
                                if (_cn < _n) @memset(_md[_cn.._n], 0);
                                return;
                            }
                            const _ms: []const u8 = switch (@typeInfo(@TypeOf(_ss))) {
                                .pointer => |_zpi| switch (_zpi.size) {
                                    .slice => if (_zpi.child == u8) _ss[0.._n] else std.mem.sliceAsBytes(_ss)[0.._n],
                                    .one => if (@typeInfo(_zpi.child) == .array) (if (@typeInfo(_zpi.child).array.child == u8) _ss[0.._n] else std.mem.sliceAsBytes(_ss[0..])[0.._n]) else if (@typeInfo(_zpi.child) != .@"opaque" and _n <= @sizeOf(_zpi.child)) std.mem.asBytes(_ss)[0.._n] else @as([*]const u8, @ptrCast(_ss))[0.._n],
                                    .many, .c => @as([*]const u8, @ptrCast(_ss))[0.._n],
                                },
                                .array => |_zai| if (_zai.child == u8) _ss[0.._n] else std.mem.sliceAsBytes(&_ss)[0.._n],
                                else => @as([*]const u8, @ptrCast(_ss))[0.._n],
                            };
                            @memcpy(_md, _ms);
                        }
                        fn _zrun(_d_in: anytype, _s_in: anytype, _n: usize) void {
                            if (_n == 0) return;
                            _copy(switch (@typeInfo(@TypeOf(_d_in))) {
                                .optional => _d_in.?,
                                else => _d_in,
                            }, switch (@typeInfo(@TypeOf(_s_in))) {
                                .optional => _s_in.?,
                                else => _s_in,
                            }, _n);
                        }
                    })._zrun(buffer, str, buffer_len -% 1);
                    buffer.?[buffer_len -% 1] = 0;
                    return @as(i32, @bitCast(@as(u32, @truncate(length))));
                }
            }
        }
    }
    return -1;
}

pub fn stbtt__matchpair(fc: [*]stbtt_uint8, nm: stbtt_uint32, name: [*]stbtt_uint8, nlen: stbtt_int32, target_id: stbtt_int32, next_id: stbtt_int32) i32 {
    var i: stbtt_int32 = zestDefaultInit(stbtt_int32);
    const count: stbtt_int32 = @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(nm)) + 2))));
    const stringOffset: stbtt_int32 = @as(i32, @bitCast(nm +% @as(u32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(nm)) + 4))))));
    {
        i = 0;
        while (i < count) : (i += 1) {
            const loc: stbtt_uint32 = nm +% 6 +% @as(u32, @bitCast(12 * i));
            const id: stbtt_int32 = @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 6))));
            if (id == target_id) {
                // find the encoding
                const platform: stbtt_int32 = @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 0))));
                const encoding: stbtt_int32 = @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 2))));
                const language: stbtt_int32 = @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 4))));
                // is this a Unicode encoding?
                if (platform == 0 or (platform == 3 and encoding == 1) or (platform == 3 and encoding == 10)) {
                    var slen: stbtt_int32 = @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 8))));
                    var off: stbtt_int32 = @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 10))));
                    // check if there's a prefix match
                    var matchlen: stbtt_int32 = stbtt__CompareUTF8toUTF16_bigendian_prefix(name, nlen, @ptrCast((blk_203: {
                        const _p_203 = (blk_204: {
                            const _p_204 = fc;
                            const _off_204: isize = @intCast(stringOffset);
                            const _mp_204 = switch (@typeInfo(@TypeOf(_p_204))) {
                                .pointer => |_zpi| if (_zpi.size == .slice) _p_204.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_204)) else _p_204,
                                else => _p_204,
                            };
                            break :blk_204 if (_off_204 >= 0) _mp_204 + @as(usize, @intCast(_off_204)) else _mp_204 - @as(usize, @abs(_off_204));
                        });
                        const _off_203: isize = @intCast(off);
                        const _mp_203 = switch (@typeInfo(@TypeOf(_p_203))) {
                            .pointer => |_zpi| if (_zpi.size == .slice) _p_203.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_203)) else _p_203,
                            else => _p_203,
                        };
                        break :blk_203 if (_off_203 >= 0) _mp_203 + @as(usize, @intCast(_off_203)) else _mp_203 - @as(usize, @abs(_off_203));
                    })), slen);
                    if (matchlen >= 0) {
                        // check for target_id+1 immediately following, with same encoding & language
                        if (i + 1 < count and @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 12 + 6)))) == next_id and @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 12)))) == platform and @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 12 + 2)))) == encoding and @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 12 + 4)))) == language) {
                            slen = @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 12 + 8))));
                            off = @as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(loc)) + 12 + 10))));
                            if (slen == 0) {
                                if (matchlen == nlen) {
                                    return 1;
                                }
                            } else if (matchlen < nlen and @as(i32, @intCast(name[@as(usize, @intCast(matchlen))])) == 32) {
                                matchlen += 1;
                                if ((stbtt_CompareUTF8toUTF16_bigendian_internal(@as(?*u8, @ptrCast(@alignCast(((blk_205: {
                                    const _p_205 = name;
                                    const _off_205: isize = @intCast(matchlen);
                                    const _mp_205 = switch (@typeInfo(@TypeOf(_p_205))) {
                                        .pointer => |_zpi| if (_zpi.size == .slice) _p_205.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_205)) else _p_205,
                                        else => _p_205,
                                    };
                                    break :blk_205 if (_off_205 >= 0) _mp_205 + @as(usize, @intCast(_off_205)) else _mp_205 - @as(usize, @abs(_off_205));
                                }))))), nlen - matchlen, @as(?*u8, @ptrCast(@alignCast(((blk_206: {
                                    const _p_206 = (blk_207: {
                                        const _p_207 = fc;
                                        const _off_207: isize = @intCast(stringOffset);
                                        const _mp_207 = switch (@typeInfo(@TypeOf(_p_207))) {
                                            .pointer => |_zpi| if (_zpi.size == .slice) _p_207.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_207)) else _p_207,
                                            else => _p_207,
                                        };
                                        break :blk_207 if (_off_207 >= 0) _mp_207 + @as(usize, @intCast(_off_207)) else _mp_207 - @as(usize, @abs(_off_207));
                                    });
                                    const _off_206: isize = @intCast(off);
                                    const _mp_206 = switch (@typeInfo(@TypeOf(_p_206))) {
                                        .pointer => |_zpi| if (_zpi.size == .slice) _p_206.ptr else if (_zpi.size == .one) @as(if (_zpi.attrs.@"const") [*]const _zpi.child else [*]_zpi.child, @ptrCast(_p_206)) else _p_206,
                                        else => _p_206,
                                    };
                                    break :blk_206 if (_off_206 >= 0) _mp_206 + @as(usize, @intCast(_off_206)) else _mp_206 - @as(usize, @abs(_off_206));
                                }))))), slen)) != 0) {
                                    return 1;
                                }
                            }
                        } else {
                            // if nothing immediately following
                            if (matchlen == nlen) {
                                return 1;
                            }
                        }
                    }
                }
            }
        }
    }
    return 0;
}

pub fn stbtt__matches(fc: [*]stbtt_uint8, offset: stbtt_uint32, name: ?*stbtt_uint8, flags: stbtt_int32) i32 {
    const nlen: stbtt_int32 = @as(i32, @bitCast(@as(u32, @truncate((blk_208: {
        const _slr_209 = (blk_209: {
            const _cp = @as(?*u8, @ptrCast(@alignCast(name)));
            break :blk_209 switch (@typeInfo(@TypeOf(_cp))) {
                .optional => if (_cp) |_p| (if (@typeInfo(@TypeOf(_p)) == .pointer and @typeInfo(@TypeOf(_p)).pointer.size == .slice) @as(?[]const u8, _p) else @as(?[]const u8, std.mem.sliceTo(@as([*:0]const u8, @ptrCast(_p)), 0))) else null,
                .pointer => |_zpi| if (_zpi.size == .slice) @as(?[]const u8, _cp) else @as(?[]const u8, std.mem.sliceTo(@as([*:0]const u8, @ptrCast(_cp)), 0)),
                else => null,
            };
        });
        const _sls_209 = switch (@typeInfo(@TypeOf(_slr_209))) {
            .optional => _slr_209.?,
            else => _slr_209,
        };
        break :blk_208 switch (@typeInfo(@TypeOf(_sls_209))) {
            .pointer => |_zpi| switch (_zpi.size) {
                .slice => std.mem.sliceTo(_sls_209, 0).len,
                .one => if (@typeInfo(_zpi.child) == .array) std.mem.sliceTo(_sls_209, 0).len else std.mem.len(@as([*:0]const u8, @ptrCast(_sls_209))),
                .many, .c => if (_zpi.sentinel() != null) std.mem.len(_sls_209) else std.mem.len(@as([*:0]const u8, @ptrCast(_sls_209))),
            },
            .array => std.mem.sliceTo(&_sls_209, 0).len,
            else => @as(usize, 0),
        };
    })))));
    var nm: stbtt_uint32 = zestDefaultInit(stbtt_uint32);
    var hd: stbtt_uint32 = zestDefaultInit(stbtt_uint32);
    if (!((stbtt__isfont(@ptrCast(fc + @as(usize, @intCast(offset))))) != 0)) {
        return 0;
    }
    // check italics/bold/underline flags in macStyle...
    if ((flags) != 0) {
        hd = stbtt__find_table(fc, offset, "head");
        if ((@as(i32, @intCast(ttUSHORT(@ptrCast(fc + @as(usize, @intCast(hd)) + 44)))) & 7) != (flags & 7)) {
            return 0;
        }
    }
    nm = stbtt__find_table(fc, offset, "name");
    if (!((nm) != 0)) {
        return 0;
    }
    if ((flags) != 0) {
        // if we checked the macStyle flags, then just check the family and ignore the subfamily
        if ((stbtt__matchpair(fc, nm, @ptrCast(name.?), nlen, 16, -1)) != 0) {
            return 1;
        }
        if ((stbtt__matchpair(fc, nm, @ptrCast(name.?), nlen, 1, -1)) != 0) {
            return 1;
        }
        if ((stbtt__matchpair(fc, nm, @ptrCast(name.?), nlen, 3, -1)) != 0) {
            return 1;
        }
    } else {
        if ((stbtt__matchpair(fc, nm, @ptrCast(name.?), nlen, 16, 17)) != 0) {
            return 1;
        }
        if ((stbtt__matchpair(fc, nm, @ptrCast(name.?), nlen, 1, 2)) != 0) {
            return 1;
        }
        if ((stbtt__matchpair(fc, nm, @ptrCast(name.?), nlen, 3, -1)) != 0) {
            return 1;
        }
    }
    return 0;
}

pub fn stbtt_FindMatchingFont_internal(font_collection: ?*u8, name_utf8: ?*u8, flags: stbtt_int32) i32 {
    var i: stbtt_int32 = zestDefaultInit(stbtt_int32);
    {
        i = 0;
        while (true) : (i += 1) {
            const off: stbtt_int32 = stbtt_GetFontOffsetForIndex((if (font_collection) |_zp_210| @as(?*const @TypeOf(_zp_210.*), _zp_210) else null), i);
            if (off < 0) {
                return off;
            }
            if ((stbtt__matches(@ptrCast(font_collection.?), @as(u32, @bitCast(off)), @as(?*stbtt_uint8, @ptrCast(@alignCast(name_utf8))), flags)) != 0) {
                return off;
            }
        }
    }
}

pub fn stbtt_BakeFontBitmap(data: ?*const u8, offset: i32, pixel_height: f32, pixels: ?*u8, pw: i32, ph: i32, first_char: i32, num_chars: i32, chardata: []stbtt_bakedchar) i32 {
    return stbtt_BakeFontBitmap_internal(@constCast(data), offset, pixel_height, @ptrCast(pixels.?), pw, ph, first_char, num_chars, chardata);
}

pub fn stbtt_GetFontOffsetForIndex(data: ?*const u8, index: i32) i32 {
    return stbtt_GetFontOffsetForIndex_internal(@ptrCast(@constCast(data).?), index);
}

pub fn stbtt_GetNumberOfFonts(data: ?*const u8) i32 {
    return stbtt_GetNumberOfFonts_internal(@ptrCast(@constCast(data).?));
}

pub fn stbtt_InitFont(info: ?*stbtt_fontinfo, data: ?*const u8, offset: i32) i32 {
    return stbtt_InitFont_internal(info, @ptrCast(@constCast(data).?), offset);
}

pub fn stbtt_FindMatchingFont(fontdata: ?*const u8, name: ?[]const u8, flags: i32) i32 {
    return stbtt_FindMatchingFont_internal(@constCast(fontdata), (blk_211: {
        const _cd_212 = name;
        break :blk_211 switch (@typeInfo(@TypeOf(_cd_212))) {
            .optional => |_zoi| if (_cd_212) |_zs| (if (@typeInfo(_zoi.child) == .pointer and @typeInfo(_zoi.child).pointer.size == .slice) @as(?*u8, @ptrCast(@constCast(_zs.ptr))) else @as(?*u8, @ptrCast(@constCast(_zs)))) else @as(?*u8, null),
            .pointer => |_zpi| if (_zpi.size == .slice) @as(?*u8, @ptrCast(@constCast(_cd_212.ptr))) else @as(?*u8, @ptrCast(@constCast(_cd_212))),
            else => @constCast(_cd_212),
        };
    }), flags);
}

pub fn stbtt_CompareUTF8toUTF16_bigendian(s1: ?[]const u8, len1: i32, s2: ?[]const u8, len2: i32) i32 {
    return stbtt_CompareUTF8toUTF16_bigendian_internal((blk_212: {
        const _cd_213 = s1;
        break :blk_212 switch (@typeInfo(@TypeOf(_cd_213))) {
            .optional => |_zoi| if (_cd_213) |_zs| (if (@typeInfo(_zoi.child) == .pointer and @typeInfo(_zoi.child).pointer.size == .slice) @as(?*u8, @ptrCast(@constCast(_zs.ptr))) else @as(?*u8, @ptrCast(@constCast(_zs)))) else @as(?*u8, null),
            .pointer => |_zpi| if (_zpi.size == .slice) @as(?*u8, @ptrCast(@constCast(_cd_213.ptr))) else @as(?*u8, @ptrCast(@constCast(_cd_213))),
            else => @constCast(_cd_213),
        };
    }), len1, (blk_213: {
        const _cd_214 = s2;
        break :blk_213 switch (@typeInfo(@TypeOf(_cd_214))) {
            .optional => |_zoi| if (_cd_214) |_zs| (if (@typeInfo(_zoi.child) == .pointer and @typeInfo(_zoi.child).pointer.size == .slice) @as(?*u8, @ptrCast(@constCast(_zs.ptr))) else @as(?*u8, @ptrCast(@constCast(_zs)))) else @as(?*u8, null),
            .pointer => |_zpi| if (_zpi.size == .slice) @as(?*u8, @ptrCast(@constCast(_cd_214.ptr))) else @as(?*u8, @ptrCast(@constCast(_cd_214))),
            else => @constCast(_cd_214),
        };
    }), len2);
}

pub fn huey_stbtt_get_font_offset_for_index(data: ?*const u8, index: i32) i32 {
    return stbtt_GetFontOffsetForIndex(data, index);
}

pub fn huey_stbtt_init_font(info_buf: ?*anyopaque, data: ?*const u8, offset: i32) i32 {
    return stbtt_InitFont(@as(?*stbtt_fontinfo, @ptrCast(@alignCast(info_buf))), data, offset);
}

pub fn huey_stbtt_get_font_vmetrics(info_buf: ?*const anyopaque, ascent: ?*i32, descent: ?*i32, line_gap: ?*i32) void {
    stbtt_GetFontVMetrics(@as(?*const stbtt_fontinfo, @ptrCast(@alignCast(info_buf))), ascent, descent, line_gap);
}

pub fn huey_stbtt_scale_for_pixel_height(info_buf: ?*const anyopaque, pixels: f32) f32 {
    return stbtt_ScaleForPixelHeight(@as(?*const stbtt_fontinfo, @ptrCast(@alignCast(info_buf))), pixels);
}

pub fn huey_stbtt_get_codepoint_hmetrics(info_buf: ?*const anyopaque, codepoint: i32, advance_width: ?*i32, left_side_bearing: ?*i32) void {
    stbtt_GetCodepointHMetrics(@as(?*const stbtt_fontinfo, @ptrCast(@alignCast(info_buf))), codepoint, advance_width, left_side_bearing);
}

pub fn huey_stbtt_get_codepoint_bitmap_box(info_buf: ?*const anyopaque, codepoint: i32, scale_x: f32, scale_y: f32, ix0: ?*i32, iy0: ?*i32, ix1: ?*i32, iy1: ?*i32) void {
    stbtt_GetCodepointBitmapBox(@as(?*const stbtt_fontinfo, @ptrCast(@alignCast(info_buf))), codepoint, scale_x, scale_y, ix0, iy0, ix1, iy1);
}

pub fn huey_stbtt_make_codepoint_bitmap(info_buf: ?*const anyopaque, output: ?*u8, out_w: i32, out_h: i32, out_stride: i32, scale_x: f32, scale_y: f32, codepoint: i32) void {
    stbtt_MakeCodepointBitmap(@as(?*const stbtt_fontinfo, @ptrCast(@alignCast(info_buf))), output, out_w, out_h, out_stride, scale_x, scale_y, codepoint);
}

pub fn huey_stbtt_get_codepoint_kern_advance(info_buf: ?*const anyopaque, ch1: i32, ch2: i32) i32 {
    return stbtt_GetCodepointKernAdvance(@as(?*const stbtt_fontinfo, @ptrCast(@alignCast(info_buf))), ch1, ch2);
}
