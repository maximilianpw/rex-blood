# What the terminal view needs from the other packages

Everything in `rex/screen`, `rex/model/focus.blood` and `rex/app/input.blood` works without this. Each part below is a diff against this branch. All of them were applied together, in this order. `blood check`, `blood lint rex` and the whole suite passed (756 tests), and each part was tried in a window on a server of its own. Save a block to a file and use `git apply`, or `patch -p1` for the one in `pkg/`.

1. Shapes keep their exact colours (`patches/`). Do this one first: `improve_contrast` is on by default, and without it box drawing and Powerline shapes in faint colours change too.
2. Two settings (`rex/config`, `rex/panels`, `rex/app`, `docs`).
3. Programs hear about the focus (`rex/client`, `rex/app/app.blood`).
4. Copy mode lets no sent keys through (`rex/keys`).
5. A screen knows its space (`rex/app/picture.blood`).

## 1. Shapes keep their exact colours

`PaneState.min_contrast` changes every foreground, also of shapes that have to join the background of the next cell. Ghostty leaves those out. A new file `patches/13-shapes-keep-colors.patch`, with this text above the diff:

> Terminal: min_contrast changes text only. Box drawing, block elements, braille, legacy computing and Powerline shapes keep the exact colour that the program gave them, because they join the background of a neighbouring cell.

```diff
diff -ru a/pkg/ui/terminal/render.blood b/pkg/ui/terminal/render.blood
--- a/pkg/ui/terminal/render.blood
+++ b/pkg/ui/terminal/render.blood
@@ -133,6 +133,13 @@
     (fg3, bg1)
 }
 
+/// Shapes that programs join to the background of a neighbouring cell, so they keep the exact colour
+/// whatever `min_contrast` asks of text: legacy computing and the Powerline range. The ones in
+/// `is_cell_art` are drawn elsewhere, by the same rule.
+priv fn rn_is_shape(cp: u32) -> bool {
+    (cp >= 0xe0b0u32 && cp <= 0xe0d7u32) || (cp >= 0x1fb00u32 && cp <= 0x1fbffu32) || (cp >= 0x1cc00u32 && cp <= 0x1cebfu32)
+}
+
 priv fn rn_underline_style(u: vt.Underline) -> UnderlineStyle {
     match u {
         .None => UnderlineStyle.None,
@@ -984,6 +991,7 @@
     line_size: vt.LineSize,
     font: ui.Font,
     fg: Srgb,
+    shape_fg: Srgb,
     is_dim: bool,
     method: ui.tokens.WidthMethod,
     unmerged_ri: [u64],
@@ -1019,7 +1027,8 @@
             if state.color_emoji_icons && rn_is_color_emoji(glyph) {
                 deferred.push(RnDeferredChild.Emoji { x, span_w: step.to_f32() * step_cw, cluster: move glyph, is_dim })
             } else {
-                let ink: Srgb = rn_effective_cell_ink(cur_col, step, fg, block_cursor_col, cursor_text, sel_span, state.selection_fg_override)
+                let own: Srgb = if rn_is_shape(cp) { shape_fg } else { fg }
+                let ink: Srgb = rn_effective_cell_ink(cur_col, step, own, block_cursor_col, cursor_text, sel_span, state.selection_fg_override)
                 rn_emit_text_at(mut v, x, step.to_f32() * step_cw + step_cw * 4.0, text_h, slide_y, glyph, font, ink)
             }
             cur_col += step
@@ -1387,7 +1396,8 @@
                 let run_w: f32 = span_cols.to_f32() * step_cw
 
                 if run.pinned {
-                    rn_collect_pinned_cell_art(mut v, run, row_idx, vis_cols, step_cw, ch, fg, method, unmerged_ri, wide_pua, state.media, mut vec_prims)
+                    let (shape_fg, _) = rn_resolve_run_colors(state.snap_palette, 1.0, run.style, base_fg, base_bg)
+                    rn_collect_pinned_cell_art(mut v, run, row_idx, vis_cols, step_cw, ch, shape_fg, method, unmerged_ri, wide_pua, state.media, mut vec_prims)
                 }
                 let skip_deco: bool = run.pinned && state.media.virtual_runs.len() > 0u64 && rn_run_is_all_placeholder(state.media, row_idx, run.start_col, r_end)
                 if !skip_deco {
@@ -1435,6 +1445,7 @@
                 let (fg, _) = rn_resolve_run_colors(state.snap_palette, state.min_contrast, run.style, base_fg, base_bg)
                 let font: ui.Font = rn_font_for_style(state, run.style, row_font_pt)
                 if run.pinned {
+                    let (shape_fg, _) = rn_resolve_run_colors(state.snap_palette, 1.0, run.style, base_fg, base_bg)
                     rn_emit_pinned_run(
                         mut v,
                         mut deferred,
@@ -1452,6 +1463,7 @@
                         line_size,
                         font,
                         fg,
+                        shape_fg,
                         run.style.has_attr(vt.ATTR_DIM),
                         method,
                         unmerged_ri,
diff -ru a/pkg/ui/terminal/render_tests.blood b/pkg/ui/terminal/render_tests.blood
--- a/pkg/ui/terminal/render_tests.blood
+++ b/pkg/ui/terminal/render_tests.blood
@@ -641,3 +641,22 @@
     assert sh2.core.fb.runs.len() >= 2u64
     w2.close()
 }
+
+test "min_contrast moves text and leaves box drawing and Powerline shapes in the program's exact colour" {
+    let s: PaneState = PaneState.new(3u64, 20u64, .Light)
+    s.min_contrast = 4.5
+    rnt_feed(mut s, "\x1b[?25l\x1b[38;2;255;255;0mé─\u{e0b0}\u{e0bc}")
+    let w: ui.Scene<u8> = ui.Scene.open<u8>(128u64, 300.0, 120.0)
+    w.prefer(.Instant)
+    let sh: ui.Window = ui.Window.headless(.Light)
+    let app: RntApp = RntApp { pane: move s }
+    let _ = w.step_with(app, mut sh, ui.OutlineText { advance: 8.4 }, rnt_app_draw)
+    assert sh.core.fb.runs.len() == 2u64
+    assert sh.core.fb.runs[0u64].rgba[0u64] < 200u8
+    assert sh.core.fb.runs[1u64].rgba == [255u8, 255u8, 0u8, 255u8]
+    assert sh.core.fb.quads.any({ q =>
+        let fill = std.simd.f16x4.to_array(q.fill)
+        fill[0].to_f32() == 1.0 && fill[1].to_f32() == 1.0 && fill[2].to_f32() == 0.0 && fill[3].to_f32() == 1.0
+    })
+    w.close()
+}
```

