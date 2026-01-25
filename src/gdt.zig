pub const Entry = packed struct {
    const AccessFlags = packed struct(u8) {
        a: bool = false,
        rw: bool = false,
        dc: enum(u1) { up, down } = .up,
        e: bool = false,
        s: bool = true,
        dpl: u2 = 0,
        p: bool = false,
    };

    const Flags = packed struct(u4) {
        _reserved: u1 = 0,
        l: bool = false,
        db: bool = false,
        g: enum(u1) { byte, page } = .byte,
    };

    limit_low: u16,
    base_low: u24,
    access: AccessFlags,
    limit_high: u4,
    flags: Flags,
    base_high: u8,

    pub fn new(limit: u20, base: u32, access: AccessFlags, flags: Flags) Entry {
        return comptime .{
            .limit_low = @as(u16, limit & 0xFFFF),
            .limit_high = @as(u4, (limit >> 16) & 0xF),
            .base_low = @as(u24, base & 0xFFFFFF),
            .base_high = @as(u8, (base >> 24) & 0xFF),
            .access = access,
            .flags = flags,
        };
    }
};

pub const Descriptor = extern struct {
    limit: u16 align(1),
    offset: [*]Entry align(1),
};

pub var table = [_]Entry{
    undefined,
    .new(
        0xFFFFF,
        0,
        .{ .p = true, .rw = true, .e = true, .dpl = 0 },
        .{ .g = .page, .db = true },
    ),
    .new(
        0xFFFFF,
        0,
        .{ .p = true, .rw = true, .dpl = 0 },
        .{ .g = .page, .db = true },
    ),
};
pub var descriptor = Descriptor{
    .limit = @sizeOf(@TypeOf(table)) - 1,
    .offset = &table,
};

pub noinline fn init() void {
    asm volatile (
        \\lgdtl (%[gdt])
        :
        : [gdt] "r" (&descriptor),
    );

    asm volatile (
        \\ljmp $0x08, $.exit
        \\.exit:
    );

    asm volatile (
        \\mov $0x10, %%ax
        \\mov %%ax, %%ds
        \\mov %%ax, %%es
        \\mov %%ax, %%fs
        \\mov %%ax, %%gs
        \\mov %%ax, %%ss
        ::: .{ .eax = true });
}
