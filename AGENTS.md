# rex-blood

An unofficial desktop client for the Rex terminal multiplexer on Linux and macOS, in Blood 0.0.23.

## Commands

```sh
nix run .#vendor        # once, and after a change in patches/: fills std/ and pkg/
nix develop             # the blood commands need this shell. For a single one: nix develop -c blood check rex
blood check rex
blood lint rex          # has to end with 0 findings
blood test rex/client   # one package. By name: blood test rex -k TEXT
blood show rex.wire.Endpoint.parse --callers   # who uses a function or a type, before you rename or delete it
blood lint --dead rex   # what nothing uses any more, after you deleted something
tools/test-server.sh    # a Rex server to try things on, until Ctrl+C or SIGTERM. It prints how to open a window on it
nix flake check -L      # everything, before a push. Nix sees only files that Git knows
```

Name `rex` in the `blood` commands. Without it they work on Blood's own packages too.

## Layout

- `rex/wire`, `config`, `keys`, `model`, `look`: values in, values out. They touch no file, socket or window.
- `rex/native`: the only package that declares C functions, those of libghostty-vt, Lua and a few others.
- `rex/link`, `desktop`, `transfer`: sockets, each on a thread of its own.
- `rex/client`: what the program knows and decides, without a window.
- `rex/screen`, `chrome`, `panels`: one terminal, what is around it, and what opens over it.
- `rex/app`: the program, which connects the rest. `rex/attach`: `rex-blood attach`, one terminal without a window.
- `std/`, `pkg/`: copies of Blood's packages. [A patch](docs/development.md#change-bloods-packages) changes them.
- [architecture.md](docs/architecture.md): how the parts work together. [development.md](docs/development.md): how to
  [add an action](docs/development.md#add-an-action) or
  [take a feature out](docs/development.md#take-a-feature-out). [rex-protocol.md](docs/rex-protocol.md): what a Rex
  server does.

## Rules

- Leave the Rex server that the person works in alone, and don't read from it. Use `tools/test-server.sh`.
- The server owns sessions and layout. A change is a request, and the window follows the server's next view.
- The UI thread never waits for a socket. Code that knows a protocol gets bytes and the time from a worker or a test.
- Don't trust what a server or a program sends. Give it a limit, and clean its text before a person sees it.
- Tests of `NAME.blood` go into `NAME_tests.blood`. A new setting also needs `docs/config.md` and both `docs/examples`.
- Name files and folders after a topic, never `utils`. [Where a file goes](docs/development.md#where-a-file-goes).
- Write no comment, unless a reader would get the code wrong without it.
- No host names, tokens or terminal contents in code, tests, docs or pictures.
- Docs are short and plain. Each fact is in one place, and other places link to it.