## 2. Two settings

| Setting | Default | Official name |
|---|---|---|
| `appearance.improve_contrast` | `true` | Improve text contrast |
| `panes.fill_padding` | `true` | Fill with program colors (its "Automatic") |

`rex.screen.Look` has a field for each, with `true` as default, so nothing breaks before this is done. `App.reconfigure` has to ask for `.Refont` when one of them changes, because that is what dresses the terminals again.

The official client gives no number for the contrast and Rex Rune has no such feature. `rex.screen` uses 3, which is what Ghostty's guide recommends for text that is hard to read.

```diff
diff --git a/docs/config.md b/docs/config.md
--- a/docs/config.md
+++ b/docs/config.md
@@ -61,6 +61,7 @@ Every setting can be written under its table or in one line: `[font]` and then `
 | `appearance.light_theme` | `"merino-light"` | text in quotes that isn't empty | The theme in light mode. |
 | `appearance.terminal_theme` | `"follow_window"` | "follow_window", "follow_server" or a theme's name | Terminals look like the window, keep the server's colours, or have a theme of their own. |
 | `appearance.background_opacity` | `1.0` | a number from 0 to 1 | 1 is opaque. |
+| `appearance.improve_contrast` | `true` | true or false | Moves text that can hardly be read away from its background. |
 
 ### Sidebar
 
