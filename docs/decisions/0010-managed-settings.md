# 10. A setting in config.toml can't be changed in the app

**Choice.** `config.toml` always wins over the state file. In Settings, a setting that comes from it is marked
Managed and can't be changed there. Commands that change the view, such as the font zoom or hiding the
sidebar, still work: they last until the window closes.

**Alternatives.** Let the state file win; write to `config.toml`.

**Strongest objection.** Someone who pins `sidebar.open` finds that the button works today and is forgotten
tomorrow.

**Why.** The file is often a read-only link into the Nix store, so writing to it can't work, and a state file
that wins would make an edit to the configuration do nothing for no visible reason. Leaving a setting out of
`config.toml` is how to have the app remember it, and the documentation starts with that.

Shortcuts follow the same rule one by one, not as a whole list: a shortcut that `config.toml` binds is managed,
and all the others can be changed in the app. A list that is managed as a whole would lock every shortcut for
someone who binds a single one in the file.
