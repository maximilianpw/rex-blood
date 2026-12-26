# 4. Snapshots go through libghostty-vt once, as VT

**Choice.** libghostty-vt decodes a snapshot and writes it out as VT, which Blood's `vt` then reads. All C calls
are in `rex.native`, bound directly, with no C shim and no `std.Unsafe`.

**Alternatives.** Decode the format in Blood; keep libghostty-vt as the emulator and draw from its render
state; use only `com.superlogical.terminal.format`; a C shim.

**Strongest objection.** Two emulators can disagree about where the cursor is, and then text lands in the wrong
place. The export also loses things: the inactive screen, cursor shape, colours a program set, an open synchronized
update, and images.

**Why.** Blood's `ui.terminal` draws Blood's `vt`. libghostty-vt 1.1.0 has selection, search and a render state
too, but drawing from them would mean a terminal view of our own. It would not be faster: `vt` reads plain text at
about 1,800 MB/s and libghostty-vt at 1,500, and coloured text, Unicode and full-screen redraws at 580 to 700 MB/s
against 220 to 420.

The two disagreed in 1 of 350 random inputs, mostly in rare sequences, but also after a tab at the end of a full
line. Two patches of `pkg/vt` end that, and `rex/native/agreement_tests.blood` compares the text and the cursor of
both, also after a resize. It doesn't compare colours, and reverse wraparound (mode 45) is missing in `vt`.

The losses of the export are few and known, so `rex.native` writes them itself; a property test checks that a
restored terminal restores to the same thing again. It reads images from the snapshot's own records, because taking
them from the library would need pointers into it; those records are of version 1, so check them when the library
changes. The buffer variants of the C functions need no pointers on our side, which is why no shim is needed, and
`nix/native-abi.c` compares our numbers with the C headers.
