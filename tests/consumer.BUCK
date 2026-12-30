genrule(
    name = "schema",
    srcs = ["message.fbs", "point.fbs"],
    out = "generated",
    cmd = '$(exe flatbuffers//:flatc) --cpp -o "$OUT" -I "$SRCDIR" "$SRCDIR/point.fbs" "$SRCDIR/message.fbs"',
)

prebuilt_cxx_library(
    name = "generated",
    header_only = True,
    header_dirs = [":schema"],
    exported_deps = ["flatbuffers//:headers"],
)

cxx_module(
    name = "wire",
    srcs = ["wire.cppm"],
    deps = [":generated"],
)

cxx_module_binary(
    name = "round_trip",
    srcs = ["flatbuffers.cpp"],
    deps = [":wire"],
)

sh_test(
    name = "generated_test",
    test = ":round_trip",
)

[
    cxx_test(
        name = "parser-" + style,
        srcs = ["parser.cc"],
        deps = ["flatbuffers//:flatbuffers"],
        link_style = style,
    )
    for style in ["static", "shared"]
]
