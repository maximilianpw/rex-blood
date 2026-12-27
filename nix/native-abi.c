// Blood trusts what rex/native says about C, so this compares it with the headers. nix/checks.nix makes a
// macro REX_NAME of every `const NAME: i32` there, `priv` or not.
#include <fcntl.h>
#include <ghostty/vt.h>
#include <lauxlib.h>
#include <lua.h>
#include <lualib.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/socket.h>
#include <termios.h>
#include "ui_host_abi_gen.h"

#define SAME(ours, theirs) _Static_assert((ours) == (int)(theirs), #ours " isn't " #theirs)

SAME(REX_OUT_OF_SPACE, GHOSTTY_OUT_OF_SPACE);
SAME(REX_NO_VALUE, GHOSTTY_NO_VALUE);
SAME(REX_DECODER_RETAIN_CONTINUATION, GHOSTTY_SNAPSHOT_DECODER_OPT_RETAIN_CONTINUATION);
SAME(REX_DECODER_COMPRESS_HISTORY, GHOSTTY_SNAPSHOT_DECODER_OPT_COMPRESS_HISTORY);
SAME(REX_DECODER_IMAGE_BYTES, GHOSTTY_SNAPSHOT_DECODER_OPT_KITTY_IMAGE_STORAGE_LIMIT);
SAME(REX_DECODER_GET_RETAIN_CONTINUATION, GHOSTTY_SNAPSHOT_DECODER_DATA_RETAIN_CONTINUATION);
SAME(REX_DECODER_GET_COMPRESS_HISTORY, GHOSTTY_SNAPSHOT_DECODER_DATA_COMPRESS_HISTORY);
SAME(REX_DECODER_GET_IMAGE_BYTES, GHOSTTY_SNAPSHOT_DECODER_DATA_KITTY_IMAGE_STORAGE_LIMIT);
SAME(REX_TERMINAL_COLS, GHOSTTY_TERMINAL_DATA_COLS);
SAME(REX_TERMINAL_ROWS, GHOSTTY_TERMINAL_DATA_ROWS);
SAME(REX_TERMINAL_CURSOR_X, GHOSTTY_TERMINAL_DATA_CURSOR_X);
SAME(REX_TERMINAL_CURSOR_Y, GHOSTTY_TERMINAL_DATA_CURSOR_Y);
SAME(REX_TERMINAL_CURSOR_ROW, GHOSTTY_TERMINAL_DATA_CURSOR_Y);
SAME(REX_TERMINAL_ACTIVE_SCREEN, GHOSTTY_TERMINAL_DATA_ACTIVE_SCREEN);
SAME(REX_TERMINAL_TOTAL_ROWS, GHOSTTY_TERMINAL_DATA_TOTAL_ROWS);
SAME(REX_TERMINAL_FOREGROUND, GHOSTTY_TERMINAL_DATA_COLOR_FOREGROUND);
SAME(REX_TERMINAL_BACKGROUND, GHOSTTY_TERMINAL_DATA_COLOR_BACKGROUND);
SAME(REX_TERMINAL_CURSOR, GHOSTTY_TERMINAL_DATA_COLOR_CURSOR);
SAME(REX_TERMINAL_PALETTE, GHOSTTY_TERMINAL_DATA_COLOR_PALETTE);
SAME(REX_TERMINAL_FOREGROUND_DEFAULT, GHOSTTY_TERMINAL_DATA_COLOR_FOREGROUND_DEFAULT);
SAME(REX_TERMINAL_BACKGROUND_DEFAULT, GHOSTTY_TERMINAL_DATA_COLOR_BACKGROUND_DEFAULT);
SAME(REX_TERMINAL_CURSOR_DEFAULT, GHOSTTY_TERMINAL_DATA_COLOR_CURSOR_DEFAULT);
SAME(REX_TERMINAL_PALETTE_DEFAULT, GHOSTTY_TERMINAL_DATA_COLOR_PALETTE_DEFAULT);
SAME(REX_TERMINAL_GET_MODE, GHOSTTY_TERMINAL_DATA_MODE);
SAME(REX_TERMINAL_SET_MODE, GHOSTTY_TERMINAL_OPT_MODE);
SAME(REX_PICTURE_ROOM, GHOSTTY_TERMINAL_OPT_KITTY_IMAGE_STORAGE_LIMIT);
SAME(REX_SCROLLBACK_MAX_BYTES, GHOSTTY_TERMINAL_OPT_SCROLLBACK_MAX_BYTES);
SAME(REX_CONTINUATION_MAX_BYTES, GHOSTTY_TERMINAL_OPT_CONTINUATION_MAX_BYTES);
SAME(REX_FORMATTER_EMIT, GHOSTTY_FORMATTER_OPT_EMIT);
SAME(REX_FORMATTER_UNWRAP, GHOSTTY_FORMATTER_OPT_UNWRAP);
SAME(REX_FORMATTER_TRIM, GHOSTTY_FORMATTER_OPT_TRIM);
SAME(REX_FORMATTER_SELECTION, GHOSTTY_FORMATTER_OPT_SELECTION);
SAME(REX_FORMATTER_EXTRAS, GHOSTTY_FORMATTER_OPT_EXTRAS);
SAME(REX_EMIT_VT, GHOSTTY_FORMATTER_FORMAT_VT);
SAME(REX_EXTRAS_WHOLE, GHOSTTY_FORMATTER_EXTRAS_ALL & ~GHOSTTY_FORMATTER_EXTRA_PALETTE & ~GHOSTTY_FORMATTER_EXTRA_PWD);
SAME(REX_EXTRAS_SCREEN,
    GHOSTTY_FORMATTER_EXTRA_CURSOR | GHOSTTY_FORMATTER_EXTRA_STYLE | GHOSTTY_FORMATTER_EXTRA_HYPERLINK
        | GHOSTTY_FORMATTER_EXTRA_PROTECTION | GHOSTTY_FORMATTER_EXTRA_KITTY_KEYBOARD | GHOSTTY_FORMATTER_EXTRA_CHARSETS);
