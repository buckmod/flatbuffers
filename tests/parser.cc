#include <flatbuffers/idl.h>
#include <string>
#include <vector>

int main() {
    flatbuffers::Parser parser;
    parser.opts.strict_json = true;
    if (!parser.Parse("table Message { value:int; } root_type Message;")) return 1;
    if (!parser.ParseJson(R"({"value":42})")) return 2;

    const auto bytes = [&] {
        const auto* start = parser.builder_.GetBufferPointer();
        return std::vector(start, start + parser.builder_.GetSize());
    };
    const auto original = bytes();
    std::string json;
    if (flatbuffers::GenText(parser, original.data(), &json)) return 3;
    if (!parser.ParseJson(json.c_str())) return 4;
    return original != bytes();
}
