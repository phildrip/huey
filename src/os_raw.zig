//! Thin, auditable OS substrate isolating raw Linux syscalls and pointer/ABI
//! conversions so pure Huey modules compile cleanly under `-fzest` isolation.

const std = @import("std");
const builtin = @import("builtin");
const linux = std.os.linux;

/// Kernel `struct stat` matching Linux ABI for `fstat`/`fstatat64` (Linux 3.10+ / Android API 24+).
pub const KernelStat = switch (builtin.target.cpu.arch) {
    .x86_64 => extern struct {
        dev: u64,
        ino: u64,
        nlink: u64,
        mode: u32,
        uid: u32,
        gid: u32,
        __pad0: u32,
        rdev: u64,
        size: i64,
        blksize: i64,
        blocks: i64,
        atime_sec: i64,
        atime_nsec: i64,
        mtime_sec: i64,
        mtime_nsec: i64,
        ctime_sec: i64,
        ctime_nsec: i64,
        __unused: [3]i64,
    },
    .aarch64, .riscv64, .loongarch64 => extern struct {
        dev: u64,
        ino: u64,
        mode: u32,
        nlink: u32,
        uid: u32,
        gid: u32,
        rdev: u64,
        __pad1: u64,
        size: i64,
        blksize: i32,
        __pad2: i32,
        blocks: i64,
        atime_sec: i64,
        atime_nsec: i64,
        mtime_sec: i64,
        mtime_nsec: i64,
        ctime_sec: i64,
        ctime_nsec: i64,
        __unused4: u32,
        __unused5: u32,
    },
    else => @compileError("Unsupported architecture for KernelStat"),
};

/// Kernel `struct ucred` for `SO_PEERCRED` Unix socket peer credential queries.
pub const Ucred = extern struct {
    pid: i32,
    uid: u32,
    gid: u32,
};

fn negErrno(e: linux.E) usize {
    return @bitCast(-@as(isize, @intFromEnum(e)));
}

pub fn writeSlice(fd: i32, bytes: []const u8) usize {
    return linux.write(fd, bytes.ptr, bytes.len);
}

pub fn readSlice(fd: i32, buf: []u8) usize {
    return linux.read(fd, buf.ptr, buf.len);
}

pub fn preadSlice(fd: i32, buf: []u8, offset: i64) usize {
    return linux.pread(fd, buf.ptr, buf.len, offset);
}

pub fn sendtoSlice(fd: i32, bytes: []const u8, flags: u32) usize {
    return linux.sendto(fd, bytes.ptr, bytes.len, flags, null, 0);
}

pub fn recvfromSlice(fd: i32, buf: []u8, flags: u32) usize {
    return linux.recvfrom(fd, buf.ptr, buf.len, flags, null, null);
}

pub fn pollOne(pfd: *linux.pollfd, timeout_ms: i32) usize {
    return linux.poll(@ptrCast(pfd), 1, timeout_ms);
}

pub fn pollSlice(fds: []linux.pollfd, timeout_ms: i32) usize {
    return linux.poll(fds.ptr, @intCast(fds.len), timeout_ms);
}

pub fn epollWaitSlice(epfd: i32, events: []linux.epoll_event, timeout_ms: i32) usize {
    if (events.len == 0) return negErrno(.INVAL);
    const max_events: u32 = @intCast(@min(events.len, @as(usize, std.math.maxInt(i32))));
    return linux.epoll_wait(epfd, events.ptr, max_events, timeout_ms);
}

pub fn fstatFd(fd: i32, st: *KernelStat) linux.E {
    while (true) {
        const rc = linux.syscall2(.fstat, @as(usize, @bitCast(@as(isize, fd))), @intFromPtr(st));
        const err = linux.errno(rc);
        if (err == .INTR) continue;
        return err;
    }
}

pub fn fstatatPath(dirfd: i32, path: [:0]const u8, st: *KernelStat, flags: u32) linux.E {
    if (std.mem.indexOfScalar(u8, path, 0) != null) return .INVAL;
    const sys: linux.SYS = if (@hasField(linux.SYS, "fstatat64")) .fstatat64 else .newfstatat;
    const path_z: [*:0]const u8 = path.ptr;
    while (true) {
        const rc = linux.syscall4(
            sys,
            @as(usize, @bitCast(@as(isize, dirfd))),
            @intFromPtr(path_z),
            @intFromPtr(st),
            flags,
        );
        const err = linux.errno(rc);
        if (err == .INTR) continue;
        return err;
    }
}

