# Integrating wt-client3

Delete this file after the merge. The branch passes the gate by itself. The patch at the end holds what belongs to
files that this branch doesn't own (`rex/link`, `app.blood`, `notices.blood`, `window_run.blood` and tests). To apply it:

```sh
sed -n '/^```diff$/,/^```$/p' INTEGRATE.md | sed '1d;$d' | git apply --3way
```

## Files of others that changed here

- `rex/panels/palette.blood`: an icon for each new command, as `icon_of` names them all. The count in
  `palette_tests.blood` grew by one.
- `rex/panels/settings.blood`: rows for the three new settings, as a test wants every setting on a page. The count in
  `settings_tests.blood` is 45.
- `rex/panels/support_tests.blood`: `TabRow.message` is `says` now.
- `rex/app/app_tests.blood`: one test looks for the paste itself, because focus events are sent as `block.event` too.

## rex.client

- `Effect.Withdraw { spot }` is new: the notification about that pane no longer matters. `effects.blood` does it.
- `Closing` has two more cases, `Tabs` and `Panes`. A `match` on it needs them.
- `Client.report()` and `Client.server_versions()` are what the debug info and the version command copy.
- `Client.minimized() -> Vec<MinimizedRow>` is new: `layer`, `name`, `word` and `says` of each floating layer that was
  put away.
- `Client.needs_you()` no longer counts the tab on show, so the chip in the bar always leads somewhere.
- `Client.show` with a block goes to the session that has the block now.
- `HostRow` has more, all with defaults:
  - `address`, as in the config.
  - `was_online` and `trouble`, the reason it is away. Both stay while it is connecting again.
  - `word` and `waiting`, which sum up its sessions for a folded host.
- `SessionRow.unread` counts tabs. `TabRow.unread` and `TabRow.muted` are new.
- `TabRow.message` is now `says`. `TabRow` and `PaneRow` have `says`, `app` and `since`. `since` is on the clock that
  `App.compose(now)` gets, and 0 means unknown. `says` is empty when `notifications.show_in_tabs` is off. `app` is not.
- `Client.panes()`, `hosts()` and notifications name a tab after its program and folder when only the shell set its title.
- Something that closed and can come back is said in an `Effect.Say`, with the shortcut in force.

## rex.model, rex.wire, rex.config and rex.keys

- `tab_title(label, pane, generated)` has a third argument, and `PaneName` has `home` and `weak_title`.
- `StatusBook.block(id)` is now `blocks(ids)`, and `StatusBook.replace` and `PaneStatus.replace` take the records that an event
  told about since. `StatusBook.set_time`, `StatusBook.mark_unread`, `Word.asks`, `Activity.since`, `Activity.unread` and
  `keep_even(before, after)` are new. A notification names its tab.
- `read_title` returns a `Title`. `Program`, `TitleChanged` and `ProgramChanged` have more fields, all with defaults.
  `is_shell`, `read_version` and `ServerVersion` are new.
- `tabs.prefer_generated_titles`, `tabs.closing_last` and `panes.autobalance` are new settings. `client.remote_control` is on
  unless the config says otherwise.
- `State` has `folded_hosts`, `activity_only` and `toolbar`. `commands.blood` writes them. The patch reads them in `App.new`.
- `Command` has fifteen more cases. A `match` that names them all needs an arm for each. `ROWS` has 120 rows.

## What rex/app/picture.blood and rex/chrome still have to do

1. `minimized_rows`: go through `a.client.minimized()` and pass on `word` instead of `.None`.
2. A host that is `.Connecting` with `was_online` is reconnecting. Without it, it is connecting for the first time. Show
   `trouble` as the reason in both cases, in the sidebar's note and on the empty stage. The host's name stays beside it.
3. Offer Retry while connecting too. `Act.Reconnect` works then once the patch is in.
4. A folded host shows `HostRow.word`, or `waiting` as a number.
5. Draw `says`, `app` and `since` of tabs and panes, a mark for `unread`, and a quiet look for `muted`.
6. Pick a tab's icon by `app` first and then by `programs`.

## The patch

