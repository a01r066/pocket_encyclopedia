# Specs

One file per feature. Status values: draft → approved → implemented.

## v1.1 — Reading & discovery

Four improvements taken from the strongest patterns in existing reference
apps: a finite daily feed (Wikipedia app's "On this day"), levelled reading
with read-aloud and tap-to-define (Britannica Kids), link previews and a
clean reading layout with a table of contents (Wikiwand). Each is adapted for
a children's/family audience and for this app's guest-first model.

| Spec | Status |
|---|---|
| [Today — a daily feed that ends](v1.1-today.md) | implemented |
| [Reading levels, read-aloud and tap-to-define](v1.1-reading-levels.md) | implemented |
| [Link previews](v1.1-link-previews.md) | implemented |
| [Contents & calm scrolling](v1.1-contents.md) | implemented |

### Out of scope (next)
- Per-locale content (Vietnamese article text).
- Server-side reading history or streaks.
- Editor tooling for scheduling `daily/*` (seed script only for now).
