-- rex-blood reads this file from ~/.config/rex-blood/init.lua and never writes it.
-- It says the same as config.toml beside it: every setting is here once, and apart from hosts and shortcuts the values
-- are the defaults, so you can delete whatever you don't want to change. The settings behind a -- have no default of
-- their own, and the line above each says what happens without it.

rex.set("font", {
  family = "Maple Mono NF",
  size = 14.5,
  weight = 500,
  -- 300 more than weight, up to 900.
  -- bold_weight = 800,
  fallbacks = {},
  line_height = 1.0,
  ligatures = true,
})

rex.set("appearance", {
  mode = "system",
  dark_theme = "catppuccin-mocha",
  light_theme = "merino-light",
  terminal_theme = "follow_window",
  background_opacity = 1.0,
  improve_contrast = true,
})

rex.set("sidebar", {
  open = true,
  width = 236,
  idle_in_activity = true,
})

rex.set("tabs", {
  position = "sidebar",
  icon_count = 1,
  icon_color = "never",
  new_tab_directory = "inherit",
  prefer_generated_titles = true,
  closing_last = "close_session",
  fill_width = false,
})

rex.set("panes", {
  density = "compact",
  headers = "always",
  padding = 8,
  -- The same as padding.
  -- padding_vertical = 8,
  fill_padding = true,
  fade_inactive = true,
  -- In a light theme 0.92.
  -- inactive_opacity = 0.6,
  fade_inactive_headers = true,
  fade_headers_in_inactive_window = true,
  highlight_active = false,
  highlight_color = "accent",
  focus_follows_mouse = false,
  autobalance = true,
})

rex.set("notifications", {
  show_in_tabs = true,
  show_working_in_tabs = false,
  desktop = true,
  blocked = true,
  error = true,
  done = true,
  working = false,
  program_messages = true,
  sounds = true,
  sound_volume = 1.0,
  bell = true,
})

rex.set("clipboard", {
  copy_on_select = false,
  trim_paste = true,
  write = "allow",
  read = "ask",
})

rex.set("terminal", {
  cursor_style = "block",
  cursor_blink = "off",
  cursor_force = false,
  -- 2, and 1.5 for the outline of a block.
  -- cursor_thickness = 2,
  scroll_multiplier = 1.0,
  ctrl_scroll_resizes_font = true,
  links_open_apps = "ask_first",
  images = true,
  bold_is_bright = false,
  trusted_links = {},
  links_open_files = "ask_first",
  recent_paths = true,
  -- Your shell.
  -- startup_command = "fish --private",
})

rex.set("closing", {
  confirm = "if_program",
  undo = "1m",
})

rex.set("client", {
  -- The name of the computer.
  -- label = "desk",
  remote_control = true,
  local_rex_config = true,
})

rex.host{
  label = "Build machine",
  endpoint = "http://build.example:7297",
  remote_control = false,
}

rex.set("shortcuts", {
  replace_defaults = false,
  show_hints = true,
})

-- Frees Ctrl+K for the program in the pane, whatever rex-blood or Rex uses it for.
rex.unbind("ctrl+k")
-- Frees it from one action only.
rex.unbind("ctrl+tab", "client.tab.next_global")

rex.bind("alt+t", "client.tab.new")
rex.bind("ctrl+b>d", "pane.split", { direction = "down" })
-- Only while Find is open.
rex.bind("alt+g", "client.find.next", nil, { when = "searching" })

-- Keys that an exclusive mode doesn't bind do nothing while it is on. Otherwise they do what they always do.
rex.mode("resize", { exclusive = true })
rex.bind("alt+r", "client.mode.enter", { name = "resize" })
rex.bind("resize/h", "pane.resize", { direction = "left" })
