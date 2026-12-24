# What the app has to do for the new chrome

Everything compiles and works as before without any of this. Until it is done, headers follow the density, no tip appears, a text field ignores the pointer and a menu whose rows don't all have an icon shows none.

`/tmp/rb-chrome2-shots/integrate.patch` does all of it, except what "Left to decide" lists. It touches `rex/app`, `rex/client`, `rex/panels`, `rex/config`, `rex/look`, `rex/chrome-demo` and `docs/config.md`. With it the gate passes (749 tests), and the app was driven with it against a server of its own, in dark at 1x and in light at 2x. Apply it from the root of the tree, after merging this branch:

    git apply --3way /tmp/rb-chrome2-shots/integrate.patch

The steps below are the same work by hand.

## 1. Headers by where a pane is

New in `rex.look`:

    pub enum HeaderMode { Auto, Always, Hidden }
    pub enum PanePlace { Alone, Split, Floating }
    pub fn HeaderMetrics.height_of(m: HeaderMetrics, mode: HeaderMode, place: PanePlace) -> f32

`HeaderMetrics.height` is now 26 with compact panes and 28 with comfortable ones. It was always 28.

A pane is `.Alone` when it is the only tiled one on show and isn't zoomed. A zoomed pane counts as `.Split`, so its header keeps the button that takes it back.

- `rex/app/app.blood`, `App.header_height`:

      fn App.header_height(a: App, place: rex.look.PanePlace) -> f32 { a.metrics.header.height_of(mode, place) }

- `rex/client/client.blood`, `Stage`: one number no longer fits all panes, and `grid_for` takes it off every terminal. Replace `header: f32` with:

      pub struct Headers { pub alone: f32 = 0.0, pub split: f32 = 0.0, pub floating: f32 = 0.0 }

- `rex/app/app.blood`, `App.restage`:

      headers: rex.client.Headers { alone: a.header_height(.Alone), split: a.header_height(.Split), floating: a.header_height(.Floating) }

- `rex/client/rows.blood`: the client picks the height once, for the cells and for the picture. `PaneRow` gets `pub header: f32`.
- `rex/app/picture.blood`, `pane_rows`: use `row.header` where `header` was.
- `rex/app/commands.blood`, `.TogglePaneHeaders`:

      let headers: rex.config.Headers = if a.client.panes().any({ pane => pane.header > 0.0 }) { .Hidden } else { .Always }

- Delete `PaneMetrics.auto_header`. It is only still there because `rex/app` and `rex/chrome-demo` read it.
- Change what `panes.headers` says about `auto` in `rex/config/config.blood`, `rex/config/settings.blood`, `docs/config.md` and `rex/panels/settings.blood`.

## 2. The pane under the pointer, and the pane that is asked about

New fields of `rex.chrome.Scene`, both `.None` by default:

    pub pointed: Option<u64>    // this pane shows its buttons too
    pub about: Option<u64>      // this pane gets a 1 px outline while a menu or a question is about it

- `App.compose`, after the picture is made:

      a.picture.pointed = a.pane_pointed()
      if a.panels.is_about_pane() && a.client.focused_pane() is .Some(pane) { a.picture.about = .Some(a.ids.number(.Pane(pane))) }

  `pane_pointed` is the number of `a.pane_at(x, y)`, or `.None` while `a.over_chrome` or a panel is open. `is_about_pane` is true for a pane's menu, for closing a pane and for renaming one.
- `App.point`, after `a.over_chrome` is set:

      if a.pane_pointed() != a.picture.pointed { a.stale = true }

## 3. `settle` wants the time, and the window has to wake for tips

    pub fn settle(mut memory: Memory, mut scene: Scene, mut w: ui.Scene<Intent>, now: u64 = 0)
    pub fn Memory.deadline(memory: Memory) -> Option<u64>

Without `now` there are no tips. `Memory` can't be copied any more. `Scene.scrolled` and `Scene.tip` are new and belong to `settle`: leave them at their defaults.

- `rex/app/window.blood`, in `listen` and in `present`:

      rex.chrome.settle(mut w.scrolled, mut app.picture, mut w.scene, now)

- `rex/app/window_run.blood`, `live`, in what it waits for:

      earliest(window.scrolled.deadline(), app.deadline(std.sys.Clock.now()))

