"""Build the upstream C++ suites with the flatc from the same release."""

_SCHEMAS = """set -eu
mkdir -p "$OUT/tests"
cp -RL "$(location :source)/tests/." "$OUT/tests/"
chmod -R u+w "$OUT/tests"
generate() {
    dir="$OUT/tests/$1"
    shift
    "$(exe :flatc)" --cpp --gen-compare --gen-mutable --gen-object-api --reflect-names -o "$dir" "$@"
}
t="$OUT/tests"
generate . "$t/alignment_test.fbs" "$t/native_inline_table_test.fbs" "$t/native_type_test.fbs" "$t/cross_namespace_pack_test.fbs"
generate . --filename-suffix .fbs "$t/default_vectors_strings_test.fbs"
generate . --scoped-enums "$t/arrays_test.fbs" "$t/union_underlying_type_test.fbs"
generate key_field "$t/key_field/key_field_sample.fbs"
generate 64bit --bfbs-gen-embed "$t/64bit/test_64bit.fbs"
generate 64bit/evolution "$t/64bit/evolution/v1.fbs" "$t/64bit/evolution/v2.fbs"
"""

def upstream_tests():
    # Quoted includes resolve beside the test sources first. Generate into a
    # private copy so the compiler uses the regenerated headers in those paths.
    native.genrule(
        name = "fixtures",
        cmd = _SCHEMAS,
        outs = {
            "tests": ["tests"],
            "suite": [
                "tests/64bit/offset64_test.cpp",
                "tests/alignment_test.cpp",
                "tests/default_vectors_strings_test.cpp",
                "tests/evolution_test.cpp",
                "tests/flexbuffers_test.cpp",
                "tests/fuzz_test.cpp",
                "tests/json_test.cpp",
                "tests/key_field_test.cpp",
                "tests/monster_test.cpp",
                "tests/native_type_test_impl.cpp",
                "tests/optional_scalars_test.cpp",
                "tests/parser_test.cpp",
                "tests/proto_test.cpp",
                "tests/reflection_test.cpp",
                "tests/test.cpp",
                "tests/test_assert.cpp",
                "tests/test_builder.cpp",
                "tests/util_test.cpp",
                "tests/vector_table_naked_ptr_test.cpp",
            ],
            "cpp17": ["tests/cpp17/test_cpp17.cpp", "tests/test_assert.cpp"],
        },
    )
    native.prebuilt_cxx_library(
        name = "test_headers",
        header_only = True,
        header_dirs = [":fixtures", ":fixtures[tests]", ":source"],
    )
    native.cxx_test(
        name = "flattests",
        srcs = [":fixtures[suite]", ":source[test_support]"],
        deps = [":flatbuffers", ":implementation", ":test_headers"],
        args = ["--test_path", "$(location :fixtures[tests])/"],
    )
    native.cxx_test(
        name = "flattests_cpp17",
        srcs = [":fixtures[cpp17]"],
        deps = [":flatbuffers", ":implementation", ":test_headers"],
    )
    return {"test_support": ["src/code_generators.cpp", "src/idl_gen_fbs.cpp"]}
