# Sources of rex.look

Parts of this package are adapted from the projects below. All three use the MIT licence, whose text follows.

## Rex Rune

Copyright (c) 2026 shuv

- `catalog.blood`, `PRESETS`: the 50 window themes and their terminal colours, from `src/chrome_theme/catalog.rs`.
  Rex Rune took part of these from the theme catalogue of Rex for macOS.
- `theme.blood`: making a window's colours from a terminal's, from `src/chrome_theme/derive.rs`.
- `color.blood`: OKLab, contrast and the ways a colour is moved until it reads, from `src/color.rs`. Rex Rune adapted
  its OKLab transforms from Reeper.
- `host_colors.blood`: host colours, from `src/color.rs`.
- `palette.blood` and `surfaces.blood`: tints, surfaces and contrast floors, from `src/app/theme.rs`.
- `metrics.blood`: sizes, from `src/app`.

## Blood

Copyright (c) 2026 Anomaly

- `catalog.blood`, `SCHEMES`: 33 terminal themes from `apps/bterm/themes.blood`, and Blood Dark and Blood Light from
  `pkg/ui/terminal/theme.blood`. Their selection colours are mixed with the background here, because rex-blood draws an
  opaque selection. Search and link colours are left out.

## Ghostty

Copyright (c) 2024 Mitchell Hashimoto, Ghostty contributors

- `catalog.blood`: the 16 terminal colours of Midnight, from `src/terminal/color.zig`. Rex Rune's Midnight has none of
  its own.

## MIT licence

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
