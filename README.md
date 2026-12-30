# FlatBuffers for Buckmod

Use [FlatBuffers v26.12.11](https://github.com/google/flatbuffers/releases/tag/v26.12.11)
from a Buck2 project. Buckmod distributes the build rules. Buck2 fetches the
pinned upstream archive and verifies its SHA-256 before building the requested
targets.

```sh
./buckmod add buckmod/flatbuffers@26.12.11.1 --yes
./buck2 mod check
```

| Target | Use |
| --- | --- |
| `flatbuffers//:headers` | Build and read buffers with generated C++ headers. |
| `flatbuffers//:flatbuffers` | Parse schemas and JSON at runtime, generate text or use reflection. The library exports the headers and supports static and shared linking. |
| `flatbuffers//:flatc` | Compile schemas with the matching upstream compiler. |

## Generate C++ headers

Use `$(exe flatbuffers//:flatc)` so Buck2 builds the compiler for the execution
platform. List each input schema, including imports, in `srcs`. Pass each schema
that needs a generated header to `flatc`.

```python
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
```

Add `:generated` to the consuming target's `deps` and include
`"message_generated.h"`. The [example](tests/consumer.BUCK) uses this header in
the global module fragment of [wire.cppm](tests/wire.cppm). It also shows how
to link the parser when an application reads schemas at runtime.

## Test the package

Install DotSlash, Copier, and the Linux C++ toolchains used in
[CI](.github/workflows/test.yml). The package tests use Clang with libc++ and
GCC with libstdc++. Consumer projects supply their own toolchains.

```sh
tests/upstream.sh clang
tests/upstream.sh gcc
tests/consumer.sh clang
tests/consumer.sh gcc
```

The upstream tests run `flattests` and `flattests_cpp17`. Their fixtures follow
the schema generation steps in
[upstream CMake](https://github.com/google/flatbuffers/blob/v26.12.11/CMakeLists.txt).
Buck2 registers these suites only when this repository is the root project.

The consumer tests create a Starter project, add this checkout as a local
dependency, check the public targets, and run the generated C++ and parser
examples. Set `JOBS` to limit build concurrency.
