# 9. One way to close things

**Choice.** Everything that closes a pane, a tab or a session goes through `rex.client.Closing`: shortcut,
palette, menu, the button on a tab, and actions the server asks for. It names what it closes by host, session
and ID when it asks, and closes exactly that.

**Alternatives.** Let each place ask and send its own request, as the first version did.

**Strongest objection.** One more type between a button and a request.

**Why.** Astra's review found the ways that differed: a confirmation could close what had become active in the
meantime, and closing a background tab switched to it first. A wrong close ends someone's running program, so
there is one place to get right and to test.
