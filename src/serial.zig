// TODO: make a Reader interface for serial communication
const std = @import("std");
const io = @import("io.zig");

const Self = @This();
const Writer = std.io.Writer;

const base_port = 0x3F8;

var initialized: bool = false;

pub fn init() !void {
    // i have no idea what any of this does exactly i just straight up copied this from the wiki
    // (and my old kernel, which also used the code from the wiki)
    io.out(base_port + 1, 0x00);
    io.out(base_port + 3, 0x80);
    io.out(base_port, 0x03);
    io.out(base_port + 1, 0x00);
    io.out(base_port + 3, 0x03);
    io.out(base_port + 2, 0xC7);
    io.out(base_port + 4, 0x0B);
    io.out(base_port + 4, 0x1E);
    io.out(base_port, 0xAE);

    if (io.in(base_port) != 0xAE)
        return error.YourSerialPortIsFucked;

    io.out(base_port + 4, 0x0F);

    initialized = true;
}

fn readyToWrite() bool {
    return io.in(base_port + 5) & 0x20 != 0;
}

fn writeChar(char: u8) void {
    while (!readyToWrite()) {}

    io.out(base_port, char);
}

fn writeString(string: []const u8) void {
    for (string) |char| writeChar(char);
}

fn drain(w: *Writer, data: []const []const u8, splat: usize) Writer.Error!usize {
    var consumed: usize = 0;

    const last = data[data.len - 1];

    if (w.end != 0) {
        writeString(w.buffered());
        w.end = 0;
    }

    for (data[0 .. data.len - 1]) |string| {
        writeString(string);
        consumed += string.len;
    }

    if (last.len != 0) {
        for (0..splat) |_| writeString(last);
    }

    return consumed + last.len * splat;
}

pub fn writer(buffer: []u8) Writer {
    return .{
        .buffer = buffer,
        .vtable = &.{
            .drain = drain,
        },
    };
}

pub fn write(string: []const u8) void {
    var w = writer(&.{});
    _ = w.write(string) catch return;
}

pub fn print(comptime fmt: []const u8, args: anytype) void {
    var w = writer(&.{});
    _ = w.print(fmt, args) catch return;
}
