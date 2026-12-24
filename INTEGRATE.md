# What the app can call since patches 13 to 15

Everything here is in `ui.Window` and needs `ui.LinuxHost`. It compiles without any change to `rex/`.

## Coming forward (13-activation.patch)

### After a click on a notification

`rex.desktop.Event.Clicked { key, token }` in `App.on_desktop` (`rex/app/effects.blood`) drops the token.
Hand it to the window with a new errand, and do that in `Window.run_errands`
(`rex/app/window_run.blood`):

```blood
.Clicked { key, token } => {
    if token is .Some(token) { a.errands.push(.ComeForward(token)) }
    …
}

.ComeForward(token) => { let _ = w.host.activate(token) }
```

It returns false for an empty token and where the compositor knows no tokens, and has done nothing then. A
token works once. What comes of it is the compositor's choice: sway only marks the window as
urgent unless its config says `focus_on_window_activation focus`, and Hyprland has `misc:focus_on_activate` for
the same. Say so in docs/config.md, or people think that clicking does nothing. Only sway was tried.

### When rex-blood itself is started

A launcher puts a token in the environment. Between `Window.open` and the first `present`:

```blood
if std.sys.Env.var("XDG_ACTIVATION_TOKEN") is .Some(token) { let _ = host.activate(token) }
```

The new window then belongs to the workspace where it was started, even when another one is on show by then.
Don't hand that variable on to programs that rex-blood starts: the token is used up.

### When another program ran an action in the window

```blood
let _ = w.host.ask_for_attention()
```

Call it where an action from `client.remote_control` changed what is shown. It marks the window as urgent, and
does nothing while the window has the focus.

### Before a link opens in a browser

The browser can only come forward with a token, and the compositor sends it a moment later:

1. `w.host.request_token()` when the person clicks a link. False means that there will be none: open the link now.
2. After every `w.host.poll`, `w.host.take_token()` gives it, once. It takes a few milliseconds.
3. Open the link then, or after 200 ms without one. Only the newest request is answered.

`rex.desktop.Desktop.open` needs a second parameter for it, `token: Option<str>`, and `Opener.start` has to set
`XDG_ACTIVATION_TOKEN` in the environment of `xdg-open`. Browsers and xdg-open's own helpers read it there.

## A see-through window (14-transparency.patch)

```blood
let shown = w.host.set_transparent(opacity < 1.0)
```

It works before the first frame and at any time after it, costs nothing until it is called with `true`, and
may be called again with the same value. False means that the window can't have it (X11 without a 32-bit
visual). Draw with an opacity of 1 then: the frame still starts out dark, not empty, and would only get
murky.

While it is on, a frame starts out empty. What isn't painted is a hole, and what is painted twice at 0.8 covers
0.96. So each place gets its colour with the opacity exactly once:

| Drawn by | Alpha |
|---|---|
| `rex/chrome/draw.blood`, the root's `bar.fill` | `scene.opacity`, as it is. The top bar, the dividers' gaps and the empty stage show it. |
| `rex/chrome/sidebar.blood`, the panel | Take the root away first with `ui.Style { vibrancy: true }`, then `sidebar.fill` with `scene.opacity`. Today it lies on the root and covers more than the rest. |
| `rex/chrome/panes.blood`, `card` | `vibrancy: true` instead of `bg`, with the same radius. Today it is opaque, so nothing shows through under a terminal. |
| `rex/screen/view.blood`, `Screen.view` | The terminal's own background colour, which programs can change, with the opacity. It lies under everything else the screen draws. |
| `ui.terminal`, `PaneState.bg_alpha` | 0.0 while the window is see-through and 1.0 otherwise, set in `Screen.dress`, because the screen has drawn the ground already. Colours that programs give to cells, the selection, the cursor and pictures stay opaque by themselves. |
| `rex/chrome/panes.blood`, header strip | `scene.opacity` when it is above the body, 1.0 when it lies over the terminal. |
| `rex/chrome/panes.blood`, `draw_veil` | Not over a terminal while the window is see-through: a veil makes an unfocused terminal hide more of the desktop than the focused one. `Screen.set_fade` takes the fade instead, and everything but the ground is drawn with `opacity: 1.0 - fade`. |
| Popups, dialogs, notices, menus, the find bar, notes, focus borders, text, icons | 1.0, as they are. |
| The dimmed `backdrop` | As it is. It darkens the desktop behind the window along with the window. |

`vibrancy: true` takes away everything under the node, with its rounded corners, and draws nothing itself.
It must not be used while the window is opaque: it leaves black there.

