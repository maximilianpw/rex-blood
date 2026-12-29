# Development

You need Nix with flakes, on x86-64 Linux with AVX2 or on a Mac with Apple silicon. The flake pins everything else: Blood 0.0.26,
libghostty-vt, Lua 5.1 and the window libraries.

## Build and run

```sh
nix build                 # ./result/bin/rex-blood
nix run . -- --help
nix run . -- attach       # one terminal of a session, in this terminal
```

`nix build` sees only the files Git knows. Run `git add` on a new file first.

## Work on the code

```sh
nix run .#vendor          # once, and after a change in patches/ or of Blood's version
nix develop
```

`vendor` copies Blood's own packages into `std/` and `pkg/`, with the patches in `patches/` applied. Git ignores
both. Don't edit them: the next `vendor` replaces them, and `nix build` never looks at them.

`nix develop` opens a shell with Blood in it. Its `BLOOD_CC` is a C compiler that knows where the libraries are
(`nix/blood-cc.nix`, and `nix/blood-cc-darwin.nix` on a Mac). Outside this shell, Blood builds its window toolkit without windows and says nothing.

## Try a change

Don't try a change on the Rex server that you work in. This starts another one:

```sh
tools/test-server.sh
```

It needs the `rex` command. The server has its own home directory, config and socket, all in one new folder in `/tmp`.
Ctrl+C stops it, ends its sessions and deletes the folder.

The script prints a command that opens a window on this server. Run it in a second terminal, in the shell of
`nix develop`. It looks like this:

```sh
XDG_CONFIG_HOME=… XDG_STATE_HOME=… XDG_DATA_HOME=… blood run --dev rex.app.main -- --server ADDRESS
```

`blood run` builds rex-blood first. The variables keep the window away from your own config, state and themes.

- For one terminal without a window, put `attach` in front of `--server`. Ctrl+] leaves it.
- rex-blood's config is `config/rex-blood/config.toml` in the folder. The window follows it while it runs.
- Rex's own config is `home/.config/rex/init.lua` in the folder. After a change, run `rex config reload` in one of the
  server's terminals. There `rex` talks to this server. Elsewhere, use `rex -S ADDRESS`.
- What you build with `blood` doesn't find the fonts that the package brings. It uses the ones installed on your
  computer, so text can look different. For the right fonts, put `nix run . --` in place of
  `blood run --dev rex.app.main --`.

## Check your work

In the shell of `nix develop`:

```sh
blood check rex           # types and ownership
blood lint rex            # has to end with 0 findings
blood test rex            # or one package, such as rex/wire
blood test rex -k "reads every accepted form"   # every test with this text in its name
blood show rex.wire.Endpoint.parse --callers    # who uses a function or a type, before you change it
blood run --dev rex.app.main -- check-config docs/examples/init.lua
blood build rex.app.main -o .build/rex-blood
```

Name `rex` every time. Without it Blood checks and tests its own packages too. `nix fmt .` formats the Nix files with
alejandra. Blood has no formatter.

## Before you push

```sh
nix flake check -L
```

It builds the package, runs `blood check`, `blood lint` and `blood test` on `rex`, counts the files of each folder,
compares what `rex/native` says about C with the headers of libghostty-vt and Lua, follows the links in the docs, and
tries the Home Manager module. The tests have no display, no network and an empty home directory there. They have fonts
and a software GPU, so they can draw a window that is never shown. Tangled runs the same command for pushes to `main`
and for pull requests.

`nix/checks.nix` has the checks. This runs one of them: `nix build .#checks.x86_64-linux.test -L`.
On a Mac it is `aarch64-darwin`.

The check tries only the system it runs on, so a change that both have needs a run on each. Tests press the keys of the
system they are on through `keys_here`. Those that spell out Linux's keys or need its kernel begin with
`@target(os: "linux")`. Security software on a Mac can hold each new connection for up to a second, even one to the same
computer: a test waits for it with `pass_dial` and `pass_loopback`, and counts no rounds.

## Make a release

