"""Minimal cross GCC toolchain config (test harness only)."""

load("@rules_cc//cc:action_names.bzl", "ACTION_NAMES")
load(
    "@rules_cc//cc:cc_toolchain_config_lib.bzl",
    "feature",
    "flag_group",
    "flag_set",
    "tool_path",
)
load("@rules_cc//cc/common:cc_common.bzl", "cc_common")

_COMPILE = [
    ACTION_NAMES.c_compile,
    ACTION_NAMES.cpp_compile,
    ACTION_NAMES.cpp_header_parsing,
    ACTION_NAMES.cpp_module_compile,
    ACTION_NAMES.assemble,
    ACTION_NAMES.preprocess_assemble,
]
_LINK = [
    ACTION_NAMES.cpp_link_executable,
    ACTION_NAMES.cpp_link_dynamic_library,
    ACTION_NAMES.cpp_link_nodeps_dynamic_library,
]

def _impl(ctx):
    p = "/usr/bin/" + ctx.attr.prefix + "-"
    tools = [
        tool_path(name = "gcc", path = p + "gcc"),
        tool_path(name = "cpp", path = p + "cpp"),
        tool_path(name = "ar", path = p + "ar"),
        tool_path(name = "ld", path = p + "ld"),
        tool_path(name = "nm", path = p + "nm"),
        tool_path(name = "objcopy", path = p + "objcopy"),
        tool_path(name = "objdump", path = p + "objdump"),
        tool_path(name = "strip", path = p + "strip"),
        tool_path(name = "gcov", path = "/bin/false"),
        tool_path(name = "llvm-cov", path = "/bin/false"),
    ]
    features = [
        feature(name = "supports_pic", enabled = True),
        feature(name = "supports_start_end_lib", enabled = False),
        feature(name = "opt"),
        feature(name = "dbg"),
        feature(
            name = "default_compile_flags",
            enabled = True,
            flag_sets = [
                flag_set(actions = _COMPILE, flag_groups = [flag_group(flags = [
                    "-fno-omit-frame-pointer",
                    "-no-canonical-prefixes",
                    "-Wno-builtin-macro-redefined",
                    "-D__DATE__=\"redacted\"",
                    "-D__TIMESTAMP__=\"redacted\"",
                    "-D__TIME__=\"redacted\"",
                    "-O2",
                    "-g0",
                ])]),
            ],
        ),
        feature(
            name = "default_link_flags",
            enabled = True,
            flag_sets = [flag_set(actions = _LINK, flag_groups = [flag_group(flags = [
                "-lstdc++",
                "-lm",
                "-lpthread",
            ])])],
        ),
    ]
    return cc_common.create_cc_toolchain_config_info(
        ctx = ctx,
        toolchain_identifier = ctx.attr.prefix,
        host_system_name = "local",
        target_system_name = ctx.attr.prefix,
        target_cpu = ctx.attr.prefix.split("-")[0],
        target_libc = "glibc",
        compiler = "gcc",
        abi_version = "local",
        abi_libc_version = "local",
        tool_paths = tools,
        features = features,
        cxx_builtin_include_directories = [
            "/usr/" + ctx.attr.prefix + "/include",
            "/usr/lib/gcc-cross/" + ctx.attr.prefix,
            "/usr/include",
        ],
    )

cross_cc_toolchain_config = rule(
    implementation = _impl,
    attrs = {"prefix": attr.string(mandatory = True)},
)
