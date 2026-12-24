# 4. Snapshots go through libghostty-vt once, as VT

**Choice.** libghostty-vt decodes a snapshot and writes it out as VT, which Blood's `vt` then reads. All C calls
are in `rex.native`, bound directly, with no C shim and no `std.Unsafe`.

**Alternatives.** Decode the format in Blood; keep libghostty-vt as the emulator and draw from its render
state; use only `com.superlogical.terminal.format`; a C shim.

**Strongest objection.** The export loses things: the inactive screen, cursor shape, colours a program set, an
open synchronized update, and images.

**Why.** Blood's `ui.terminal` draws Blood's `vt`, with selection, search and links that would have to be
written again for another emulator. The losses are few and known, so `rex.native` writes them itself; a
property test checks that a restored terminal restores to the same thing again. It reads images from the
snapshot's own records, because taking them from the library would need pointers into it; those records are of
version 1, so check them when the library changes. The buffer variants of the C functions need no pointers on
our side, which is why no shim is needed, and `nix/native-abi.c` compares our numbers with the C headers.
