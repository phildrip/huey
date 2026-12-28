//! Audited `.zig` OS substrate: Linux `mmap`/`fstat`/atomic file-backed `MmapTokenBuffer` via `os_raw`.
//! Pure value types and Oklab/TokenTable math live in `tokens_core.zest` and are re-exported here.
const std = @import("std");
const linux = std.os.linux;
const os_raw = @import("os_raw");
const tokens_core = @import("tokens_core.zest");

pub const MAGIC = tokens_core.MAGIC;
pub const FORMAT_VERSION = tokens_core.FORMAT_VERSION;
pub const OklabColor = tokens_core.OklabColor;
pub const PseudoState = tokens_core.PseudoState;
pub const ComponentKind = tokens_core.ComponentKind;
pub const ResolvedStyle = tokens_core.ResolvedStyle;
pub const TokenTable = tokens_core.TokenTable;

var tmp_seq: std.atomic.Value(u32) = std.atomic.Value(u32).init(0);

/// Computes checksum on a copy, validates it, and atomically writes to `path` via exclusive temp file + renameat.
pub fn writeTokenFile(path: [:0]const u8, table: *const TokenTable) !void {
    if (path.len == 0 or path[path.len - 1] == '/' or std.mem.indexOfScalar(u8, path, 0) != null) {
        return error.InvalidPath;
    }

    var copy = table.*;
    copy.checksum = copy.computeChecksum();
    if (!copy.isValid()) {
        return error.InvalidTokenTable;
    }
    const bytes = std.mem.asBytes(&copy);

    const pid = linux.getpid();
    var tmp_buf: [4096]u8 = @splat(0);
    var tmp_path: [:0]const u8 = "";
    var fd: i32 = -1;
    var attempts: usize = 0;

    while (true) : (attempts += 1) {
        if (attempts >= 128) return error.OpenFailed;
        const seq = tmp_seq.fetchAdd(1, .monotonic);
        tmp_path = if (std.mem.lastIndexOfScalar(u8, path, '/')) |idx| blk: {
            const prefix = if (idx == 0) "" else path[0..idx];
            break :blk std.fmt.bufPrintSentinel(&tmp_buf, "{s}/.zgt.{d}.{d}", .{ prefix, pid, seq }, 0) catch return error.NameTooLong;
        } else std.fmt.bufPrintSentinel(&tmp_buf, ".zgt.{d}.{d}", .{ pid, seq }, 0) catch return error.NameTooLong;

        const rc = os_raw.openatPath(linux.AT.FDCWD, tmp_path, .{
            .ACCMODE = .WRONLY,
            .CREAT = true,
            .EXCL = true,
            .CLOEXEC = true,
        }, 0o644);
        const err = linux.errno(rc);
        switch (err) {
            .SUCCESS => {
                fd = @intCast(rc);
                break;
            },
            .INTR, .EXIST => continue,
            else => return error.OpenFailed,
        }
    }

    var fd_open = true;
    errdefer {
        if (fd_open) _ = linux.close(fd);
        _ = os_raw.unlinkatPath(linux.AT.FDCWD, tmp_path, 0);
    }

    var written: usize = 0;
    while (written < bytes.len) {
        const rc = os_raw.writeSlice(fd, bytes[written..]);
        const err = linux.errno(rc);
        switch (err) {
            .SUCCESS => {
                if (rc == 0) return error.WriteFailed;
                written += rc;
            },
            .INTR => continue,
            else => return error.WriteFailed,
        }
    }

    const close_rc = linux.close(fd);
    fd_open = false;
    if (linux.errno(close_rc) != .SUCCESS) {
        return error.CloseFailed;
    }

    while (true) {
        const rc = os_raw.renameatPath(linux.AT.FDCWD, tmp_path, linux.AT.FDCWD, path);
        const err = linux.errno(rc);
        switch (err) {
            .SUCCESS => break,
            .INTR => continue,
            else => return error.RenameFailed,
        }
    }
}

