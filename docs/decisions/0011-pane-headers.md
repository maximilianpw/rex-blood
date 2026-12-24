# 11. When a pane has a header

**Choice.** With `panes.headers = "auto"`, every pane of a split has one in both densities, a lone pane has
none, and a floating pane always has one, because it is moved by its header.

**Alternatives.** No headers when compact, as Rex Rune does and as we first had it; a frame around the focused
pane instead.

**Strongest objection.** Each header takes space from a terminal, and compact is for people who want rows.
Someone who comes from Rex Rune with compact panes sees headers they didn't have.

**Why.** In the official client the density and the headers are two settings, and compact makes headers lower.
Without one, nothing says which program or folder a pane belongs to (Neon, from comparing pictures).
`client.pane_headers.toggle` switches them, and `panes.headers = "hidden"` leaves them out for good.