- `rex/app/window.blood`, `listen`, before `follow`:

      if w.scrolled.deadline() is .Some(at) && at <= now { app.stale = true }

## 4. The pointer in a text field

    pub struct Picked { pub id: u64, pub anchor: u64, pub caret: u64 }
    pub fn Memory.take_picked(mut memory: Memory) -> Option<Picked>
    pub fn Field.select(mut f: Field, anchor: u64, caret: u64)

A press puts the caret there, a drag selects, two clicks select a word and three select everything. `id` is 0 for the field of a list, a question or the sidebar's filter. Otherwise it is the tab or the session that is renamed in its row, which the app doesn't do yet.

- `rex/app/window.blood`, `listen`, right after `settle`:

      if w.scrolled.take_picked() is .Some(picked) { app.pick_text(picked) }

- `App.pick_text` calls a new `Panels.pick_text` and sets `a.stale`. For the panel on top that does:

      listing.picker.query.select(picked.anchor, picked.caret)    // the same for .Themes and .Question
      entry.field.select(picked.anchor, picked.caret)

## 5. Where an input method opens its window

    pub fn caret(scene: Scene, w: ui.Scene<Intent>) -> Option<rex.model.Area>

The caret of the text being edited in the window, or `.None`. `App.caret` still says `.None` while a panel is open.

- `Window.follow`:

      let edited = rex.chrome.caret(app.picture, w.scene)
      let caret: Option<rex.model.Area> = if !app.active { .None } else if edited.is_some() { edited } else { app.caret() }

`rex.chrome.pointer` answers `.Text` over a text being edited. Nothing to do for it.

## 6. A narrow switcher

    pub narrow: bool = false    // of rex.chrome.List: 340 wide instead of 420, details at the right edge

- `rex/panels/listing.blood`, the frame of `.Sessions`, handed on by `Picker.list`:

      .Sessions => Frame { title: "Go to a session or tab", empty: "There are no sessions yet.", narrow: true }

## 7. An icon for every row of a menu

A menu shows icons when every row has one, and none otherwise. New in `rex.chrome.Icon`: `Paste`, `SelectAll`, `Clear`, `Retry`, `MoveUp`, `MoveDown`, `MoveLeft`, `MoveRight`.

- `rex/panels/palette.blood`, `icon_of`:

      .Paste => .Paste, .SelectAll => .SelectAll, .ClearPane => .Clear, .ReconnectHost { .. } => .Retry,

- `rex/panels/menus.blood`: `.Retry` for Reconnect, `.MoveUp` and `.MoveDown` for a tab in the sidebar, `.MoveLeft` and `.MoveRight` for one on top.

## Changed in `rex.look`

Only `rex.chrome` read these, so no caller has to change.

| Before | Now |
| --- | --- |
| `PaletteMetrics.edge_fade` | `Metrics.scroll: ScrollMetrics { edge_fade, thumb, thumb_inset, thumb_least }` |
| `TextStyles.sidebar_session` | `TextStyles.popup_heading` |
| `SidebarMetrics.tabs_label_height` | gone |
| `SidebarMetrics.tab_indent` 14, `guide_x` 10 | 24, 17 |
| | `SidebarMetrics.row_button` 24 |
| `SettingsMetrics.row` 40, `row_with_help` 48 | `row` 44 at least, `row_padding` 11 |
| | `Palette.danger_button: DangerButton`, `Palette.segments: Segments` |
| | `Palette.text_selection(p, fill: Rgb) -> Rgb`, the selection in a field that is filled with `fill` |

The selection of every theme has at least 4.5:1 against its text and can be told from the background, so `Theme.selection` and `text_in_selection` differ from the published ones where those didn't.

## The demo

The patch gives `rex/chrome-demo` the scenes that this work was judged by: floating panes, a menu about a pane, long and light questions, many sessions, three hosts with one offline, the sidebar closed, tips, a scrolled palette and the window at 480 × 320. A tip needs two calls of `settle` with times half a second apart.

## Left to decide

- "Float Pane" in the menu of a floating pane puts it back among the others. Its header button says "Put back in the layout". The menu could say that too, in `rex/panels/menus.blood`.
- The app renames in a dialog. The chrome can also edit a name in its row (`Tab.editing`, `Session.editing`), with everything of step 4.
- The preedit text of an input method isn't shown in a panel's field.
