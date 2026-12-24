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
token works once. What comes of it is the compositor's choice: sway and Hyprland only mark the window as
urgent unless they are told otherwise (`focus_on_window_activation focus` and `misc:focus_on_activate = true`),
KDE and GNOME bring it forward. Say so in docs/config.md, or people think that clicking does nothing.

### When rex-blood itself is started

A launcher puts a token in the environment. Between `Window.open` and the first `present`:

```blood
if std.sys.Env.var("XDG_ACTIVATION_TOKEN") is .Some(token) { let _ = host.activate(token) }
```

The new window then opens on the workspace where it was started and gets the focus. Don't hand that variable on to
programs that rex-blood starts: the token is used up.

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
