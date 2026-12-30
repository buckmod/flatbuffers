load("//tests:upstream.bzl", "upstream_tests")

_TEST_FILES = upstream_tests() if get_cell_name() == get_root_cell_name() else {}

http_archive(
    name = "source",
    urls = ["https://codeload.github.com/google/flatbuffers/tar.gz/v26.12.11"],
    sha256 = "e08a67d118193cde575ad720f8c153984cfa2309971343cf7196612e689cb301",
    strip_prefix = "flatbuffers-26.12.11",
    sub_targets = {
        "include": ["include"],
        "src": ["src"],
        "grpc": ["grpc"],
        "library": [
            "src/file_manager.cpp",
            "src/file_name_manager.cpp",
            "src/idl_parser.cpp",
            "src/idl_gen_text.cpp",
            "src/reflection.cpp",
            "src/util.cpp",
        ],
        "compiler": [
            "src/idl_gen_binary.cpp",
            "src/idl_gen_cpp.cpp",
            "src/idl_gen_csharp.cpp",
            "src/idl_gen_dart.cpp",
            "src/idl_gen_kotlin.cpp",
            "src/idl_gen_kotlin_kmp.cpp",
            "src/idl_gen_go.cpp",
            "src/idl_gen_java.cpp",
            "src/idl_gen_ts.cpp",
            "src/idl_gen_php.cpp",
            "src/idl_gen_python.cpp",
            "src/idl_gen_lobster.cpp",
            "src/idl_gen_rust.cpp",
            "src/idl_gen_fbs.cpp",
            "src/idl_gen_grpc.cpp",
            "src/idl_gen_json_schema.cpp",
            "src/idl_gen_swift.cpp",
            "src/flatc.cpp",
            "src/flatc_main.cpp",
            "include/codegen/python.cc",
            "src/binary_annotator.cpp",
            "src/annotated_binary_text_gen.cpp",
            "src/bfbs_gen_lua.cpp",
            "src/bfbs_gen_nim.cpp",
            "src/code_generators.cpp",
            "grpc/src/compiler/cpp_generator.cc",
            "grpc/src/compiler/go_generator.cc",
            "grpc/src/compiler/java_generator.cc",
            "grpc/src/compiler/python_generator.cc",
            "grpc/src/compiler/swift_generator.cc",
            "grpc/src/compiler/ts_generator.cc",
        ],
    } | _TEST_FILES,
)

prebuilt_cxx_library(
    name = "headers",
    header_only = True,
    header_dirs = [":source[include]"],
    visibility = ["PUBLIC"],
)

prebuilt_cxx_library(
    name = "implementation",
    header_only = True,
    header_dirs = [":source[src]"],
)

cxx_library(
    name = "flatbuffers",
    srcs = [":source[library]"],
    deps = [":implementation"],
    exported_deps = [":headers"],
    visibility = ["PUBLIC"],
)

prebuilt_cxx_library(
    name = "grpc_headers",
    header_only = True,
    header_dirs = [":source[grpc]"],
)

cxx_binary(
    name = "flatc",
    srcs = [":source[compiler]"],
    deps = [":flatbuffers", ":implementation", ":grpc_headers"],
    visibility = ["PUBLIC"],
)
