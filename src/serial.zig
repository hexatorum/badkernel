// TODO: make Reader and Writer interfaces for serial communication
const io = @import("io.zig");

const base_port = 0x3F8;

var initialized: bool = false;

pub fn init() !void {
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

pub fn readyToWrite() bool {
    return io.in(base_port + 5) & 0x20 != 0;
}

pub fn writeChar(char: u8) void {
    while (!readyToWrite()) {}

    io.out(base_port, char);
}
