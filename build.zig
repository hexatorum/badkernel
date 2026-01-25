const std = @import("std");

const Target = std.Target.x86;

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{
        .default_target = .{
            .cpu_arch = .x86,
            .os_tag = .freestanding,
            .abi = .none,
            .cpu_features_sub = Target.featureSet(&.{
                .avx, .avx2, .sse, .sse2, .mmx,
            }),
        },
    });
    const optimize = b.standardOptimizeOption(.{
        .preferred_optimize_mode = .ReleaseSmall,
    });

    const kernel = b.addExecutable(.{
        .name = "kernel.elf",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    kernel.setLinkerScript(b.path("src/link.ld"));

    const copy = b.addInstallArtifact(kernel, .{
        .dest_dir = .{ .override = .{ .custom = "grub/boot/" } },
    });

    const config = b.addInstallFileWithDir(
        b.path("src/grub.cfg"),
        .{ .custom = "grub/boot/grub/" },
        "grub.cfg",
    );

    const iso = b.addSystemCommand(&.{
        "grub-mkrescue",
        "-o",
        "zig-out/os.iso",
        "zig-out/grub/",
    });
    iso.step.dependOn(&config.step);
    iso.step.dependOn(&copy.step);

    b.getInstallStep().dependOn(&iso.step);

    b.installArtifact(kernel);
}
