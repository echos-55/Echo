#pragma once

namespace app::trace_session
{
#if defined(ECHO_SHOT_TRACE_ENABLED) && ECHO_SHOT_TRACE_ENABLED
void initialize();
void shutdown() noexcept;
#else
inline void initialize() {}
inline void shutdown() noexcept {}
#endif
}