@@ -86,6 +87,7 @@ Every setting can be written under its table or in one line: `[font]` and then `
 | `panes.headers` | `"auto"` | "auto", "always" or "hidden" | `auto` shows a header on comfortable panes and none on compact ones. |
 | `panes.padding` | `8.0` | a number from 0 to 32 | Space around the terminal, in pixels. |
 | `panes.padding_vertical` | none | a number from 0 to 32 | Space above and below, when it differs from `panes.padding`. |
+| `panes.fill_padding` | `true` | true or false | Gives the padding the background that a program gave the cells next to it. |
 | `panes.fade_inactive` | `true` | true or false | Dims the terminals that don't have the keyboard. |
 | `panes.fade_inactive_headers` | `true` | true or false | Dims their headers. |
 | `panes.fade_headers_in_inactive_window` | `true` | true or false | Dims every header while another window is in front. |
diff --git a/docs/examples/config.toml b/docs/examples/config.toml
--- a/docs/examples/config.toml
+++ b/docs/examples/config.toml
@@ -18,6 +18,7 @@ dark_theme = "catppuccin-mocha"
 light_theme = "merino-light"
 terminal_theme = "follow_window"
 background_opacity = 1.0
+improve_contrast = true
 
 [sidebar]
 open = true
@@ -35,6 +36,7 @@ headers = "auto"
 padding = 8
 # The same as padding.
 # padding_vertical = 8
+fill_padding = true
 fade_inactive = true
 fade_inactive_headers = true
 fade_headers_in_inactive_window = true
diff --git a/rex/app/app.blood b/rex/app/app.blood
--- a/rex/app/app.blood
+++ b/rex/app/app.blood
@@ -250,7 +250,8 @@ fn App.reconfigure(mut a: App, now: u64) needs { rex.link.Rex, rex.desktop.Deskt
     a.retheme(now)
     if before.font != a.config.font || before.panes.padding != a.config.panes.padding
         || before.panes.padding_vertical != a.config.panes.padding_vertical || before.terminal != a.config.terminal
-        || before.clipboard != a.config.clipboard
+        || before.clipboard != a.config.clipboard || before.panes.fill_padding != a.config.panes.fill_padding
+        || before.appearance.improve_contrast != a.config.appearance.improve_contrast
     { a.errands.push(.Refont) }
     a.restage(now)
     a.carry_out(move effects, now)
diff --git a/rex/app/window.blood b/rex/app/window.blood
--- a/rex/app/window.blood
+++ b/rex/app/window.blood
@@ -59,6 +59,8 @@ pub fn Window.look(mut w: Window, font: rex.config.Font, config: rex.config.Conf
         theme: theme.clone()
         settings: config.terminal
         copy_on_select: config.clipboard.copy_on_select
+        improve_contrast: config.appearance.improve_contrast
+        fill_padding: config.panes.fill_padding
     }
     (look, fonts.missing)
 }
diff --git a/rex/config/config.blood b/rex/config/config.blood
--- a/rex/config/config.blood
+++ b/rex/config/config.blood
@@ -56,6 +56,7 @@ pub struct Appearance {
     pub terminal_theme: TerminalTheme = .FollowWindow
     /// 1 is opaque.
     pub background_opacity: f64 = 1.0
+    pub improve_contrast: bool = true
 }
 
 @derive(Copy, Eq, Show)
@@ -105,6 +106,8 @@ pub struct Panes {
     /// In pixels, on every side unless `padding_vertical` is set.
     pub padding: f64 = 8.0
     pub padding_vertical: Option<f64> = .None
+    /// Not for a program that colours only a part of the outermost rows, unless it has the whole screen.
+    pub fill_padding: bool = true
     pub fade_inactive: bool = true
     pub fade_inactive_headers: bool = true
     pub fade_headers_in_inactive_window: bool = true
diff --git a/rex/config/config_tests.blood b/rex/config/config_tests.blood
--- a/rex/config/config_tests.blood
+++ b/rex/config/config_tests.blood
@@ -29,6 +29,7 @@ dark_theme = "midnight"
 light_theme = "alpine-milk"
 terminal_theme = "rose-pine"
 background_opacity = 0.9
+improve_contrast = false
 [sidebar]
 open = false
 width = 300
@@ -42,6 +43,7 @@ density = "comfortable"
 headers = "always"
 padding = 4.5
 padding_vertical = 2
+fill_padding = false
 fade_inactive = false
 fade_inactive_headers = false
 fade_headers_in_inactive_window = false
diff --git a/rex/config/settings.blood b/rex/config/settings.blood
--- a/rex/config/settings.blood
+++ b/rex/config/settings.blood
@@ -167,6 +167,7 @@ priv fn walk_appearance(mut w: Walk, mut appearance: Appearance) {
     setting(mut w, "appearance.light_theme", mut appearance.light_theme, .Any, "The theme in light mode.")
     setting(mut w, "appearance.terminal_theme", mut appearance.terminal_theme, .Any, "Terminals look like the window, keep the server's colours, or have a theme of their own.")
     setting(mut w, "appearance.background_opacity", mut appearance.background_opacity, OPACITY, "1 is opaque.")
+    setting(mut w, "appearance.improve_contrast", mut appearance.improve_contrast, .Any, "Moves text that can hardly be read away from its background.")
 }
 
 priv fn walk_sidebar(mut w: Walk, mut sidebar: Sidebar) {
@@ -186,6 +187,7 @@ priv fn walk_panes(mut w: Walk, mut panes: Panes) {
     choice(mut w, "panes.headers", mut panes.headers, "`auto` shows a header on comfortable panes and none on compact ones.")
     setting(mut w, "panes.padding", mut panes.padding, PADDING, "Space around the terminal, in pixels.")
     setting(mut w, "panes.padding_vertical", mut panes.padding_vertical, PADDING, "Space above and below, when it differs from `panes.padding`.")
+    setting(mut w, "panes.fill_padding", mut panes.fill_padding, .Any, "Gives the padding the background that a program gave the cells next to it.")
     setting(mut w, "panes.fade_inactive", mut panes.fade_inactive, .Any, "Dims the terminals that don't have the keyboard.")
     setting(mut w, "panes.fade_inactive_headers", mut panes.fade_inactive_headers, .Any, "Dims their headers.")
     setting(mut w, "panes.fade_headers_in_inactive_window", mut panes.fade_headers_in_inactive_window, .Any, "Dims every header while another window is in front.")
diff --git a/rex/config/state.blood b/rex/config/state.blood
--- a/rex/config/state.blood
+++ b/rex/config/state.blood
@@ -22,6 +22,7 @@ pub struct State {
     pub light_theme: Option<str> = .None
     pub terminal_theme: Option<TerminalTheme> = .None
     pub background_opacity: Option<f64> = .None
+    pub improve_contrast: Option<bool> = .None
     pub sidebar_open: Option<bool> = .None
     pub sidebar_width: Option<u32> = .None
     pub tab_position: Option<TabPosition> = .None
@@ -32,6 +33,7 @@ pub struct State {
     pub pane_headers: Option<Headers> = .None
     pub pane_padding: Option<f64> = .None
     pub pane_padding_vertical: Option<f64> = .None
+    pub fill_padding: Option<bool> = .None
     pub fade_inactive_panes: Option<bool> = .None
     pub fade_inactive_headers: Option<bool> = .None
     pub fade_headers_in_inactive_window: Option<bool> = .None
@@ -138,6 +140,7 @@ priv fn walk_state(mut w: Walk, mut state: State) {
     setting(mut w, "appearance.light_theme", mut state.light_theme, .Any, "")
     setting(mut w, "appearance.terminal_theme", mut state.terminal_theme, .Any, "")
     setting(mut w, "appearance.background_opacity", mut state.background_opacity, OPACITY, "")
+    setting(mut w, "appearance.improve_contrast", mut state.improve_contrast, .Any, "")
     setting(mut w, "sidebar.open", mut state.sidebar_open, .Any, "")
     setting(mut w, "sidebar.width", mut state.sidebar_width, SIDEBAR_WIDTH, "")
     maybe_choice(mut w, "tabs.position", mut state.tab_position, "")
@@ -148,6 +151,7 @@ priv fn walk_state(mut w: Walk, mut state: State) {
     maybe_choice(mut w, "panes.headers", mut state.pane_headers, "")
     setting(mut w, "panes.padding", mut state.pane_padding, PADDING, "")
     setting(mut w, "panes.padding_vertical", mut state.pane_padding_vertical, PADDING, "")
+    setting(mut w, "panes.fill_padding", mut state.fill_padding, .Any, "")
     setting(mut w, "panes.fade_inactive", mut state.fade_inactive_panes, .Any, "")
     setting(mut w, "panes.fade_inactive_headers", mut state.fade_inactive_headers, .Any, "")
     setting(mut w, "panes.fade_headers_in_inactive_window", mut state.fade_headers_in_inactive_window, .Any, "")
diff --git a/rex/config/state_tests.blood b/rex/config/state_tests.blood
--- a/rex/config/state_tests.blood
+++ b/rex/config/state_tests.blood
@@ -24,6 +24,7 @@ priv fn any_state(mut t: std.Tape) -> State {
         light_theme: maybe(mut t) { mut t => any_text(mut t) },
         terminal_theme: maybe(mut t) { mut t => match t.pick(3) { 0 => .FollowWindow, 1 => .FollowServer, _ => .Named(any_text(mut t)) } },
         background_opacity: maybe(mut t) { mut t => number(mut t, 0, 1) },
+        improve_contrast: t.draw<Option<bool>>(),
         sidebar_open: t.draw<Option<bool>>(),
         sidebar_width: maybe(mut t) { mut t => t.uint_span(200, 360).to_u32() },
         tab_position: t.draw<Option<TabPosition>>(),
@@ -34,6 +35,7 @@ priv fn any_state(mut t: std.Tape) -> State {
         pane_headers: t.draw<Option<Headers>>(),
         pane_padding: maybe(mut t) { mut t => number(mut t, 0, 32) },
         pane_padding_vertical: maybe(mut t) { mut t => number(mut t, 0, 32) },
+        fill_padding: t.draw<Option<bool>>(),
         fade_inactive_panes: t.draw<Option<bool>>(),
         fade_inactive_headers: t.draw<Option<bool>>(),
         fade_headers_in_inactive_window: t.draw<Option<bool>>(),
diff --git a/rex/panels/settings.blood b/rex/panels/settings.blood
--- a/rex/panels/settings.blood
+++ b/rex/panels/settings.blood
@@ -132,6 +132,7 @@ priv fn appearance(mut board: Board, facts: Facts, mut state: rex.config.State)
     board.opens("appearance.dark_theme", "Dark theme", "", theme_control(config.appearance.dark_theme, facts.dark), .Theme(.Dark))
     board.opens("appearance.light_theme", "Light theme", "", theme_control(config.appearance.light_theme, !facts.dark), .Theme(.Light))
     terminal_theme(mut board, facts, mut state.terminal_theme)
+    board.switch("appearance.improve_contrast", "Improve text contrast", "Corrects text that can hardly be read on its background.", config.appearance.improve_contrast, mut state.improve_contrast)
     board.section("Window")
     if board.stepper("appearance.background_opacity", "Opacity", "Less than 100% lets the desktop show through.", config.appearance.background_opacity, Steps { least: 0.0, most: 1.0, by: 0.05 }, percent(config.appearance.background_opacity)) is .Some(to) {
         state.background_opacity = .Some(to)
@@ -213,6 +214,7 @@ priv fn panes_and_tabs(mut board: Board, facts: Facts, mut state: rex.config.Sta
     if board.stepper("panes.padding_vertical", "Space above and below", "", ends, pixels, if panes.padding_vertical is .None { "${number(ends)} px, same" } else { "${number(ends)} px" }) is .Some(to) {
         state.pane_padding_vertical = if to == sides { .None } else { .Some(to) }
     }
+    board.switch("panes.fill_padding", "Fill the space with program colours", "The space around the text takes the background that a program gave the text next to it.", panes.fill_padding, mut state.fill_padding)
     board.section("Focus")
     board.switch("panes.focus_follows_mouse", "Focus follows the pointer", "Moving the pointer into a pane focuses it without a click.", panes.focus_follows_mouse, mut state.focus_follows_mouse)
     board.switch("panes.highlight_active", "Outline the focused pane", "", panes.highlight_active, mut state.highlight_active_pane)
diff --git a/rex/panels/settings_tests.blood b/rex/panels/settings_tests.blood
--- a/rex/panels/settings_tests.blood
+++ b/rex/panels/settings_tests.blood
@@ -77,7 +77,7 @@ test "every switch, choice and stepper changes its own setting, and shows it" {
             changed += 1
         }
     }
-    assert changed == 42
+    assert changed == 44
 }
 
 test "every setting of config.toml is on a page, but for hosts and shortcuts, which the app has no say in" {
```

