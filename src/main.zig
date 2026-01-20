const multiboot = @import("multiboot.zig");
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
    var video: [*]u16 = @ptrFromInt(0xB8000);

    video[0] = 0x0768;
    video[1] = 0x0768;
    video[2] = 0x0768;

    serial.init() catch {
        video[0] = 0x0B;
        while (true) {}
    };

    // unacceptable.
    serial.writeChar('c');
    serial.writeChar('e');
    serial.writeChar('r');
    serial.writeChar('e');
    serial.writeChar('a');
    serial.writeChar('l');
    serial.writeChar(' ');
    serial.writeChar('p');
    serial.writeChar('o');
    serial.writeChar('r');
    serial.writeChar('t');
    serial.writeChar('!');
    serial.writeChar('!');
    serial.writeChar('!');
    serial.writeChar(' ');
    serial.writeChar('h');
    serial.writeChar('a');
    serial.writeChar('h');
    serial.writeChar('a');
    serial.writeChar('h');
    serial.writeChar('a');
    serial.writeChar(' ');
    serial.writeChar('g');
    serial.writeChar('e');
    serial.writeChar('d');
    serial.writeChar('d');
    serial.writeChar('i');
    serial.writeChar('t');
    serial.writeChar(' ');
    serial.writeChar('s');
    serial.writeChar('o');
    serial.writeChar(' ');
    serial.writeChar('f');
    serial.writeChar('u');
    serial.writeChar('n');
    serial.writeChar('n');
    serial.writeChar('y');
    serial.writeChar('\n');

    while (true) {}
}
