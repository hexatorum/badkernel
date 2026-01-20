pub inline fn in(port: u16) u8 {
    return asm volatile (
        \\inb %[port], %[ret]
        : [ret] "={ax}" (-> u8),
        : [port] "N{dx}" (port),
    );
}

pub inline fn out(port: u16, value: u8) void {
    asm volatile (
        \\outb %[value], %[port]
        :
        : [value] "{ax}" (value),
          [port] "N{dx}" (port),
    );
}