pub const MmapTokenBuffer = struct {
    fd: i32 = -1,
    mapped: os_raw.MappedRegion = .{},
    dev: u64 = 0,
    ino: u64 = 0,
    path_buf: [4096]u8 = @splat(0),
    path_len: usize = 0,
    active: TokenTable,

    fn pathSlice(self: *const MmapTokenBuffer) [:0]const u8 {
        return self.path_buf[0..self.path_len :0];
    }

    fn preadTokenTable(fd: i32) !TokenTable {
        var candidate: TokenTable = std.mem.zeroes(TokenTable);
        const dst = std.mem.asBytes(&candidate);
        var total: usize = 0;
        while (total < dst.len) {
            const rc = os_raw.preadSlice(fd, dst[total..], @intCast(total));
            const err = linux.errno(rc);
            switch (err) {
                .SUCCESS => {
                    if (rc == 0) return error.UnexpectedEof;
                    total += rc;
                },
                .INTR => continue,
                else => return error.ReadFailed,
            }
        }
        if (!candidate.isValid()) {
            return error.InvalidTokenTable;
        }
        return candidate;
    }

    fn openAndMap(path: [:0]const u8) !struct {
        fd: i32,
        mapped: os_raw.MappedRegion,
        dev: u64,
        ino: u64,
        table: TokenTable,
    } {
        const fd: i32 = blk: {
            while (true) {
                const rc = os_raw.openatPath(
                    linux.AT.FDCWD,
                    path,
                    .{ .ACCMODE = .RDONLY, .NONBLOCK = true, .CLOEXEC = true },
                    0,
                );
                const err = linux.errno(rc);
                switch (err) {
                    .SUCCESS => break :blk @intCast(rc),
                    .INTR => continue,
                    else => return error.OpenFailed,
                }
            }
        };
        errdefer _ = linux.close(fd);

        var st: os_raw.KernelStat = std.mem.zeroes(os_raw.KernelStat);
        if (os_raw.fstatFd(fd, &st) != .SUCCESS) {
            return error.StatFailed;
        }
        if ((st.mode & linux.S.IFMT) != linux.S.IFREG) {
            return error.NotRegularFile;
        }
        if (st.size != @sizeOf(TokenTable)) {
            return error.InvalidTokenFileSize;
        }

        const candidate = try preadTokenTable(fd);
        const mapped = try os_raw.MappedRegion.mapReadOnly(fd, @sizeOf(TokenTable));

        return .{
            .fd = fd,
            .mapped = mapped,
            .dev = st.dev,
            .ino = st.ino,
            .table = candidate,
        };
    }

    /// Opens `path`, verifies regular file & size == `@sizeOf(TokenTable)`, snapshots via `pread`, and maps `MAP.SHARED`.
    pub fn open(path: [:0]const u8) !MmapTokenBuffer {
        if (path.len == 0 or path.len >= 4096 or path[path.len - 1] == '/' or std.mem.indexOfScalar(u8, path, 0) != null) {
            return error.InvalidPath;
        }

        const res = try openAndMap(path);
        var buf = MmapTokenBuffer{
            .fd = res.fd,
            .mapped = res.mapped,
            .dev = res.dev,
            .ino = res.ino,
            .path_len = path.len,
            .active = res.table,
        };
        @memcpy(buf.path_buf[0..path.len], path);
        buf.path_buf[path.len] = 0;
        return buf;
    }

    /// Unmaps the token buffer and closes its fd cleanly. Safe on double-close.
    pub fn close(self: *MmapTokenBuffer) void {
        self.mapped.unmap();
        if (self.fd >= 0) {
            _ = linux.close(self.fd);
            self.fd = -1;
        }
    }

    /// Returns the currently active validated token table snapshot.
    pub fn current(self: *const MmapTokenBuffer) *const TokenTable {
        return &self.active;
    }

    /// Polls disk for updates via `fstatat`/`fstat` + `pread`; swaps into `active` only when valid and version/checksum changed.
    pub fn pollReload(self: *MmapTokenBuffer) bool {
        if (self.fd < 0 or !self.mapped.isMapped()) return false;

        var path_st: os_raw.KernelStat = std.mem.zeroes(os_raw.KernelStat);
        if (os_raw.fstatatPath(linux.AT.FDCWD, self.pathSlice(), &path_st, 0) != .SUCCESS) {
            return false;
        }
        if ((path_st.mode & linux.S.IFMT) != linux.S.IFREG or path_st.size != @sizeOf(TokenTable)) {
            return false;
        }

        if (path_st.dev != self.dev or path_st.ino != self.ino) {
            const next = openAndMap(self.pathSlice()) catch return false;
            self.mapped.unmap();
            if (self.fd >= 0) {
                _ = linux.close(self.fd);
            }
            self.fd = next.fd;
            self.mapped = next.mapped;
            self.dev = next.dev;
            self.ino = next.ino;

            if (next.table.version != self.active.version or next.table.checksum != self.active.checksum) {
                self.active = next.table;
                return true;
            }
            return false;
        }

        var fd_st: os_raw.KernelStat = std.mem.zeroes(os_raw.KernelStat);
        if (os_raw.fstatFd(self.fd, &fd_st) != .SUCCESS) {
            return false;
        }
        if ((fd_st.mode & linux.S.IFMT) != linux.S.IFREG or fd_st.size != @sizeOf(TokenTable)) {
            return false;
        }

        const candidate = preadTokenTable(self.fd) catch return false;
        if (candidate.version != self.active.version or candidate.checksum != self.active.checksum) {
            self.active = candidate;
            return true;
        }
        return false;
    }
};