Seen on the way: `Screen.dress` calls `set_custom_theme` whenever the font, the scale or, with this diff, the
opacity changes, and that drops the colours a program has set itself (OSC 4, 10 and 11). A window that moves to
a monitor with another scale loses them today. It should only be called when the theme is another one.

This diff does all of the table, and calls `fallback_fonts` of the next section. It was built and tried in a
nested sway at 1.0, 0.8, 0.5 and 0, with split panes, a terminal that sets its own background, the settings and
the session list. `blood check`, `blood lint rex` and the tests of `rex/app`, `rex/chrome` and `rex/screen` pass
with it.

```diff
--- a/rex/app/app.blood
+++ b/rex/app/app.blood
@@ -250,7 +250,7 @@
     a.retheme(now)
     if before.font != a.config.font || before.panes.padding != a.config.panes.padding
         || before.panes.padding_vertical != a.config.panes.padding_vertical || before.terminal != a.config.terminal
-        || before.clipboard != a.config.clipboard
+        || before.clipboard != a.config.clipboard || before.appearance != a.config.appearance
     { a.errands.push(.Refont) }
     a.restage(now)
     a.carry_out(move effects, now)
--- a/rex/app/fonts.blood
+++ b/rex/app/fonts.blood
@@ -21,7 +21,10 @@
 /// monospace font.
 pub fn bind_fonts(mut window: ui.Window, font: rex.config.Font) -> Fonts needs { ui.LinuxHost } {
     let faces = rex.screen.Faces { regular: REGULAR_SLOT, bold: BOLD_SLOT, italic: ITALIC_SLOT, bold_italic: BOLD_ITALIC_SLOT }
-    if bind_family(mut window, font.family, font) { return Fonts { faces } }
+    let unknown = window.fallback_fonts(font.fallbacks)
+    if bind_family(mut window, font.family, font) {
+        return Fonts { faces, missing: if unknown.is_empty() { .None } else { .Some("The fallback font ${std.text.join(unknown, ", ")} isn't installed.") } }
+    }
     if bind_family(mut window, OWN_FAMILY, font) {
         return Fonts { faces, missing: .Some("The font ${font.family} isn't installed, so $OWN_FAMILY stands in.") }
     }
--- a/rex/app/picture.blood
+++ b/rex/app/picture.blood
@@ -13,6 +13,7 @@
         sidebar = .Some(rex.chrome.Sidebar { width, hosts: sidebar_hosts(mut a, hosts, now), filter: .None, reveal: current_row(mut a, shown) })
     }
     let panes = pane_rows(mut a)
+    fade_terminals(mut a, mut panes)
     let empty: Option<rex.chrome.Empty> = if panes.is_empty() { .Some(empty_stage(hosts, shown, now)) } else { .None }
     a.picture = rex.chrome.Scene {
         width: a.width
@@ -30,12 +31,23 @@
         overlay: if a.panels.is_open() { a.panels.overlay(a.facts(hosts, shown)) } else { .None }
         notices: a.notices.rows()
         keys: a.key_hints()
-        opacity: a.config.appearance.background_opacity.to_f32()
+        opacity: a.look.opacity
     }
     a.sync_title(hosts, shown)
     a.stale = false
 }
 
+/// A veil would hide what is behind a see-through window, so its terminals fade by themselves.
+priv fn fade_terminals(mut a: App, mut panes: Vec<rex.chrome.Pane>) {
+    let glass = a.look.opacity < 1.0
+    for i in 0..panes.len() {
+        let id = panes[i].id
+        let .Some(at) = a.terminals.find_index({ t => t.id == id }) else { continue }
+        a.terminals[at].screen.set_fade(if glass { panes[i].fade } else { 0.0 })
+        if glass { panes[i].fade = 0.0 }
+    }
+}
+
 /// The host and the session on show.
 priv fn current(hosts: Vec<rex.client.HostRow>, shown: rex.client.Shown) -> (Option<rex.client.HostRow>, Option<rex.client.SessionRow>) {
     let (host, session): (rex.link.HostId, str) = match shown {
--- a/rex/app/window.blood
+++ b/rex/app/window.blood
@@ -52,6 +52,7 @@
     needs { ui.WindowHost, ui.LinuxHost }
 {
     let fonts = bind_fonts(mut w.host, font)
+    let opacity = config.appearance.background_opacity.to_f32()
     let look = rex.screen.Look {
         faces: fonts.faces
         cells: measure_cells(w.host, fonts.faces.regular, font, config.panes)
@@ -59,6 +60,7 @@
         theme: theme.clone()
         settings: config.terminal
         copy_on_select: config.clipboard.copy_on_select
+        opacity: if w.host.set_transparent(opacity < 1.0) { opacity } else { 1.0 }
     }
     (look, fonts.missing)
 }
--- a/rex/chrome/paint.blood
+++ b/rex/chrome/paint.blood
@@ -14,6 +14,12 @@
     top.with_alpha(std.num.clamp((wanted - below) / reach, 0.0, 1.0))
 }
 
+/// What a surface with a colour of its own lies on. The window's ground is taken away first where the
+/// desktop shows through, or the two would cover more than either.
+priv fn ground(scene: Scene, color: rex.look.Rgb, style: ui.Style) -> ui.Style {
+    if scene.opacity < 1.0 { ui.Style { vibrancy: true, ..style } } else { ui.Style { bg: .Some(solid(color)), ..style } }
+}
+
 priv fn brightness(c: ui.Color) -> f32 { 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b }
 
 priv fn rect(x: f32, y: f32, w: f32, h: f32) -> ui.Rect { ui.Rect.new(x, y, std.num.max(w, 0.0), std.num.max(h, 0.0)) }
--- a/rex/chrome/panes.blood
+++ b/rex/chrome/panes.blood
@@ -23,18 +23,18 @@
     let body = rect(pane.body.x - a.x, pane.body.y - a.y, pane.body.w, pane.body.h)
     let radius = if pane.floating { m.floating_radius } else { m.radius }
     let shadow = glaze(p.shadow, p.bar.fill)
-    let card = v.style(ui.Style {
+    let card = v.style(ground(scene, p.bar.fill, ui.Style {
         radius
         clip_children: true
         overlay: pane.floating
         blocks_input: false
-        bg: .Some(solid(p.bar.fill))
         shadow_blur: if pane.floating { scene.metrics.popup.shadow_blur } else { 0.0 }
         shadow_dy: if pane.floating { scene.metrics.popup.shadow_y } else { 0.0 }
         shadow_alpha: if pane.floating { shadow.a } else { 0.0 }
-    })
+    }))
     v.stack_at("pane", pane.id, at(a.x, a.y)) { mut v =>
         v.stack("card", fixed(a.w, a.h, card)) { mut v =>
+            if scene.opacity < 1.0 && pane.placeholder is .Some(_) { block(mut v, body, solid(p.bar.fill).with_alpha(scene.opacity), 0.0) }
             v.stack("place", at(body.x, body.y)) { mut v =>
                 let clip = v.style(ui.Style { clip_children: true })
                 v.stack("body", fixed(body.w, body.h, clip)) { mut v =>
@@ -107,7 +107,7 @@
     let fill = if over { p.floating.on(scene.palette.bar.fill) } else if pane.focused { p.fill_focused } else { p.fill }
     let ink = if header.faded { p.muted_faded } else { scene.palette.ink }
     let icon_ink = if header.faded { p.icon_faded } else { p.muted }
-    let strip = v.style(ui.Style { bg: .Some(solid(fill)) })
+    let strip = v.style(ui.Style { bg: .Some(solid(fill).with_alpha(if over { 1.0 } else { scene.opacity })) })
     v.stack("header", at(0.0, 0.0)) { mut v =>
         v.stack("strip", fixed(w, h, strip)) { mut v =>
             v.on_click(.Pick { id: pane.id })
--- a/rex/chrome/sidebar.blood
+++ b/rex/chrome/sidebar.blood
@@ -5,8 +5,9 @@
     let p = scene.palette.sidebar
     let edge = sidebar_edge(scene)
     let strip = scene.metrics.bar.height
-    let panel = v.style(ui.Style { bg: .Some(solid(p.fill).with_alpha(scene.opacity)), clip_children: true })
+    let panel = v.style(ground(scene, p.fill, ui.Style { clip_children: true }))
     v.stack("sidebar", fixed(edge, scene.height, panel)) { mut v =>
+        if scene.opacity < 1.0 { block(mut v, rect(0.0, 0.0, edge, scene.height), solid(p.fill).with_alpha(scene.opacity), 0.0) }
         block(mut v, rect(edge - m.border, 0.0, m.border, scene.height), solid(p.border), 0.0)
         block(mut v, rect(0.0, scene.height - m.footer_height, edge - m.border, 1.0), solid(p.border), 0.0)
         draw_sidebar_strip(scene, bar, edge, mut v)
--- a/rex/screen/screen.blood
+++ b/rex/screen/screen.blood
@@ -12,6 +12,8 @@
     pub theme: rex.look.Theme
     pub settings: rex.config.Terminal
     pub copy_on_select: bool
+    /// How much the ground covers of what lies behind the window.
+    pub opacity: f32 = 1.0
     /// The face of the find bar's own words.
     pub text_face: u8 = ui.FACE_REGULAR
 }
@@ -120,6 +122,8 @@
     s.pane.bold_italic_face = faces.bold_italic
     s.pane.set_metrics(look.cells, look.font_pixels)
     s.pane.set_custom_theme(terminal_theme(look.theme), theme_kind(look.theme))
+    // `view` draws the ground of a see-through terminal, so that a fade leaves it alone.
+    s.pane.bg_alpha = if look.opacity < 1.0 { 0.0 } else { 1.0 }
     s.pane.cursor_blink_enabled = false
     keep_images(mut s.pane, look.settings.images)
     s.palette = rex.look.Palette.new(look.theme)
@@ -252,7 +256,7 @@
     if s.pane.selection_fg_override is .None {
         s.pane.selection_fg_override = .Some(srgb(s.look.theme.terminal.selection_fg))
     }
-    s.pane.dim_alpha = std.f32.min(s.fade, MAX_DIM)
+    s.pane.dim_alpha = if s.look.opacity < 1.0 { 0.0 } else { std.f32.min(s.fade, MAX_DIM) }
     s.pane.hover = s.mouse.link.clone()
 }
 
--- a/rex/screen/view.blood
+++ b/rex/screen/view.blood
@@ -5,16 +5,27 @@
 
 /// Fills the container that is open. Give each screen its own.
 pub fn Screen.view<Msg>(s: Screen, mut v: ui.View<Msg>) {
-    v.stack("screen", ui.Box { style: v.style(ui.Style { clip_children: true }), w: .Fill, h: .Fill }) { mut v =>
-        ui.terminal.view_pane(s.pane, mut v)
-        s.draw_matches(mut v)
-        if s.copying is .Some(_) && s.pane.snap.cursor is .Visible { row, col, .. } { s.draw_copy_cursor(row, col, mut v) }
-        s.draw_thumb(mut v)
-        if s.fade > MAX_DIM { s.draw_veil(mut v) }
+    let glass = s.look.opacity < 1.0
+    let ground: Option<ui.Color> = if glass { .Some(s.ground().with_alpha(s.look.opacity)) } else { .None }
+    v.stack("screen", layer().with_style(v.style(ui.Style { clip_children: true, bg: ground }))) { mut v =>
+        let ink = v.style(ui.Style { clip_children: true, opacity: if glass { 1.0 - s.fade } else { 1.0 } })
+        v.stack("ink", layer().with_style(ink)) { mut v =>
+            ui.terminal.view_pane(s.pane, mut v)
+            s.draw_matches(mut v)
+            if s.copying is .Some(_) && s.pane.snap.cursor is .Visible { row, col, .. } { s.draw_copy_cursor(row, col, mut v) }
+            s.draw_thumb(mut v)
+        }
+        if s.fade > MAX_DIM && !glass { s.draw_veil(mut v) }
         if s.find.open { s.draw_find(mut v) }
     }
 }
 
+/// The background, which a program can set.
+fn Screen.ground(s: Screen) -> ui.Color {
+    let c = s.pane.snap_palette.get(if s.pane.snap_reverse_video { .Foreground } else { .Background })
+    ui.Color.srgb(c.r, c.g, c.b, 1.0)
+}
+
 fn solid(c: rex.look.Rgb) -> ui.Color { ui.Color.srgb(c.r, c.g, c.b, 1.0) }
 
 /// A wash is meant for encoded sRGB, but the window blends in linear light, where the same alpha comes
```

## Fallback fonts (15-fallback-fonts.patch)

```blood
let unknown: Vec<str> = window.fallback_fonts(font.fallbacks)
```

Call it in `bind_fonts` (`rex/app/fonts.blood`), which already runs again when `font` in the config changes. It
replaces the whole list, so call it with an empty one too. It takes the names that `font_style` takes: families, PostScript
names and font files. It answers the ones that aren't installed, for the notice that `Fonts.missing` leads to.

A character that the font lacks comes from the first font of the list that has it, and then from the one that
Fontconfig ranks best for "monospace". An emoji comes from a colour font first, wherever that is, so that a text font in the
list doesn't turn emoji black and white. docs/config.md should say both.