pub fn openatPath(dirfd: i32, path: [:0]const u8, flags: linux.O, mode: linux.mode_t) usize {
    if (std.mem.indexOfScalar(u8, path, 0) != null) return negErrno(.INVAL);
    return linux.openat(dirfd, path.ptr, flags, mode);
}

pub fn unlinkPath(path: [:0]const u8) usize {
    if (std.mem.indexOfScalar(u8, path, 0) != null) return negErrno(.INVAL);
    return linux.unlink(path.ptr);
}

pub fn unlinkatPath(dirfd: i32, path: [:0]const u8, flags: u32) usize {
    if (std.mem.indexOfScalar(u8, path, 0) != null) return negErrno(.INVAL);
    return linux.unlinkat(dirfd, path.ptr, flags);
}

pub fn renameatPath(old_dirfd: i32, old_path: [:0]const u8, new_dirfd: i32, new_path: [:0]const u8) usize {
    if (std.mem.indexOfScalar(u8, old_path, 0) != null or std.mem.indexOfScalar(u8, new_path, 0) != null) {
        return negErrno(.INVAL);
    }
    return linux.renameat(old_dirfd, old_path.ptr, new_dirfd, new_path.ptr);
}

pub fn bindUnix(fd: i32, addr: *const linux.sockaddr.un, len: linux.socklen_t) usize {
    if (len < @offsetOf(linux.sockaddr.un, "path") or len > @sizeOf(linux.sockaddr.un)) {
        return negErrno(.INVAL);
    }
    return linux.bind(fd, @ptrCast(addr), len);
}

pub fn connectUnix(fd: i32, addr: *const linux.sockaddr.un, len: linux.socklen_t) usize {
    if (len < @offsetOf(linux.sockaddr.un, "path") or len > @sizeOf(linux.sockaddr.un)) {
        return negErrno(.INVAL);
    }
    return linux.connect(fd, @ptrCast(addr), len);
}

pub fn getsockoptPeerCred(fd: i32, cred: *Ucred) bool {
    cred.* = std.mem.zeroes(Ucred);
    var cred_len: linux.socklen_t = @sizeOf(Ucred);
    const rc = linux.getsockopt(
        fd,
        linux.SOL.SOCKET,
        linux.SO.PEERCRED,
        @ptrCast(cred),
        &cred_len,
    );
    return linux.errno(rc) == .SUCCESS and cred_len >= @sizeOf(Ucred);
}

pub fn getsockoptSoError(fd: i32) ?i32 {
    var so_err: i32 = 0;
    var so_len: linux.socklen_t = @sizeOf(i32);
    const rc = linux.getsockopt(
        fd,
        linux.SOL.SOCKET,
        linux.SO.ERROR,
        @ptrCast(&so_err),
        &so_len,
    );
    if (linux.errno(rc) != .SUCCESS or so_len < @sizeOf(i32)) return null;
    return so_err;
}

pub fn setsockoptI32(fd: i32, level: i32, optname: u32, val: i32) usize {
    const bytes = std.mem.asBytes(&val);
    return linux.setsockopt(fd, level, optname, bytes.ptr, @sizeOf(i32));
}

/// Safe wrapper owning a read-only shared `mmap` region.
pub const MappedRegion = struct {
    ptr: ?[*]const u8 = null,
    len: usize = 0,

    pub fn mapReadOnly(fd: i32, size: usize) !MappedRegion {
        if (size == 0) return error.MmapFailed;
        const map_rc = linux.mmap(
            null,
            size,
            .{ .READ = true },
            .{ .TYPE = .SHARED },
            fd,
            0,
        );
        if (linux.errno(map_rc) != .SUCCESS) {
            return error.MmapFailed;
        }
        if (map_rc == 0) {
            _ = linux.syscall2(.munmap, 0, size);
            return error.MmapFailed;
        }
        return .{
            .ptr = @ptrFromInt(map_rc),
            .len = size,
        };
    }

    pub fn unmap(self: *MappedRegion) void {
        if (self.ptr) |p| {
            _ = linux.munmap(p, self.len);
            self.ptr = null;
        }
        self.len = 0;
    }

    pub fn slice(self: *const MappedRegion) ?[]const u8 {
        const p = self.ptr orelse return null;
        return p[0..self.len];
    }

    pub fn isMapped(self: *const MappedRegion) bool {
        return self.ptr != null;
    }
};

