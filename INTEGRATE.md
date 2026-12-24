# For whoever merges wt-config3

Everything here compiles and passes without these changes. The first one is needed for finding 5 to be fixed.

## rex/client/keymaps.blood: shortcuts for while Find is open (finding 5)

Today `own_layers` writes `"when":"searching"` into the arguments. That works for rex-blood's own actions only.
A server's action gets an argument it doesn't have. `rex.config` now makes the layers:

```blood
priv fn own_layers(config: rex.config.Config) -> Vec<rex.wire.KeyLayer> { config.shortcuts.layers() }
```

1. Do that and delete `while_searching`. `Table.build` knows the condition from the source of a binding,
   `rex.keys.SEARCH_LAYER`. `add_problem` needs no change if its `OWN_LAYER` becomes `rex.keys.OWN_LAYER`, because
   the name of the second layer begins with it.
2. Then drop the old form in `rex/keys/table.blood`: `|| binding.source == OWN_LAYER` in `Table.build`, and the
   second sentence of the comment on `OWN_LAYER`. Delete the test "the client's own layer can say when among the
   arguments" in `rex/keys/matcher_tests.blood`.
3. The test "the server puts rex-blood's shortcuts together with those of its config" in
   `rex/client/keymaps_tests.blood` looks for `"when":"searching"` in the request. It should look for a layer called
   `rex.keys.SEARCH_LAYER`. Add one where a server's action has `when = .Searching`: it is sent with its arguments
   as written, and its keys go to the pane while Find is closed.

I tried 1, 2 and the first half of 3 in a copy, and the whole suite and the linter pass.

`docs/config.md` and `docs/architecture.md` describe the state after this change.

## rex/client/keymaps.blood: after the local server is gone (finding 8)

`docs/config.md` follows decision 3: without a Rex server on this computer, a host's own keymap counts. The code
keeps the combined one until the next answer. `keys.base` has the host's.

## Words for actions and the keys of a mode

- `Command.title()` in `rex/keys/titles.blood` says what a command does with its arguments, such as "Go to Tab 3".
- `HintNext.Runs` has a new field `title`, so `hint_text` in `rex/app/picture.blood` can be
  `.Runs { title, .. } => title` and need not look through `client.commands()`.
- `Table.mode_rows(mode)` lists the keys of a mode for the hint: keys that do the same are in one row, in the order
  of the config, and what leaves the mode is last, with Escape. `Client.key_state` can use it while nothing is
  typed. `matcher.hints` is still right once a sequence has begun.
- `Table.rows()` is the same for the shortcuts outside any mode, for the page that lists them.
- The title of a server's action comes from the server. Pass it through `rex.model.clean_text` before showing it.

## Changed signatures

| Function | Now | Callers |
|---|---|---|
| `rex.config.reload` | `(last, in_force: Config, text)` | `rex/app/files.blood`, done |
| `rex.config.import_rune` | a third parameter, `own_server: Option<Endpoint>` | `rex/app/importing.blood`, done |
| `rex.app.read_config` | a third parameter with a default, `in_force: Option<Config>` | None have to change |
| `Files.save`, `Files.keep` | also need `std.sys.Clock`. `keep` answers with what there is to say | `rex/app/window_run.blood`, done |
| `rex.config.StateRead` | a new field with a default, `newer` | None have to change |

New in `rex.config`: `Shortcuts.layers`, `State.with_changes`, `hold`. New in `rex.keys`: `bad_arguments`,
`takes_when_as_argument`, `SEARCH_LAYER`, `OWN_LAYER`, `Table.rows`, `Table.mode_rows`, `Command.title`.