- `Machine.command(.Reconnect)` starts over when the last attempt still waits.
- `Notices`: an error goes after 15 seconds. `take_back(text)` takes back what is no longer true, and
  `App.report_problems` uses it once the config is fixed or has another mistake.
- `App.new` takes the bar, the activity filter and the folded hosts from `state.toml`.
- `Info.desktop` is new, and `Files.info` fills it in and therefore needs `std.sys.Env`. The debug info has it.

```diff
diff --git a/rex/app/app.blood b/rex/app/app.blood
index e532f59..2a6aea8 100644
--- a/rex/app/app.blood
+++ b/rex/app/app.blood
@@ -72,6 +72,8 @@ pub struct App {
     /// The sidebar lists only what has a status, on every host.
     activity: bool = false
     notices: Notices
+    /// What a notice says about the config file, or empty.
+    complaint: str = ""
     /// Which pane each desktop notification is about.
     announced: Vec<(str, rex.client.Spot)> = []
     title: str = ""
@@ -94,6 +96,8 @@ pub struct Info {
     version: str
     /// What servers call this window. They hear it once, when it opens.
     client_name: str
+    /// The kind of desktop, such as "wayland GNOME", or empty.
+    desktop: str = ""
 }
 
 /// What a window starts from.
@@ -137,6 +141,10 @@ pub fn App.new(move start: Start, look: rex.screen.Look, now: u64) -> App needs
         info: start.info
         server: start.server
     }
+    app.bar = app.state.toolbar ?? true
+    app.activity = app.state.activity_only ?? false
+    let folded = app.state.folded_hosts.clone() ?? []
+    app.folded = [row.host for row in app.client.hosts() if folded.contains(row.address)]
     app.client.set_colors(wire_colors(app.config, app.theme), now)
     app.client.set_focused(true, now)
     app.report_problems(now)
@@ -287,10 +295,12 @@ pub fn App.set_config(mut a: App, move file: rex.config.Parsed, now: u64) needs
 }
 
 fn App.report_problems(mut a: App, now: u64) {
+    a.notices.take_back(std.mem.take(mut a.complaint))
     let problems = problem_lines(std.path.file_name(a.info.config_path) ?? a.info.config_path, a.config_file)
     if problems.is_empty() { return }
     let more = if problems.len() > 1 { " There are ${problems.len()} problems; Settings lists them all." } else { "" }
-    a.notices.add("${problems[0]}$more", .Warning, now)
+    a.complaint = "${problems[0]}$more"
+    a.notices.add(a.complaint, .Warning, now)
 }
 
 /// The desktop turned light or dark.
diff --git a/rex/app/app_tests.blood b/rex/app/app_tests.blood
index e3d1ad1..afa7c02 100644
--- a/rex/app/app_tests.blood
+++ b/rex/app/app_tests.blood
@@ -181,6 +181,30 @@ test "a config file with a mistake says where and keeps the last good value" {
         d.app.compose(d.now)
         assert d.app.config.font.size == 12.0
         assert d.app.picture.notices.any({ n => n.text.starts_with("config.toml:1:13: font.size") })
+        d.app.set_config(read_config(d.app.config_file, .Text("font.size = 13")), d.now)
+        d.app.compose(d.now)
+        assert d.app.picture.notices.is_empty()
+    }
+}
+
+test "a message about an error goes by itself, later than another" {
+    let notices = Notices.new()
+    notices.add("Saved.", .Success, 0)
+    notices.add("It broke.", .Error, 0)
+    assert notices.deadline() == .Some(6 * SECOND) && notices.expire(6 * SECOND)
+    assert notices.rows().len() == 1 && notices.deadline() == .Some(15 * SECOND)
+    assert notices.expire(15 * SECOND) && notices.rows().is_empty()
+}
+
+test "a window opens with the bar, the filter and the folded hosts of the last one" {
+    provide { rex.link.Rex.Memory(), rex.desktop.Desktop.Memory() } {
+        let start = Start {
+            config_file: a_config(""), dark: true, width: 1000.0, height: 640.0, server: .Some(.Unix { path: "/run/rex.sock" })
+            state: rex.config.State { toolbar: .Some(false), activity_only: .Some(true), folded_hosts: .Some(["unix:///run/rex.sock", "unix:///gone"]) }
+            info: Info { config_path: "", config_writable: false, state_path: "", version: "0", client_name: "desk" }
+        }
+        let app = App.new(move start, a_look(), SECOND)
+        assert !app.bar && app.activity && app.folded == [app.client.hosts()[0].host]
     }
 }
 
diff --git a/rex/app/commands.blood b/rex/app/commands.blood
index 92012ed..b4eeb23 100644
--- a/rex/app/commands.blood
+++ b/rex/app/commands.blood
@@ -92,6 +92,7 @@ priv fn App.debug_info(a: App) -> str {
         "Cell: ${a.look.cells.cell_w} by ${a.look.cells.cell_h}"
         "Settings in the config file: ${a.config_file.set.len()}, problems in it: ${a.config_file.problems.len()}"
     ]
+    if !a.info.desktop.is_empty() { lines.push("Desktop: ${a.info.desktop}") }
     lines.append_move(a.client.report())
     std.text.join(lines, "\n")
 }
diff --git a/rex/app/files.blood b/rex/app/files.blood
index 274c165..64cda1e 100644
--- a/rex/app/files.blood
+++ b/rex/app/files.blood
@@ -261,8 +261,13 @@ fn client_name(config: rex.config.Config) -> str needs { std.sys.Env } {
     config.client.label.clone() ?? (std.sys.Env.hostname() catch { std.sys.IoError { .. } => "rex-blood" })
 }
 
-fn Files.info(f: Files, client_name: str) -> Info needs { std.sys.Fs } {
-    Info { config_path: f.paths.config.clone(), config_writable: is_writable(f.paths.config), state_path: f.paths.state.clone(), version: VERSION, client_name: client_name.clone() }
+fn Files.info(f: Files, client_name: str) -> Info needs { std.sys.Fs, std.sys.Env } {
+    let session = std.sys.Env.var_non_empty("XDG_SESSION_TYPE") ?? ""
+    let desktop = std.sys.Env.var_non_empty("XDG_CURRENT_DESKTOP") ?? ""
+    Info {
+        config_path: f.paths.config.clone(), config_writable: is_writable(f.paths.config), state_path: f.paths.state.clone(), version: VERSION
+        client_name: client_name.clone(), desktop: std.text.strip_prefix("$session $desktop", " ") ?? "$session $desktop"
+    }
 }
 
 /// False for a link into the Nix store. A file that isn't there yet can be written.
diff --git a/rex/app/notices.blood b/rex/app/notices.blood
index 1d0a3b1..c9318af 100644
--- a/rex/app/notices.blood
+++ b/rex/app/notices.blood
@@ -1,19 +1,20 @@
 namespace rex.app
 
-priv struct Shown { id: u64, text: str, tone: rex.chrome.Tone, until: Option<u64> }
+priv struct Shown { id: u64, text: str, tone: rex.chrome.Tone, until: u64 }
 
 /// Short messages in a corner of the window.
 struct Notices { priv shown: Vec<Shown>, priv next: u64 }
 
 priv const STAYS: u64 = 6_000_000_000
+priv const ERROR_STAYS: u64 = 15_000_000_000
 /// More than are drawn, so that a burst can't grow without bound.
 priv const MOST: u64 = 8
 
 fn Notices.new() -> Notices { Notices { shown: [], next: 1 } }
 
-/// Shows `text` for a while. An error stays until it is closed.
+/// Shows `text` for a while, an error for longer.
 fn Notices.add(mut n: Notices, text: str, tone: rex.chrome.Tone, now: u64) {
-    let until: Option<u64> = if tone == .Error { .None } else { .Some(now + STAYS) }
+    let until = now + if tone == .Error { ERROR_STAYS } else { STAYS }
     if n.shown.find_index({ s => s.text == text }) is .Some(i) {
         n.shown[i].until = until
         return
@@ -25,16 +26,19 @@ fn Notices.add(mut n: Notices, text: str, tone: rex.chrome.Tone, now: u64) {
 
 fn Notices.close(mut n: Notices, id: u64) { n.shown.retain { s => s.id != id } }
 
+/// Takes back what is no longer true.
+fn Notices.take_back(mut n: Notices, text: str) { n.shown.retain { s => s.text != text } }
+
 fn Notices.deadline(n: Notices) -> Option<u64> {
     let first: Option<u64> = .None
-    for s in n.shown { first = earliest(first, s.until) }
+    for s in n.shown { first = earliest(first, .Some(s.until)) }
     first
 }
 
 /// True when one went away.
 fn Notices.expire(mut n: Notices, now: u64) -> bool {
     let before = n.shown.len()
-    n.shown.retain { s => (s.until ?? std.u64.MAX) > now }
+    n.shown.retain { s => s.until > now }
     n.shown.len() != before
 }
 
diff --git a/rex/app/window_run.blood b/rex/app/window_run.blood
index e79ffde..683b463 100644
--- a/rex/app/window_run.blood
+++ b/rex/app/window_run.blood
@@ -54,7 +54,7 @@ pub fn run_window(server: Option<rex.wire.Endpoint>, paths: Paths) -> u8
 }
 
 priv fn live(mut window: Window, mut files: Files, server: Option<rex.wire.Endpoint>, client_name: str)
-    needs { ui.WindowHost, ui.LinuxHost, rex.link.Rex, rex.desktop.Desktop, std.sys.Clock, std.sys.Fs, std.sys.Stdio }
+    needs { ui.WindowHost, ui.LinuxHost, rex.link.Rex, rex.desktop.Desktop, std.sys.Clock, std.sys.Env, std.sys.Fs, std.sys.Stdio }
 {
     let config = rex.config.apply(files.parsed.config, files.parsed.set, files.state)
     let dark = config.appearance.mode != .System || is_desktop_dark()
diff --git a/rex/link/machine.blood b/rex/link/machine.blood
index 44f5171..6220184 100644
--- a/rex/link/machine.blood
+++ b/rex/link/machine.blood
@@ -203,7 +203,14 @@ pub fn Machine.command(mut m: Machine, move command: Command, now: u64) {
         .Input { pane, id, request } => if m.is_live(pane) { m.call(id, request, now) } else { m.answer(id, .Err(.NotSent)) },
         .Attach { pane, session, block } => m.attach(pane, session, block, now),
         .Detach { pane } => m.detach(pane, now),
-        .Reconnect => if m.control.phase is .Waiting { .. } | .Stopped { m.dial_control(now) },
+        .Reconnect => match m.control.phase {
+            .Online { .. } => {}
+            .Waiting { .. } | .Stopped => m.dial_control(now),
+            .Dialing { .. } | .Greeting { .. } | .Bootstrapping { .. } => {
+                m.drop_control(now)
+                m.dial_control(now)
+            }
+        },
     }
 }
 
diff --git a/rex/link/machine_tests.blood b/rex/link/machine_tests.blood
index 01ae0dc..0da7a87 100644
--- a/rex/link/machine_tests.blood
+++ b/rex/link/machine_tests.blood
@@ -140,6 +140,22 @@ test "a host that goes silent is given up and found again" {
     }
 }
 
+test "trying again starts over at once, also while the last attempt still waits for an answer" {
+    provide { rex.native.Snapshots.Plain } {
+        let w = world(peer([]))
+        while !(w.machine.control.phase is .Greeting { .. }) { w.advance(SECOND / 100, 100_000) }
+        for socket in mut w.peer.sockets { socket.deaf = true }
+        w.machine.command(.Reconnect, w.now)
+        let begun = w.now
+        while !w.online { w.run(1) }
+        assert w.now - begun < SECOND
+        assert !w.log.any({ e => e is .Host { state: .Waiting { .. }, .. } })
+        let before = w.machine.control.socket
+        w.machine.command(.Reconnect, w.now)
+        assert w.machine.control.socket == before
+    }
+}
+
 test "leaving closes every socket with a goodbye" {
     provide { rex.native.Snapshots.Plain } {
         let w = world(peer(["block:a"]))
```
