# Integrating wt-client2

It merges into `wt-core` as of 17e9820 without a conflict. `rex/app/commands.blood` and `effects.blood` are
already adapted, and `rex/app/commands_tests.blood` is a new file. This file can go once the list under
"What `rex/app` still has to do" is done.

## What `rex/app` still has to do

1. **`picture.blood`, `App.facts`**: fill two new fields. `Facts` is built there, not in `commands.blood`.

   ```
   bindings: a.client.bindings()
   client_name: a.info.client_name.clone()
   ```

   Until `bindings` is filled, the settings and the panels go by the shortcuts of `commands`, as before.
   Until `client_name` is filled, a client without a name is shown as "This computer's name".
2. **`files.blood`, `Files.label`**: it reads only `config.toml`, so the name that the settings page saves in
   `state.toml` has no effect, and without a name servers are told "window". The settings page and
   `docs/config.md` promise the computer's name. Take the label of
   `rex.config.apply(f.parsed.config, f.parsed.set, f.state)`, else the host name. Give the same text to
   `Identity.label` and to `Info.client_name` (a new field), once at the start: servers hear it only then.
   `main.blood` has the same gap for `rex-blood attach`, whose default is "terminal".
3. **`input.blood`, `App.point`**: with `panes.focus_follows_mouse`, call `a.client.hover(pane, now, mut effects)`
   and carry the effects out, instead of `a.focus(pane, now)`. `focus_pane` claims the pane, which resizes it
   for its owner. That is finding 13, and it isn't fixed in the window before this line changes.
4. **`input.blood`, `App.press`**: while a panel is open, a release returns early. Give it to the client, or the
   pane that got the press never hears that the key went up:

   ```
   if press.released {
       let _ = a.client.press(press, rex.keys.Context { copy_mode: true }, now, mut effects)
       a.carry_out(move effects, now)
       return
   }
   ```

   The client sends a release only to the pane that has the key down, and never claims the pane for it.
5. **`input.blood`, `App.take_hold`**: call `a.focus(pane, now)` on every press on a pane, also when it has the
   focus. A click on the focused pane then ends the wait for a new pane, and typing goes where the person
   clicked. The client does this for a click that goes to the program (`Client.mouse`), but it can't see one that
   only selects text.

I tried `bindings` of 1, and 3, 4 and 5, on a copy: it builds and the tests of `rex/app` pass. Nobody has used
them in a window yet.

## rex.client

| Before | Now | What callers do |
|---|---|---|
| `Client.confirm_for(command) -> Option<Confirm>` | `Client.question(what: Closing) -> Option<Confirm>` | Get `what` from `Client.closing(command)`, or name it. |
| `Client.close_tab(window, now, effects)` | `Client.close(what: Closing, now, effects)` | Closes a pane, tab or session on any host, and nothing else if that has gone. |
| `Client.run(.ClosePane)` and the like closed at once | They push `Effect.Close(what)` | Ask `question`, then call `close`. `App.close` in `commands.blood` does both. |
| | `Client.closing(command) -> Option<Closing>` | What `.ClosePane`, `.CloseTab`, `.CloseSession` or `.Close` means now. |
| | `enum Closing { Pane(Spot), Tab { host, session, window }, Session { host, session } }` | |
| | `Effect.Close(Closing)` | New case. It also comes from custom actions, other programs and what was typed ahead. |
| `Effect.Window` also carried the close commands | It never does | Nothing to ask there any more. |
| | `Client.focus_spot(spot, now, effects) -> bool` | Turns to a block, terminal or not. False when it has gone: then don't run the command. |
| | `Client.hover(pane, now, effects)` | See 3 above. |
| | `Client.bindings() -> Vec<rex.wire.Binding>` | See 1 above. |
| `CommandRow` | `closes: Option<Closing>`, and `title` ends in "…" when more is asked first | Nothing. Key hints show the same title. |
| `SessionRow`, `TabRow` | `asks: bool` | For a menu or a tooltip that says "Close Tab…". |
| `Client.press` with a release returned `.Sent` | It returns `.Taken` | Nothing, unless a caller counted releases. |
| `Client.diagnostics()` | Also has a shortcut of `config.toml` whose action nobody has, with its line | Nothing. |

`Client.paste` and `Client.write` return true when the text waits for a pane that is opening. They used to send
it to the old pane.

## rex.panels

| Before | Now | What callers do |
|---|---|---|
| `Does.CloseTab { .. }`, `Does.CloseSession { .. }` | `Does.Close(rex.client.Closing)` | `App.close(what, now)`. |
| `Does.Confirmed(.Run(.CloseSession))` | `Does.Confirmed(.Close(what))` | `Client.close(what)`, without asking again. |
| `Facts` | `client_name: str = ""` | See 2 above. |
| `Panels.confirm` stacked equal questions | An equal question replaces the open one | Nothing. |

## rex.link, rex.wire

Unchanged.
