# 6. The desktop bus is spoken in Blood

**Choice.** `rex.desktop` has a small D-Bus client of its own: it reads the light or dark setting from the
desktop portal, follows its changes, and sends notifications that can be clicked.

**Alternatives.** Bind libdbus or sd-bus; run `notify-send` and `gdbus` as programs.

**Strongest objection.** It is a parser for untrusted input that a tested library already has.

**Why.** Both libraries call back into the program that uses them, which would have needed `std.Unsafe` and a
C shim. The two programs can't report a click with the token that lets a window come forward on Wayland. Only
a handful of message types are needed, they are tested with random streams cut at any byte, and Blood checks
every bound. Nobody but the person's own session bus is ever at the other end.
