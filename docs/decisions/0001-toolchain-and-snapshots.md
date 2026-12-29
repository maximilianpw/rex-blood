# 1. Toolchain and snapshot decoding

**Choice.** Build Blood 0.0.26 from source with the recipe that nixpkgs had, on a pinned nixpkgs, and decode pane snapshots with libghostty-vt 1.1.0, built with nixpkgs' recipe for 1.0.2.

**Alternatives.** Rex's `terminal.format` export instead of snapshots.

**Strongest objection.** The snapshot format is versioned separately from the library, so a Rex update
can send one that this version rejects.

**Why.** A snapshot taken from a Rex 1.0.1 test server decodes with 1.0.2, and the decoder stops
exactly at the snapshot's FINISH record. The export can repeat output that arrives while attaching,
so it stays the fallback for a rejected snapshot, not the main path. 1.1.0 decodes the same format. 1.0.2 went
past the end of its memory when a host sent a link with a very long address, and it could lose the emoji of a family.
