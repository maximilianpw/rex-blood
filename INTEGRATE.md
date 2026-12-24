# Integrating wt-panels3

This branch is complete by itself: it builds, and every check passes. Nothing opens Go to Anything, the folder browser
or Diagnostics by keyboard yet, because the commands and shortcuts are in packages of other people. Two patches do that
part. Both are in `/tmp/rb-panels3`, and everything in them is also described below.

1. Merge `wt-panels3`, then `git apply --3way /tmp/rb-panels3/integrate.patch`. It passes all checks on this branch,
   and `wt-chrome3` at 3abeff9 merges with it without a conflict.
2. Merge `wt-client3`. At 1363b2d five files conflict. In all of them two sides added lines to one list, and both sides
   stay: `rex/client/{able,commands}.blood`, `rex/keys/{command,defaults}.blood` and `rex/panels/palette.blood`. `ROWS`
   then has 122 entries and `PLAIN` 82.
3. Make the edits under "After wt-client3".
4. `git apply --3way /tmp/rb-panels3/after-merge.patch`, for what needs both other branches.

A trial merge of the three branches at those commits, with both patches, passes the check, the lint, the build and all
966 tests. It is the clone `/tmp/rb-panels3/fresh`.

## What changed for callers

`rex.panels`

- `Panels.ask(host, prompt, facts)` was `ask(prompt)`. `host` is the one in `Effect.Ask`. The question says whose it is
  when that host isn't this computer.
- `Panels.ended(call_id) -> Option<str>` returned nothing before. It is the title of a question that was still open, and
  the window then says that nobody waits for the answer.
- `Facts.problems` is a `Vec<Problem>` instead of a `Vec<str>`. `Problem { what, place, key }` keeps the shortcut and the
  file apart from the sentence.
- New in `Facts`, each with a default: `places` is `Client.places()`. `versions` has each host's name with the Rex it runs.
- New: `Panels.open_go_to()`, `Panels.open_diagnostics()`, `Panels.browse(inserts, facts, mut does) -> bool` and
  `Panels.folder_read(ask, result, mut does)`.
- New in `Does`: `GoTo(Spot)`, `ReadFolder(FolderAsk)`, `ChangeFolder { pane, path }` and `InsertPath { pane, path }`.
- The settings have a page more, Diagnostics, before About. Up and Down now move over the rows and no longer over the
  pages; Tab and Shift+Tab change the page.

`rex.client`

- New: `Client.places()`, `Client.read_folder(ask, now, mut effects)`, `Client.change_folder(pane, path, now, mut effects)`
  and `Client.insert_path(pane, path, now, mut effects)`.
- New `Effect.Folder { ask, result }`, the answer to `read_folder`. It goes to `Panels.folder_read`.
- New `CommandRow.schema`, the JSON Schema of the arguments that a custom action has to be asked for.
- `Client.tick` and `Client.deadline` look after `folder_changes`: `cd` is typed 150 ms after Ctrl+C.

`rex.wire`

- New: `Folder`, `FolderEntry`, `FolderState`, `read_folder`, `is_first_program` and `ask.list_folder`.
- New with a default: `PromptItem.icon` and `Prompt.filter`.

`rex.chrome`

- New with a default: `List.placeholder` and `Settings.focused`.
- Nothing in the window uses `Control.Theme` any more, only the demo. A row of it in a section with other rows is as high
  as an ordinary row, and the card lies over its neighbours. So the theme rows are buttons with the theme's name now.

The branch already has the least that `rex/app` needs to build: the new cases in `App.perform` and `App.carry_out`, and
`places` and `problems` in `App.facts`.

## What integrate.patch does

- `rex/keys/command.blood`: the commands `GoToAnything` (`pane.go_to`, "Go to Anything…") and `OpenDiagnostics`
  (`client.diagnostics`, "Diagnostics").
- `rex/keys/defaults.blood` with its test and the table in `docs/config.md`: Alt+P is `pane.go_to` and no longer the
  palette, which keeps Ctrl+Shift+P and Alt+Shift+P. New are Alt+Shift+, for `client.diagnostics`, Alt+Shift+G for
  `pane.go_to_directory` and Ctrl+Alt+I for `pane.insert_path`.
- `rex/client/able.blood`: Go to Directory and Insert Path need a terminal. The two new commands can always run.
- `rex/client/commands.blood` and `ahead.blood`: the four commands go to the window.
- `rex/client/palette.blood`: a custom action that needs arguments is listed, with `schema` filled.
- `rex/client/actions.blood`: `cleaned` keeps the icon of an item.
- `rex/app/commands.blood`: the window's own commands open the panels above.
- `rex/panels/palette.blood`: icons for the two commands.
- `rex/wire/read.blood` with its test: reads the icon of an item, and `value` of a pick as `filter`.
- `rex/chrome/popup.blood`: an empty field shows `List.placeholder`.
- `rex/chrome/settings.blood` and `settle.blood`: the row in `Settings.focused` has a background and scrolls into sight.

## After wt-client3

- `rex/client/places.blood`: `s.status.block(block.block_id)` is `s.status.blocks([block.block_id.clone()])`,
  `s.pane_name(block)` is `s.pane_name(block, c.naming(i))`, and `s.pane_facts(block.block_id)` is
  `s.pane_facts(block.block_id, c.hosts[i].home)`.
- `rex/client/performed.blood`, `Purpose.is_deed`: `.Folders(.Change { .. })` is a deed and `.Folders(.Read(_))` isn't.

`wt-client3` puts the rows for `panes.autobalance`, `tabs.prefer_generated_titles` and `tabs.closing_last` on the settings
pages itself. They merge without a conflict and need nothing.

## What after-merge.patch does

- `rex/app/picture.blood`: `versions: a.client.server_versions()` in `App.facts`. The Hosts page and the report of
  Diagnostics then show each server's version and API revision.
- `rex/client/choosing.blood`: the client's own questions carry host 0, which is nobody's. With the first host of the list
  they could say that they come from another computer.
- `rex/panels/questions.blood` and `picker.blood`: the asking host goes to `asker` instead of the title, `subtitle` to the
  second line and `detail` to the far end of a row, and `rex.chrome.Icon.named` takes the place of `icon_named`.

## Worth knowing

- Go to Directory presses Ctrl+C and Enter only when the program in front is the one that the terminal was started with.
  Rex calls a running shell script `bash`, just like a shell at its prompt, so in any other shell the command is only
  typed, and a notice asks the person to press Enter.
- `App` says "Settings lists them all" when a config has several problems. It could name Diagnostics.
