// Fork builds check and notify by default. Automatic installation requires an explicitly enabled build.
#pragma once

#ifndef BUFFRX_AUTO_UPDATE
#define BUFFRX_AUTO_UPDATE 0
#endif

namespace bx {

inline constexpr bool kAutoUpdate = BUFFRX_AUTO_UPDATE != 0;

}  // namespace bx
