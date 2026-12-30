module;
#include "message_generated.h"

export module wire;

export int round_trip(int x, int y) {
    flatbuffers::FlatBufferBuilder builder;
    const sample::Point point(x, y);
    sample::FinishMessageBuffer(builder, sample::CreateMessage(builder, &point));
    flatbuffers::Verifier verifier(builder.GetBufferPointer(), builder.GetSize());
    if (!sample::VerifyMessageBuffer(verifier)) return -1;
    const auto* p = sample::GetMessage(builder.GetBufferPointer())->position();
    return p->x() + p->y();
}
