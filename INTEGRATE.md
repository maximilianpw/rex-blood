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
| `rex/chrome/panes.blood`, under the body | A new block with the terminal theme's `bg` and `scene.opacity`. |
| `ui.terminal`, `PaneState.bg_alpha` | 0.0 while the window is see-through and 1.0 otherwise, set in `Screen.dress`. The block above is the ground. Colours that programs give to cells, the selection, the cursor and pictures stay opaque by themselves. |
| `rex/chrome/panes.blood`, header strip | `scene.opacity` when it is above the body, 1.0 when it lies over the terminal. |
| `rex/chrome/panes.blood`, `draw_veil` | Not at all while the window is see-through. A veil makes an unfocused terminal less see-through than the focused one. `opacity: 1.0 - pane.fade` on the body fades its text and leaves the ground. |
| Popups, dialogs, notices, menus, the find bar, notes, focus borders, text, icons | 1.0, as they are. |
| The dimmed `backdrop` | As it is. It darkens the desktop behind the window along with the window. |

`vibrancy: true` takes away everything under the node, with its rounded corners, and draws nothing itself.
It must not be used while the window is opaque: it leaves black there.

This diff does all of it, and calls `fallback_fonts` of the next section. It was built and tried in a nested sway at 1.0, 0.8, 0.5
and 0, with split panes, the settings and the session list. `blood check`, `blood lint rex` and the tests of `rex/app`, `rex/chrome` and `rex/screen` pass with it.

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
@@ -30,7 +30,8 @@
         overlay: if a.panels.is_open() { a.panels.overlay(a.facts(hosts, shown)) } else { .None }
         notices: a.notices.rows()
         keys: a.key_hints()
-        opacity: a.config.appearance.background_opacity.to_f32()
+        opacity: a.look.opacity
+        ground: a.look.theme.terminal.bg
     }
     a.sync_title(hosts, shown)
     a.stale = false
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
@@ -23,20 +23,21 @@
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
+            let glass = scene.opacity < 1.0
+            if glass { block(mut v, body, solid(scene.ground).with_alpha(scene.opacity), 0.0) }
             v.stack("place", at(body.x, body.y)) { mut v =>
-                let clip = v.style(ui.Style { clip_children: true })
+                let clip = v.style(ui.Style { clip_children: true, opacity: if glass { 1.0 - pane.fade } else { 1.0 } })
                 v.stack("body", fixed(body.w, body.h, clip)) { mut v =>
                     match pane.placeholder {
                         .Some(text) => v.col("instead", ui.Box { align: .Center, justify: .Center, ..ui.Box.fill() }) { mut v =>
@@ -46,7 +47,7 @@
                     }
                 }
             }
-            if pane.fade > 0.0 { draw_veil(scene, pane, body, mut v) }
+            if pane.fade > 0.0 && !glass { draw_veil(scene, pane, body, mut v) }
             if pane.note is .Some(note) { draw_note(scene, note, body, mut v) }
             if pane.header is .Some(header) { draw_header(scene, pane, header, mut v) }
             if outline_of(scene, pane) is .Some(ink) {
@@ -107,7 +108,7 @@
     let fill = if over { p.floating.on(scene.palette.bar.fill) } else if pane.focused { p.fill_focused } else { p.fill }
     let ink = if header.faded { p.muted_faded } else { scene.palette.ink }
     let icon_ink = if header.faded { p.icon_faded } else { p.muted }
-    let strip = v.style(ui.Style { bg: .Some(solid(fill)) })
+    let strip = v.style(ui.Style { bg: .Some(solid(fill).with_alpha(if over { 1.0 } else { scene.opacity })) })
     v.stack("header", at(0.0, 0.0)) { mut v =>
         v.stack("strip", fixed(w, h, strip)) { mut v =>
             v.on_click(.Pick { id: pane.id })
--- a/rex/chrome/scene.blood
+++ b/rex/chrome/scene.blood
@@ -26,6 +26,8 @@
     pub keys: Option<Keys>
     /// Of the window's own background. The terminals' backgrounds are the caller's.
     pub opacity: f32 = 1.0
+    /// What the terminals are drawn on. It is only read while `opacity` is less than 1.
+    pub ground: rex.look.Rgb = rex.look.Rgb { r: 0, g: 0, b: 0 }
     /// The tab being dragged. `settle` keeps it.
     pub dragged: Option<Dragged> = .None
 }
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
@@ -120,6 +122,7 @@
     s.pane.bold_italic_face = faces.bold_italic
     s.pane.set_metrics(look.cells, look.font_pixels)
     s.pane.set_custom_theme(terminal_theme(look.theme), theme_kind(look.theme))
+    s.pane.bg_alpha = if look.opacity < 1.0 { 0.0 } else { 1.0 }
     s.pane.cursor_blink_enabled = false
     keep_images(mut s.pane, look.settings.images)
     s.palette = rex.look.Palette.new(look.theme)
```

## Fallback fonts (15-fallback-fonts.patch)

```blood
let unknown: Vec<str> = window.fallback_fonts(font.fallbacks)
```

Call it in `bind_fonts` (`rex/app/fonts.blood`), which already runs again when `font` in the config changes. It replaces the
whole list, so call it with an empty one too. It takes the names that `font_style` takes: families, PostScript
names and font files. It answers the ones that aren't installed, for the notice that `Fonts.missing` leads to.

A character that the font lacks comes from the first font of the list that has it, and then from the one that Fontconfig ranks
best for "monospace". An emoji comes from a colour font first, wherever that is, so that a text font in the
list doesn't turn emoji black and white. docs/config.md should say both.
