# Development

You need Nix with flakes on x86-64 Linux, and a CPU with AVX2. The flake pins everything else: Blood 0.0.19,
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
nix run .#vendor          # once, and after Blood's version changes
nix develop
```

`vendor` copies Blood's own packages into `std/` and `pkg/`, with the patches in `patches/` applied. Git ignores
both. Don't edit them: the next `vendor` replaces them, and `nix build` never looks at them.

## Change Blood's packages

Each file in `patches/` begins with a sentence or two on what it does, and they apply in the order of their
names. To change one of Blood's files, copy it first, edit the copy in `pkg/`, and put the output of `diff -u` in a
patch of its own with paths like `a/pkg/ui/window.blood`. Then `git add` the patch and run `vendor` again, which
fails when a patch no longer applies. [Decision 7](decisions/0007-patched-window-library.md) says why there are any.

## Check your work

In the shell of `nix develop`:

```sh
blood check rex           # types and ownership
blood lint rex            # has to end with 0 findings
blood test rex            # or one package, such as rex/wire
blood test rex -k snapshot
blood run --dev rex.app.main -- check-config docs/examples/init.lua
blood build rex.app.main -o .blood/rex-blood
```

Name `rex` every time. Without it Blood checks and tests its own packages too.

The shell sets `BLOOD_CC` to a C compiler that knows where the libraries are (`nix/blood-cc.nix`). Outside
the shell, Blood builds its window toolkit without windows and says nothing.

## Before you push

```sh
nix flake check -L
```

It builds the package, runs `blood check`, `blood lint` and `blood test` on `rex`, compares what `rex/native` says
about C with the headers of libghostty-vt and Lua, and tries the Home Manager module with a config in TOML, with some in Lua
and with some that it has to refuse. The tests have no display, no network and an empty home directory there, but
they have fonts and a software GPU, so a window that is never shown can be drawn. Tangled runs the same command
for pushes to `main` and for pull requests.

## Change the config

A new setting needs a field in `Config`, a line in a `walk_` function in `rex/config/settings.blood`, a row in
`docs/config.md` and a line in both files of `docs/examples`. The tests say what is missing. It works in TOML and in Lua
then, because one piece of code reads both.

The functions that a config in Lua can call are in `rex/native/lua_prelude.blood`, and what their calls mean is in
`rex/config/lua_calls.blood`. Lua is a C library, so only the tests of `rex/native` and `rex/app` run it.

## Change Blood's version

`blood-recipe` in `flake.nix` is nixpkgs' own recipe, at a commit that had 0.0.19. nixpkgs took Blood out again on
23 December 2026, because Blood calls itself pre-alpha, so a newer version needs a recipe in this repository: copy that file to
`nix/blood.nix` and change its version and hashes. Then change `toolchain` in `workspace.blood`, run `nix flake lock` and
`nix run .#vendor`, and repair the patches that no longer apply.

## Change libghostty-vt's version

Change `version`, `tag` and `hash` of `libghostty-vt` in `flake.nix`. With an empty `hash`, `nix build` says the right
one. `nix flake check` compares the numbers in `rex/native` with the new headers.
