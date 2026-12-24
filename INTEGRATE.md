# Integrating wt-chrome3

Delete this file after the merge. The branch passes the gate by itself: every new field has a default, so nothing else has
to change for it to build. What makes the new parts show anything lies in files that this branch doesn't own, and is in
patches in `/tmp/rb-chrome3-shots`. Take one of the two ways, not both.

**On this branch alone:** `git apply --3way /tmp/rb-chrome3-shots/integrate.patch`.

**Together with the others:**

1. Merge `wt-panels3` and `wt-client3` with panels3's two patches, as its `INTEGRATE.md` says.
2. Merge `wt-chrome3`, then `wt-host2`. Only `INTEGRATE.md` conflicts.
3. `git apply --3way /tmp/rb-chrome3-shots/integrate-merged.patch`. It does what `integrate.patch` does, on client3's
   `says`, `app`, `since`, `unread`, `muted`, `HostRow.word` and `Client.minimized()` instead of fields of its own, and
   does the points 1, 2, 3, 5 and 6 of client3's list for the picture.
4. `git apply --3way /tmp/rb-chrome3-shots/see-through.patch`. These are host2's edits of `rex/app` and `rex/screen`. Leave
   out its hunks for `rex/chrome`: this branch draws that now, and differently.
5. client3's own patch is separate from all of this. Without it the button "Try again" does nothing while a host connects.

The result of steps 1 to 4 is the clone `/tmp/rb-chrome3-fresh`, and it passes the gate.

## What changed for callers

`rex.chrome`, all of it pure and driven by `rex/app/window.blood`:

- `spot_at(scene, x, y) -> Spot` says what a press on the panes takes hold of: `Chrome`, `Edge { id, side }`,
  `Divider { index }`, `Header { id }`, `Pane { id }` or `Nothing`. `pulled(area, side, dx, dy, least)` is a floating layer's
  area after its edge was dragged, and `Side.pointer()` is the shape for it. This needs `Scene.layers`, and `Divider.layer`
  for a border inside a floating layer.
- `peek(mut memory, mut scene, pointer, held, now) -> bool` fills `Scene.peeking`, the pane whose header is out over its
  terminal. Call it after every event. `true` means that the picture changed. `held` keeps it as it is during a drag.
- `settle` has a last argument `extend`, whether Shift is down. A click in a field then goes on with its selection.
- `Memory.deadline()` covers spinners and headers too. `Memory.put_off(until)` is for a window that can't present now.
- `Icon.named(name) -> Option<Icon>` reads the names that a script gives.
- `Header.on_hover` marks a header that takes no room. `rex.look.HeaderMode.Hover` is the mode for it, and `height_of`
  returns 0 then, except for floating panes.
- `Intent.Reorder { id, before }`: `before` can be the ID of a session now, when a tab was let go on one. Only sessions with
  `takes_tabs` are offered.

What `Scene` can say now:

| Field | Meaning |
|---|---|
| `Bar.needy` | The names that the chip's tip lists |
| `Tab.working`, `Session.working`, `Host.working`, `Minimized.working` | A spinner instead of a word |
| `Tab.message`, `Session.message` | What the program says, for the tip |
| `Tab.unread`, `Tab.muted` | A mark, and a quiet look |
| `Host.word` | The word of a folded host |
| `Sidebar.activity_button`, `Sidebar.activity` | The ID of the button that turns the view on and off, and the view itself when it is on: `Activity { orders, groups, empty }`. An order is picked with `Intent.Pick` |
| `Row.subtitle`, `Row.ending` | A second line, and quiet text at the far end |
| `List.asker`, `Confirm.asker`, `Entry.asker` | The other computer that asks |
| `Scene.tinted` | Icons of programs in colour |
| `Scene.still` | Nothing moves, for people who want less motion |
| `Scene.composing` | What an input method is putting together, drawn underlined at the caret of the open panel |
| `Scene.opacity`, `Scene.ground` | How much the window's ground covers, and the terminal's colour |

`opacity` below 1 is only right on a window that is see-through. On an opaque one it leaves black, so pass 1 when
`set_transparent` returns false. The bar, the sidebar and the ground of the panes are see-through then. Menus, panels,
tips, notices and capsules stay solid.

## What the patches do outside this branch

- `rex/app/input.blood`: presses, drags and the pointer's shape come from `spot_at`, so every edge and corner of a
  floating layer can be pulled, a header can be dragged, and a tab can be dropped on a session. The app keeps the text of an
  input method in `App.composing`.
- `rex/app/activity.blood` is new: the rows of the activity view, by priority or by session.
- `rex/app/commands.blood`: the chip goes to a pane that waits, and from there to the next.
- `rex/client`: `Client.needy()` lists the panes that wait. `TabRow.doing` is what a tab does whatever the settings let it show.
- `rex/config`: `panes.headers = "hover"`, with its row in the settings, and Rune's `on_hover` is imported as that.
- `rex/desktop`: `Event.MotionChanged { reduced }`, from the desktop portal's `reduced-motion`.
- `rex/panels`: "Put Back in the Layout" instead of "Float Pane" on a floating pane (`Facts.floating`).
- Only in `integrate.patch`, because panels3 has it already: the second line, the ending, the icon and the host in the
  question of a script.

## Decided here, and easy to change

- A double click on a pane's header renames it, as before. It doesn't zoom.
- A header on hover comes out after 90 ms in the top 14 points of a pane and goes 220 ms after the pointer has left. The
  first line of text stays reachable below that band. It appears without a slide.
- Spinners turn ten steps a second, and one step a second in a window that nobody sees. On this machine that is 3% of a
  core in sight and 0.3% out of sight.
- A question names its host only when that isn't this computer. The activity view does the same.
- Corners show the up and down arrow, because `ui` has no diagonal pointer.
- "By session" in the activity view is forgotten when the window closes. `State` has no field for it.
- A menu can be 320 points wide instead of 260, so that its longest row fits.