test "os_raw guards: epollWaitSlice, bindUnix/connectUnix, and embedded NUL paths return EINVAL" {
    var empty_evs: [0]linux.epoll_event = .{};
    try std.testing.expectEqual(linux.E.INVAL, linux.errno(epollWaitSlice(-1, &empty_evs, 0)));

    const un_addr: linux.sockaddr.un = .{ .family = linux.AF.UNIX, .path = @splat(0) };
    try std.testing.expectEqual(linux.E.INVAL, linux.errno(connectUnix(-1, &un_addr, 128)));
    try std.testing.expectEqual(linux.E.INVAL, linux.errno(connectUnix(-1, &un_addr, 0)));
    try std.testing.expectEqual(linux.E.INVAL, linux.errno(bindUnix(-1, &un_addr, 128)));
    try std.testing.expectEqual(linux.E.INVAL, linux.errno(bindUnix(-1, &un_addr, 0)));

    var st: KernelStat = std.mem.zeroes(KernelStat);
    const bad_path: [:0]const u8 = "bad\x00path";
    try std.testing.expectEqual(linux.E.INVAL, fstatatPath(linux.AT.FDCWD, bad_path, &st, 0));
    try std.testing.expectEqual(linux.E.INVAL, linux.errno(openatPath(linux.AT.FDCWD, bad_path, .{ .ACCMODE = .RDONLY }, 0)));
    try std.testing.expectEqual(linux.E.INVAL, linux.errno(unlinkPath(bad_path)));
    try std.testing.expectEqual(linux.E.INVAL, linux.errno(unlinkatPath(linux.AT.FDCWD, bad_path, 0)));
    try std.testing.expectEqual(linux.E.INVAL, linux.errno(renameatPath(linux.AT.FDCWD, bad_path, linux.AT.FDCWD, "ok")));
    try std.testing.expectEqual(linux.E.INVAL, linux.errno(renameatPath(linux.AT.FDCWD, "ok", linux.AT.FDCWD, bad_path)));
}

test "MappedRegion handles size == 0, valid temp file mmap slice(), unmap(), and double unmap()" {
    var path_buf: [128]u8 = @splat(0);
    const path = try std.fmt.bufPrintSentinel(&path_buf, "/tmp/huey_os_raw_mmap_{d}.bin", .{linux.getpid()}, 0);
    _ = unlinkPath(path);
    defer _ = unlinkPath(path);

    const open_rc = openatPath(
        linux.AT.FDCWD,
        path,
        .{ .ACCMODE = .RDWR, .CREAT = true, .TRUNC = true, .CLOEXEC = true },
        0o644,
    );
    try std.testing.expectEqual(linux.E.SUCCESS, linux.errno(open_rc));
    const fd: i32 = @intCast(open_rc);
    defer _ = linux.close(fd);

    const payload = "huey-os-raw-mapped-region";
    try std.testing.expectEqual(linux.E.SUCCESS, linux.errno(writeSlice(fd, payload)));

    try std.testing.expectError(error.MmapFailed, MappedRegion.mapReadOnly(fd, 0));

    var region = try MappedRegion.mapReadOnly(fd, payload.len);
    try std.testing.expect(region.isMapped());
    const mapped_slice = region.slice() orelse return error.TestUnexpectedResult;
    try std.testing.expectEqual(payload.len, mapped_slice.len);
    try std.testing.expectEqualStrings(payload, mapped_slice);

    region.unmap();
    try std.testing.expect(!region.isMapped());
    try std.testing.expectEqual(@as(?[]const u8, null), region.slice());

    // Double unmap must be a safe no-op
    region.unmap();
    try std.testing.expect(!region.isMapped());
    try std.testing.expectEqual(@as(?[]const u8, null), region.slice());
}