## 3. Programs hear about the focus

Tried on a Rex server with a program that prints what it reads:

- The server passes `ESC [ I` and `ESC [ O` on only when the program turned mode 1004 on and only when the state changes. So the window can say it at every change and needs no knowledge of the program.
- The server counts a new terminal as focused. The first `in` is silent, the first `out` is passed on.
- It takes the event from any client, whether or not it owns the terminal. Only owners should send it, or two windows would contradict each other.
- A connection that closes doesn't count as `out`. So `Client.leave` says it before it gives the terminals back.

`rex.model.FocusTold` keeps what each terminal was told and gives only the news. The focus is in a pane while the window has the desktop's focus, the pane is the one that takes keys, and no panel is open (palette, menu, settings, question). Find and copy mode don't count as leaving: the person still looks at the pane, and an editor that redraws itself on focus would disturb them. The cursor is hollow while Find is open all the same.

`Client.set_covered` only marks the client as unsettled, so a panel that opens and closes within one frame sends nothing. It is called in `App.tick`, not in `App.compose`, which has no `rex.link.Rex`.

```diff
diff --git a/rex/app/app.blood b/rex/app/app.blood
--- a/rex/app/app.blood
+++ b/rex/app/app.blood
@@ -306,6 +306,7 @@ fn earliest(a: Option<u64>, b: Option<u64>) -> Option<u64> {
 
 pub fn App.tick(mut a: App, now: u64) needs { rex.link.Rex, rex.desktop.Desktop } {
     let effects: Vec<rex.client.Effect> = []
+    a.client.set_covered(a.panels.is_open())
     a.client.tick(now, mut effects)
     a.carry_out(move effects, now)
     for i in 0..a.terminals.len() {
diff --git a/rex/client/client.blood b/rex/client/client.blood
--- a/rex/client/client.blood
+++ b/rex/client/client.blood
@@ -84,6 +84,9 @@ pub struct Client {
     priv history: Vec<(str, str)>
     priv stage: Option<Stage> = .None
     priv focused: bool = false
+    /// Something of the window's own has the keyboard, such as the palette.
+    priv covered: bool = false
+    priv focus_told: rex.model.FocusTold
     priv colors: Option<rex.wire.ask.Theme> = .None
     priv panes: Vec<Pane> = []
     priv calls: Vec<Asked> = []
@@ -127,6 +130,7 @@ pub fn Client.new(move setup: Setup, now: u64) -> Client needs { rex.link.Rex }
         history: std.mem.take(mut setup.history)
         local_keys: local_table(setup.config)
         matcher: rex.keys.Matcher.new()
+        focus_told: rex.model.FocusTold.new()
         now
     }
     for host in hosts { c.add_host(host, true) }
@@ -191,6 +195,8 @@ fn sooner_of(a: Option<u64>, b: Option<u64>) -> Option<u64> { match b { .Some(at
 
 /// Gives every terminal back, for when the window closes. The programs in them keep running.
 pub fn Client.leave(mut c: Client) needs { rex.link.Rex } {
+    c.focused = false
+    c.tell_focus()
     c.disown_all()
     for host in c.hosts { if host.endpoint is .Some(_) { rex.link.Rex.close(host.id) } }
     c.hosts.clear()
@@ -216,6 +222,14 @@ pub fn Client.set_focused(mut c: Client, focused: bool, now: u64) needs { rex.li
     c.settle(now)
 }
 
+/// Whether something of the window's own has the keyboard, such as the palette. Programs that follow the
+/// focus are told at the next `tick`.
+pub fn Client.set_covered(mut c: Client, covered: bool) {
+    if c.covered == covered { return }
+    c.covered = covered
+    c.unsettled = true
+}
+
 /// The colours of terminals this client owns. `.None` leaves the server's.
 pub fn Client.set_colors(mut c: Client, colors: Option<rex.wire.ask.Theme>, now: u64) needs { rex.link.Rex } {
     if c.colors == colors { return }
@@ -248,6 +262,7 @@ fn Client.settle(mut c: Client, now: u64) needs { rex.link.Rex } {
     c.keep_panes(now)
     c.claim_visible()
     c.fit_panes(now)
+    c.tell_focus()
     c.see()
     c.note_visit()
     c.pump_reads(now)
diff --git a/rex/client/panes.blood b/rex/client/panes.blood
--- a/rex/client/panes.blood
+++ b/rex/client/panes.blood
@@ -269,6 +269,24 @@ fn Client.fit_panes(mut c: Client, now: u64) needs { rex.link.Rex } {
     }
 }
 
+/// Tells terminals of ours whether the person is in them. The server passes it on only when the program
+/// asked for it and it is news.
+fn Client.tell_focus(mut c: Client) needs { rex.link.Rex } {
+    let ours = [c.panes[p].id.raw for p in 0..c.panes.len() if c.is_live(c.panes[p].id) && c.is_ours(p)]
+    let focused: Option<u64> = if c.focused && !c.covered && c.focused_pane() is .Some(pane) { .Some(pane.raw) } else { .None }
+    for (raw, has) in c.focus_told.tell(ours[..], focused) {
+        let .Some(p) = c.pane_at(rex.link.PaneId { raw }) else { continue }
+        let spot = c.panes[p].spot.clone()
+        c.send_input(p, .Nothing, rex.wire.ask.focus_event(spot.session, spot.block, has))
+    }
+}
+
+priv fn Client.is_ours(c: Client, p: u64) -> bool {
+    let .Some(i) = c.host_at(c.panes[p].spot.host) else { return false }
+    let .Some(j) = c.session_at(i, c.panes[p].spot.session) else { return false }
+    c.owner_of(i, j, c.panes[p].spot.block) == .Some(c.hosts[i].client_id.clone())
+}
+
 /// The cells that fit into a pane beside its header and padding.
 fn grid_for(area: rex.model.Area, stage: Stage) -> Grid {
     let cells = stage.cells
diff --git a/rex/client/panes_tests.blood b/rex/client/panes_tests.blood
--- a/rex/client/panes_tests.blood
+++ b/rex/client/panes_tests.blood
@@ -272,3 +272,51 @@ test "a block that isn't a terminal has a pane but no stream" {
         assert row.pane == .None && row.kind == "com.example.notes" && !row.foreign
     }
 }
+
+/// What the terminals were told about the focus, such as `+a`.
+priv fn World.focus_news(mut w: World) -> str {
+    let news = ""
+    for line in w.log {
+        if !line.starts_with("block.event ") || !line.contains("\"focus\"") { continue }
+        let block = text(parsed(line[12..]), "block_id")
+        if !news.is_empty() { news.push(" ") }
+        news.push(if line.contains("\"in\"") { "+$block" } else { "-$block" })
+    }
+    w.log = []
+    news
+}
+
+test "programs hear once when the focus comes and goes, and only from who owns their terminal" {
+    provide { rex.link.Rex.Memory } {
+        let w = world([a_session("work", [a_tab("t1", beside("s", leaf("a"), leaf("b"))), a_tab("t2", leaf("c"))])])
+        w.log = []
+        w.client.focus_block("b", w.now)
+        w.run()
+        assert w.focus_news() == "-a +b"
+        w.client.set_covered(true)
+        w.pass(1)
+        assert w.focus_news() == "-b"
+        w.client.set_covered(false)
+        w.client.set_focused(false, w.now)
+        w.run()
+        assert w.focus_news() == ""
+        w.client.set_focused(true, w.now)
+        w.run()
+        assert w.focus_news() == "+b"
+        w.take_from_us(["b"])
+        w.client.set_focused(false, w.now)
+        w.run()
+        assert w.focus_news() == ""
+        w.client.set_focused(true, w.now)
+        w.run()
+        assert w.focus_news() == "+b"
+        let _ = w.type_key("ctrl+pagedown")
+        w.run()
+        assert w.focus_news() == "-b +c"
+        w.client.leave()
+        for asked in rex.link.RexControl.asked() {
+            if asked is .Command { command: .Input { request, .. }, .. } { w.log.push("${request.method} ${request.payload}") }
+        }
+        assert w.focus_news() == "-c"
+    }
+}
```

