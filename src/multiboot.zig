pub const MAGIC: u32 = 0x1BADB002;

pub const VideoModeType = enum(u32) {
    graphics = 0,
    text,
};

pub const HeaderFlags = packed struct(u32) {
    page_aligned: bool = false,
    pass_mmap: bool = false,
    pass_video: bool = false,
    _unused_1: u13 = 0,
    load_options: bool = false,
    _unused_2: u15 = 0,
};

pub const Header = extern struct {
    magic: u32 = MAGIC, // don't you dare touch that
    flags: HeaderFlags,
    checksum: u32,
    load: extern struct {
        header_addr: u32,
        load_start_addr: u32,
        load_end_addr: u32,
        bss_end_addr: u32,
        entry_addr: u32,
    } = undefined,
    video: extern struct {
        mode_type: VideoModeType,
        width: u32,
        height: u32,
        depth: u32,
    } = undefined,
};

pub const InfoFlags = packed struct(u32) {
    has_memory: bool,
    has_boot_medium: bool,
    has_cmdline: bool,
    has_module_list: bool,
    has_symbol_table: bool,
    has_shdr_table: bool,
    has_mmap: bool,
    has_drive_info: bool,
    has_rom_config: bool,
    has_loader_name: bool,
    has_apm_table: bool,
    has_video: bool,
    _unused: u20,
};

// TODO: finish later
pub const Info = struct {
    flags: InfoFlags,
    memory: struct {
        lower_amount: u32,
        upper_amount: u32,
    },
    boot_medium: u32,
    cmdline: u32,
    modules: struct {
        len: u32,
        ptr: u32,
    },
    symbols: [4]u32, // UNIMPLEMENTED!!!! we don't need this anyway
    mmap: struct {
        len: u32,
        ptr: u32,
    },
};
