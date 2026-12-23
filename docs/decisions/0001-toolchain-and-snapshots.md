# 1. Toolchain and snapshot decoding

**Choice.** Pin Blood 0.0.19 through nixpkgs' own recipe, on a pinned nixpkgs, and decode pane
snapshots with nixpkgs' libghostty-vt 1.0.2.

**Alternatives.** Blood 0.0.20 through blood.nix; Rex's `terminal.format` export instead of
snapshots.

**Strongest objection.** The snapshot format is versioned separately from the library, so a Rex update
can send one that 1.0.2 rejects.

**Why.** A snapshot taken from a Rex 1.0.1 test server decodes with 1.0.2, and the decoder stops
exactly at the snapshot's FINISH record. The export can repeat output that arrives while attaching,
so it stays the fallback for a rejected snapshot, not the main path.