For `docs/architecture.md`, at the end of "Size and ownership":

> A program that follows the focus (DEC mode 1004) hears from the owner of its terminal when the person comes and goes: with the window's focus, another pane or tab, and an open panel. `rex.model.FocusTold` sends only changes. The server knows whether the program asked and drops the event otherwise.

## 4. Copy mode lets no sent keys through

Copy mode now gets a key before the shortcuts do, and shortcuts it has no use for still run. The defaults bind Alt+Left, Alt+Right and Alt+Backspace to `pane.send_key`, which would type into the program behind copy mode. Rex Rune stops them there too. The same rule holds while a panel is open, because `App.press` asks with `copy_mode: true` then.

```diff
diff --git a/rex/keys/matcher.blood b/rex/keys/matcher.blood
--- a/rex/keys/matcher.blood
+++ b/rex/keys/matcher.blood
@@ -126,7 +126,8 @@ pub fn Matcher.is_exclusive(m: Matcher, table: Table) -> bool {
 
 priv fn is_available(entry: Entry, context: Context, can: |Command| -> bool) -> bool {
     match entry.effect {
-        .Perform { command, while_searching } => (context.searching || !while_searching) && can(command),
+        .Perform { command, while_searching } =>
+            (context.searching || !while_searching) && !(context.copy_mode && command is .SendKey { .. }) && can(command),
         .Forward => !context.copy_mode,
         .Invoke { kind } => !context.copy_mode && (context.has_pane || kind != .Block),
     }
diff --git a/rex/keys/matcher_tests.blood b/rex/keys/matcher_tests.blood
--- a/rex/keys/matcher_tests.blood
+++ b/rex/keys/matcher_tests.blood
@@ -117,6 +117,9 @@ test "copy mode keeps keys and Lua away from the pane" {
     assert tap_in(mut m, table, "ctrl+h", copying) == .CopyMode
     assert tap_in(mut m, table, "ctrl+y", copying) == .CopyMode
     assert tap_in(mut m, table, "ctrl+t", copying) == .Perform { command: .NewTab }
+    let sending = Table.build(keymap_of([bound_with("alt+left", "pane.send_key", "{\"key\":\"ctrl+a\"}")]))
+    assert tap_in(mut m, sending, "alt+left", Context {}) == .Perform { command: .SendKey { chord: Chord.parse("ctrl+a")? } }
+    assert tap_in(mut m, sending, "alt+left", copying) == .CopyMode
 }
 
 test "held keys repeat only actions that repeat" {
```

