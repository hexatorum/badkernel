const multiboot = @import("multiboot.zig");
const gdt = @import("gdt.zig");
const serial = @import("serial.zig");

const stack_size = 16384;

const flags = multiboot.HeaderFlags{
    .page_aligned = true,
    .pass_mmap = true,
};

export var header: multiboot.Header align(4) linksection(".multiboot") = .{
    .flags = flags,
    .checksum = ~(multiboot.MAGIC + @as(u32, @bitCast(flags))) + 1,
};

var stack: [stack_size]u8 align(16) linksection(".bss") = undefined;

var video: [*]u16 = @ptrFromInt(0xB8000);

export fn _start() callconv(.naked) void {
    asm volatile (
        \\movl %[stack], %%esp
        \\movl %%esp, %%ebp
        \\call %[main:P]
        :
        : [stack] "i" (&@as([*]align(16) u8, @ptrCast(&stack))[stack.len]),
          [main] "X" (&main),
    );
}

noinline fn main() callconv(.c) noreturn {
    gdt.init();

    // gdt init... ok
    video[0] = 0x0767;
    video[1] = 0x0764;
    video[2] = 0x0774;
    video[3] = 0x0720;
    video[4] = 0x0769;
    video[5] = 0x076E;
    video[6] = 0x0769;
    video[7] = 0x0774;
    video[8] = 0x072E;
    video[9] = 0x072E;
    video[10] = 0x072E;
    video[11] = 0x0720;
    video[12] = 0x076F;
    video[13] = 0x076B;

    serial.init() catch {
        video[0] = 0x0B;
        while (true) {}
    };

    // gdt init... ok
    serial.writeChar('g');
    serial.writeChar('d');
    serial.writeChar('t');
    serial.writeChar(' ');
    serial.writeChar('i');
    serial.writeChar('n');
    serial.writeChar('i');
    serial.writeChar('t');
    serial.writeChar('.');
    serial.writeChar('.');
    serial.writeChar('.');
    serial.writeChar(' ');
    serial.writeChar('o');
    serial.writeChar('k');
    serial.writeChar('\n');

    while (true) {}
}
