const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.resolveTargetQuery(.{
        .cpu_arch = .wasm32,
        .os_tag = .emscripten,
        .abi = .musl,
    });

    const lib = b.addStaticLibrary(.{
        .name = "Kyn21kx-Web",
        .target = target,
        .root_source_file = b.path("src/main.cpp"),
    });

    const emsdk_path = "../emsdk/";
    const emscripten_include_path = std.fs.path.join(b.allocator, &[_][]const u8{ emsdk_path, "upstream", "emscripten", "system", "include" }) catch @panic("OOM");

    lib.addIncludePath(b.path("third_party/clay/include/"));
    lib.addIncludePath(b.path("third_party/raylib/include/"));
    lib.addIncludePath(b.path(emscripten_include_path));
    lib.addCSourceFile(.{ .file = b.path("src/main.cpp"), .flags = &[_][]const u8{ "-std=c++20", "-fno-exceptions" } });

    lib.linkLibC();
    lib.linkLibCpp();
    const lib_install = b.addInstallArtifact(lib, .{});

    const emcc_path = std.fs.path.join(b.allocator, &[_][]const u8{ emsdk_path, "upstream", "emscripten", "emcc" }) catch @panic("OOM");
    const raylib_path = std.fs.path.join(b.allocator, &[_][]const u8{ "third_party", "raylib", "lib", "libraylib.a" }) catch @panic("OOM");

    const emcc = b.addSystemCommand(&[_][]const u8{
        emcc_path,
        "-o",
        "index.html",
        "zig-out/lib/Kyn21kx-Web.a",
        raylib_path,
        "-Os",
        "-Wall",
        "-std=c++20",
        "-DPLATFORM_WEB",
        "-s",
        "USE_GLFW=3",
        "-s",
        "ASYNCIFY",
        "--shell-file",
        "third_party/raylib/src/shell.html",
        "-s",
        "ALLOW_UNRESOLVED_SYMBOLS=1",
        "-s",
        "NO_FILESYSTEM=1",
    });

    emcc.step.dependOn(&lib_install.step);

    const run_step = b.step("run", "Run the wasm app");
    run_step.dependOn(&emcc.step);

    b.default_step.dependOn(run_step);
}