SAME(REX_EXTRAS_BEFORE_TEXT, GHOSTTY_FORMATTER_EXTRA_MODES | GHOSTTY_FORMATTER_EXTRA_TABSTOPS);
SAME(REX_POINT_SCREEN, GHOSTTY_POINT_TAG_SCREEN);
SAME(REX_ROW_WRAPS, GHOSTTY_ROW_DATA_WRAP);
SAME(REX_ROW_CONTINUES, GHOSTTY_ROW_DATA_WRAP_CONTINUATION);
SAME(REX_ROW_PROMPT, GHOSTTY_ROW_DATA_SEMANTIC_PROMPT);
SAME(REX_PROMPT_STARTS, GHOSTTY_ROW_SEMANTIC_PROMPT);
SAME(REX_RENDER_CURSOR_STYLE, GHOSTTY_RENDER_STATE_DATA_CURSOR_VISUAL_STYLE);
SAME(REX_RENDER_CURSOR_BLINKING, GHOSTTY_RENDER_STATE_DATA_CURSOR_BLINKING);
#ifdef __APPLE__
SAME(REX_MAC_TCOFLUSH, TCOFLUSH);
SAME(REX_SO_LINGER, SO_LINGER);
SAME(REX_F_GETPATH, F_GETPATH);
SAME(REX_RLIMIT_NOFILE, RLIMIT_NOFILE);
#else
SAME(REX_TCOFLUSH, TCOFLUSH);
#endif
// Each system leaves out what only the other has.
#if REX_TCOFLUSH && REX_MAC_TCOFLUSH && REX_SO_LINGER && REX_F_GETPATH && REX_RLIMIT_NOFILE
#endif

_Static_assert(sizeof(GhosttyPoint) == 24 && offsetof(GhosttyPoint, value) == 8, "GridPoint");
_Static_assert(sizeof(GhosttyGridRef) == 16 && offsetof(GhosttyGridRef, x) == 8 && offsetof(GhosttyGridRef, y) == 10, "GridRef");
_Static_assert(sizeof(GhosttySelection) == 40 && offsetof(GhosttySelection, end) == 16
    && offsetof(GhosttySelection, rectangle) == 32, "Selection");
_Static_assert(sizeof(GhosttyTerminalModeConfig) == 4 && offsetof(GhosttyTerminalModeConfig, value) == 2, "ModeConfig");
_Static_assert(sizeof(GhosttyColorRgb) == 3 && sizeof(size_t) == 8 && sizeof(GhosttyRow) == 8, "sizes");
_Static_assert(LUA_VERSION_NUM == 501, "rex/native/lua_prelude.blood is written for Lua 5.1");

// The functions that rex/native/wake.blood and lua.blood declare. The compiler refuses one that a header declares
// otherwise. There, a pointer is a `u64`, and a `[u8]` is an address and a length.
uint64_t blood_ui_post_event(uint64_t host, uint64_t kind, uint64_t mods, int64_t a, int64_t b);
lua_State *lua_newstate(lua_Alloc alloc, void *used);
void *rex_lua_alloc(void *used, void *at, size_t had, size_t wanted);
_Static_assert(__builtin_types_compatible_p(lua_Alloc, __typeof__(&rex_lua_alloc)), "rex_lua_alloc");
void luaL_openlibs(lua_State *lua);
int luaL_loadbuffer(lua_State *lua, const char *code, size_t len, const char *name);
void lua_pushlstring(lua_State *lua, const char *text, size_t len);
int lua_pcall(lua_State *lua, int arguments, int results, int handler);
const char *lua_tolstring(lua_State *lua, int index, size_t *len);
void lua_close(lua_State *lua);
// A macro on a Mac
#undef memcpy
void *memcpy(void *into, const void *from, size_t count);
void *calloc(size_t count, size_t size);
void *realloc(void *at, size_t size);
void free(void *at);
