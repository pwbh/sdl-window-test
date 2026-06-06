const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const sdl_window_module = b.addModule("sdl-window-test", .{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });

    if (target.result.os.tag == .linux) {
        // The SDL package doesn't work for Linux yet, so we rely on system
        // packages for now.
        sdl_window_module.linkSystemLibrary("SDL3", .{});
    } else {
        const sdl_dep = b.dependency("SDL", .{});
        sdl_window_module.linkLibrary(sdl_dep.artifact("SDL3"));
    }

    const exe = b.addExecutable(.{
        .name = "sdl-window-test",
        .root_module = sdl_window_module,
    });

    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);

    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const run_step = b.step("run", "Run the app");
    run_step.dependOn(&run_cmd.step);
}