## 5. A screen knows its space

Nothing calls `Screen.set_body` yet, so a screen takes its grid for its space. Find, the line that says where a link leads and dragging past the edge go by it. They are off while the grid has another size than the pane: until a new size comes back from the server, and for a terminal that another client owns.

```diff
diff --git a/rex/app/picture.blood b/rex/app/picture.blood
--- a/rex/app/picture.blood
+++ b/rex/app/picture.blood
@@ -152,6 +152,8 @@ priv fn pane_rows(mut a: App) -> Vec<rex.chrome.Pane> {
     for row in rows {
         let id = a.pane_number(row)
         let area = row.area
+        let body = rex.model.Area { x: area.x, y: area.y + header, w: area.w, h: std.f32.max(area.h - header, 0.0) }
+        if row.pane is .Some(pane) && a.terminal_at(pane) is .Some(i) { a.terminals[i].screen.set_body(body.w, body.h) }
         let faded = !row.focused && panes.fade_inactive_headers || !a.active && panes.fade_headers_in_inactive_window
         let top: Option<rex.chrome.Header> = if header == 0.0 { .None } else {
             .Some(rex.chrome.Header { name: row.name.clone(), icon: .Terminal, faded, zoomed: row.zoomed })
@@ -159,7 +161,7 @@ priv fn pane_rows(mut a: App) -> Vec<rex.chrome.Pane> {
         out.push(rex.chrome.Pane {
             id
             area
-            body: rex.model.Area { x: area.x, y: area.y + header, w: area.w, h: std.f32.max(area.h - header, 0.0) }
+            body
             header: top
             focused: row.focused
             floating: row.place is .Floating { .. }
```

## Good to know

- `App.hear` now handles `EV_MODS`, which the Wayland host sends when a modifier goes down or up. The X11 host in `pkg/ui/linux/x11_linux.c` sends none, so there a link shows only once the pointer moves.
- `rex.wire.ask.paste`: the server puts the markers of a bracketed paste around the text and replaces ESC, Ctrl+C and NUL in it by spaces. A pasted `ESC [ 201 ~` can't end the paste early. Without bracketed paste it turns every line feed into Enter and leaves a carriage return as it is, so CR LF would press Enter twice. `Screen.paste_text` prevents that.
- The official client's reference has no warning before several lines are pasted, and Rex Rune has none, so there is none here.
- "Open Link" and "Copy Link" are in the pane's menu for addresses. They are left out for file paths, which belong to the computer that the terminal runs on.
