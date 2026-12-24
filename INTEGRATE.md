# What the app has to know about pictures

A pane's pictures now come back in `Restored.vt`, so nothing has to be called for that. No signature that other packages use has changed.

## One line in `rex/screen/screen.blood`

A program that sends a picture without saying how many cells it takes leaves that to the terminal. The server counts with the cell size that the last window told it, in whole pixels, and `pkg/ui` counts with this window's own. Text after such a picture is then a few columns or rows off until the pane is attached again. `Screen.resize` has the server's size, so it can hand it on, after the tick that counts anew and before the early return:

```blood
    s.pane.tick(now + RESIZE_SETTLED, mut actions)
    count_with_server_cells(mut s.pane, size)
    if s.pane.term.size() == before { return }
```

`count_with_server_cells` is in `rex/screen/images.blood`. It does nothing for a size without cells, such as the one after a restore. With the line, a window that was open while two such pictures were drawn and one that was opened afterwards looked the same to the last pixel. Without it, the text beside the first picture was 3 columns apart.

## `terminal.images = false`

Turning it off frees the pictures that are there and draws no new ones. New ones are still received and leave their room free, because the server leaves it free too and the text would be on other rows otherwise. `docs/config.md` could say: "Shows images that programs draw. Without it their room stays empty."

## For `docs/architecture.md`

After the line on the way from a ticket to the live stream:

> libghostty-vt writes a terminal as text without its pictures, so `rex.native` reads those from the records of the snapshot (`pictures.blood`) and writes them between the lines of the text. The records are those of snapshot version 1; check them when the library changes. `rex/native/agreement_tests.blood` and `pictures_tests.blood` compare Ghostty and `vt` over random programs.

## Limits and what is left out

- A pane brings back up to 256 pictures with 48 MiB of pixels, the newest first, and 2048 places on each screen, the lowest first. The constants are at the top of `pictures.blood`.
- A picture that a program is still sending in pieces when the pane is attached is missing until it is sent again.
- `vt` has one set of picture IDs where Ghostty has one for each screen. If a program uses the same ID on both, the picture on the alternate screen stays.
- A picture that has a number and an ID above 256 loses the number.
- In the scrollback, a wrapped line that was erased in part can come back with a blank row less.
- The formatter of libghostty-vt itself misplaces wrapped text inside left and right margins (`CSI ? 69 h`).