A release is a signed tag on Tangled, with its notes as the message. The branch `release` is at the newest one, for
people who [install it as a flake](../README.md#install).

1. Change the version in `nix/package.nix` and `rex/app/main.blood`. The build stops when they differ.
2. Push `main` and wait until `tangled pipeline list` says `success` for that commit.
3. Write the notes into a file: what is new for the person who uses it, and what they have to change.
4. `git tag -s v0.1.0 -F NOTES COMMIT`, then `git push origin v0.1.0`.
5. Try it: `nix run 'git+https://tangled.org/maximilian.pw/rex-blood?ref=refs/tags/v0.1.0' -- --version`
6. Move the branch: `git push origin 'v0.1.0^{commit}:refs/heads/release'`. Don't make a `jj` bookmark for it, because
   `jj tug` could move that one too.

Never move a tag that was pushed. Make a new version instead.

## Where a file goes

A folder with a `package.blood` is a package. Any other folder only sorts the files of its package: Blood doesn't look
at it, so moving a file into one changes no code.

- When `NAME.blood` has a folder `NAME/` beside it, start in the file. The folder has the parts, so
  `rex/client/panes.blood` is about panes and `rex/client/panes/clipboard.blood` about one thing that they do.
- Name a file or a folder after its topic. There is no `utils`, `helpers` or `common`: such a function belongs beside
  the type that it is about.
- A folder has at most 25 files, without tests. `nix flake check` counts them.
- Split a file because it has two topics, not because it is long.
- Make a new package only for code that needs other packages or rights than the code around it.

## Names and tests

The word in front of a declaration says who uses it:

- `pub`: other packages.
- No word: other files of its package.
- `priv`: its file, and the tests of that file.

Blood enforces less. It lets the whole package use what is `priv`, and other packages what has no word. Only
a `priv` method, and a dot call on a `priv` type, stay in their file, so what tests call that way has no word.

Fields, cases and match arms on a line of their own end with a comma, because Blood has no formatter to settle it.

In `rex/client`, `i` is the place of a host in `c.hosts`, `j` that of a session, `k` that of a tab, and `p` that of a
pane in `c.panes`. `now` is a time in nanoseconds that callers pass in, so a test can choose it.

The tests of `NAME.blood` are in `NAME_tests.blood` beside it. What several test files of a package share is in its
`support_tests.blood`. The `fake_server_tests.blood` of `rex/client`, `rex/link` and `rex/transfer` is a Rex server made
up for the tests, and `rex/desktop/fake_session_bus_tests.blood` a D-Bus session.

## Change the config

A new setting needs a field in `Config`, a line in a `walk_` function in `rex/config/settings.blood`, a row in
`rex/panels/settings/settings_pages.blood`, a row in [config.md](config.md) and a line in both files of
`docs/examples`. The tests say what is missing. It works in TOML and in Lua then, because one piece of code reads both.

A new default shortcut, and a new setting that a shortcut can change, need a row in [shortcuts.md](shortcuts.md).

The functions that a config in Lua can call are in `rex/native/lua_prelude.blood`, and what their calls mean is in
`rex/config/lua_calls.blood`. `rex/config` calls no C, so a test that runs Lua belongs in `rex/native` or in
`rex/app/config`.

## Add an action

It needs a case of `Command` (`rex/keys/command.blood`) and a row in `rex/keys/catalogue.blood`, which also puts it into
the palette. `blood check rex` then names each `match` that has to know it, but not those that end with `_`. So nothing
complains when you forget these:

- What it does goes into `Client.perform` when the client can do it alone, `panel_for` when it opens a panel,
  `Screen.run` when one terminal can do it alone, and `App.run_window_command` otherwise.
- `is_about_focus` in `rex/client/keys/typed_ahead.blood` takes it for an action on the focused pane.
- `icon_of` in `rex/panels/lists/palette.blood` gives it no icon.

## Take a feature out

1. Search for its name, as in `grep -rn fill_padding rex docs README.md`. That shows the setting or the action, the code
   behind it and the pages that have it.
2. Delete where it begins: the field in `Config`, the case of `Command` with its row in `rex/keys/catalogue.blood`, or
   the call that draws it. `blood check rex` then names each place that still uses it. `blood show --callers` doesn't
   know fields and cases of an enum. Go on until it says `ok: check`.
3. `blood lint --dead rex` lists the functions, types and constants that nothing uses any more, and those that only
   tests use. Without `--dead` it doesn't. Always there are `lua_alloc`, which C calls, with its `MOST_MEMORY`, and the
   stand-ins of the tests, such as `Rex.Memory`.
4. `blood test rex` fails while a setting is still in `docs/examples` or `rex/keys/setting_actions.blood`, a shortcut
   still in `rex/keys/defaults.blood` or either of them in the tables of [shortcuts.md](shortcuts.md).
5. Search for the name again, because nothing complains about these:
   - a field that is set and never read, and a case of an enum that is never made
   - a row in [config.md](config.md), [nix.md](nix.md) or [the README](../README.md)
   - the row in [parity.md](parity.md), which becomes `missing` when the official client has the feature, and the
     number of actions in [Settings](parity.md#settings) there

A config that still has the setting gets the message "There is no such setting.", and the rest of it counts. The same
goes for a `state.toml` that has it, because somebody changed it in the app: rex-blood says so once, keeps a copy as
`state.toml.broken`, and goes on with the rest.

## Change Blood's packages

Each file in `patches/` begins with a sentence or two on what it does, and they apply in the order of their names:
the window, fonts and the GPU, the terminal view and `pkg/vt`.
[Decision 7](decisions/0007-patched-window-library.md) says why there are any.

Several patches touch the same lines, so let Git carry a change through the later ones. In a folder outside the
checkout, make one commit of each patch:

```sh
top=$PWD blood=$(mktemp -d)
cp -R --no-preserve=mode $(nix build .#blood.src --no-link --print-out-paths)/{std,pkg} $blood
cd $blood && git init && git add -Af && git commit -m Blood
for patch in $top/patches/*.patch; do
  git apply "$patch" && git add -Af
  { basename "$patch"; echo; sed '/^diff --git/,$d' "$patch"; } | git commit -F -
done
```

Change a commit with `git rebase -i`, or add one. Its title is the file name of the patch, and the text below becomes
the first lines of the patch. Then write the patches again:

```sh
rm $top/patches/*.patch
for one in $(git rev-list --reverse HEAD | tail -n +2); do
  file=$top/patches/$(git log -1 --format=%s $one)
  { git log -1 --format=%b $one; git show --no-ext-diff --format= $one; } > "$file"
done
```

`git add` them in the checkout and run `vendor`. The C code of the Wayland protocols isn't in the patches:
`nix/blood-packages.nix` makes it from the pinned wayland-protocols, and a new protocol needs a line there.

## Change Blood's version

Make the commits of [the patches](#change-bloods-packages) first, with the old version. Then:

1. Change `version` and the two hashes in `nix/blood.nix`. With an empty `hash`, `nix build .#blood` says the right one.
2. Change `toolchain` in `workspace.blood`.
3. In the folder with the commits, start `git rebase -i --root` and mark the first commit with `edit`. Replace its
   `std` and `pkg` by the new ones, from `nix build .#blood.src` in the checkout. Then `git add -Af`,
   `git commit --amend` and `git rebase --continue`. Git stops at each patch that no longer applies. Where Blood now
   does the same itself, keep Blood's code and make the patch smaller, or leave it out.
4. Run Blood's own tests, `blood test pkg/ui` and `blood test pkg/vt`, with the patches and without. Some fail without
   them too, so only a new failure counts.
5. Write the patches again and run `vendor`.

If your Git has a merge driver of its own for all files, such as mergiraf, turn it off with
`git -c core.attributesFile=/dev/null rebase`. Mergiraf changes the line ends in one of Blood's tests.

## Change libghostty-vt's version

Change `version`, `tag` and `hash` of `libghostty-vt` in `flake.nix`. With an empty `hash`, `nix build` says the right
one. `nix flake check` compares the numbers in `rex/native` with the new headers.
