# Third-party notices

rex-blood is under the MIT licence in [LICENSE](LICENSE). It also contains work by others. An installed
copy has all the licence texts named here in `share/licenses/rex-blood`.

rex-blood is unofficial. Rex belongs to its owners, who have no part in this project.

## Adapted in this repository

- `rex/look`: themes, colours and sizes from Rex Rune (MIT, © 2026 shuv), Blood's bterm (MIT, © 2026
  Anomaly) and Ghostty (MIT, © 2024 Mitchell Hashimoto, Ghostty contributors).
  [rex/look/NOTICE.md](rex/look/NOTICE.md) says what came from where and has the licence text.
- [rex/keys/recorded_keymap_tests.blood](rex/keys/recorded_keymap_tests.blood): a keymap that Rex Rune (MIT, © 2026
  shuv) recorded from a Rex server. The licence text is the same.
- The logo, in `nix/rex-blood.svg`: drawn for this project after Rexie, the mascot of Rex. Rexie belongs to
  Superlogical, and our MIT licence gives no rights to it.

## Compiled into the program

- Blood's standard library and packages (MIT, © 2026 Anomaly), with the works listed in Blood's own
  `THIRD-PARTY-NOTICES.md` and `UNICODE-LICENSE.txt`. They come from <https://github.com/anomalyco/blood>, and
  this repository has only the lines around our changes, in `patches/`.
- C code for Wayland protocols, which `wayland-scanner` makes during the build from
  <https://gitlab.freedesktop.org/wayland/wayland-protocols> (MIT). Each file begins with its authors and the
  licence.

## Installed with it

Two fonts under the SIL Open Font License 1.1, unchanged and from their own releases:

- Inter (© 2016 The Inter Project Authors, <https://github.com/rsms/inter>), for the window.
- Maple Mono NF (© 2022 The Maple Mono Project Authors, <https://github.com/subframe7536/maple-font>), for
  terminals. It contains the icons of Nerd Fonts (<https://github.com/ryanoasis/nerd-fonts>).

Five sounds of the freedesktop sound theme 0.8 (<https://www.freedesktop.org/wiki/Specifications/sound-theme-spec/>),
unchanged. Its `CREDITS` file is installed too:

- `bell` and `complete` (© Dr. Richard Boulanger et al, CC BY 3.0).
- `dialog-information`, `dialog-warning` and `message` (© Ivica Bukvic, CC BY-SA).

## Loaded when it starts

libghostty-vt, Lua, wgpu-native, wayland, libxcb, libxkbcommon, HarfBuzz, Fontconfig, FreeType, D-Bus and the
Vulkan loader are separate libraries. No part of them is in this repository or in the program, and each
comes with its own licence. That of Lua 5.1 (MIT, © 1994-2012 Lua.org, PUC-Rio) is installed with rex-blood, because
nixpkgs' library comes without it.
