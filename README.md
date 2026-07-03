# ccshots

**See the images Claude Code writes — a cross-project inline image feed for iTerm2.**

![ccshots showcase](docs/ccshots_showcase.png)

---

## Why

When you run several [Claude Code](https://claude.com/claude-code) sessions at once —
one per project, each in its own iTerm2 pane — CC constantly writes image files to
disk: renders, screenshots, plots, QA contact sheets. But you never *see* them. CC's
full-screen TUI owns the pane and swallows iTerm2's inline-image escape codes, so an
`imgcat` never actually paints inside the CC session.

`ccshots` sidesteps the TUI entirely: it watches the **filesystem**, not the terminal.
The instant any image lands on disk it streams into one dedicated, labeled feed — no
matter which pane or which CC session produced it. Each render is captioned and prints
its absolute path, so a **Cmd-click opens the full-resolution file in Preview** when you
need to inspect for real.

Two ways to use it:

- **`ccwatch` / `ccwatchall`** — a live feed pane that renders each new image the instant
  it's written.
- **`ccshots [min] [max]`** — an on-demand gallery: the newest images from the last N
  minutes, on request.

---

## Requirements

- **iTerm2** — this is iTerm2-only. It relies on iTerm2's proprietary inline-image
  protocol; it will not render in Terminal.app, tmux, VS Code's terminal, etc.
- **iTerm2 Shell Integration + Utilities** — provides the `imgcat` command used to
  paint images. Install via **iTerm2 → Install Shell Integration**, then open a
  **new** pane so `imgcat` is on your `PATH`.
- **`fswatch`** — only needed for the live watcher (`cc-image-watch.sh`):

  ```sh
  brew install fswatch
  ```

  The on-demand `ccshots` command uses plain `find` and needs no `fswatch`.

---

## Install

Clone anywhere and run the installer:

```sh
git clone https://github.com/legions-dialect6s/ccshots.git ~/projects/ccshots
cd ~/projects/ccshots
./install.sh
```

`install.sh` is idempotent. It installs `fswatch` (via Homebrew if present), makes the
scripts executable, and appends a single `source .../ccshots.zsh` line to your
`~/.zshrc` only if it isn't already there. It derives its own path, so it works
wherever you cloned the repo.

Then **open a new terminal** (or `source ~/.zshrc`) and the commands are live. Inline
rendering needs iTerm2 + Shell Integration (**iTerm2 → Install Shell Integration**),
which provides `imgcat`.

Prefer to wire it up by hand? Just add one line to `~/.zshrc` (never commit your whole
`~/.zshrc` — it collects secrets):

```zsh
source ~/projects/ccshots/ccshots.zsh
```

---

## Usage

```zsh
ccshots          # snapshot: newest ~15 images from the last 60 min, inline
ccshots 600 30   # widen the window: last 600 min, up to 30 images
ccwatch          # live feed: every new image under ~/projects as it lands
ccwatchall       # live feed incl. Claude Code scratchpads (/private/tmp/claude-501)
show <file>      # render a single image inline (falls back to `open`)
reveal <file>    # reveal a file in Finder (selected)
```

`ccshots` is the one-shot catch-up; `ccwatch` / `ccwatchall` are the always-on panes —
leave one running in its own iTerm2 pane. Each section below has the details.

![ccshots live feed](docs/ccshots_showcase2.png)

---

## `ccshots [minutes] [max]` — on-demand snapshot

Renders the **newest** images modified in the last N minutes (default `60`) across all
projects under `~/projects` (override with `CC_PROJECTS`), each labeled with its
absolute path. Capped at `max` images (default `15`, newest first) so a busy session
can't flood the pane — run it whenever you want to catch up.

```zsh
ccshots         # newest ~15 from the last 60 minutes
ccshots 120     # last 2 hours
ccshots 600 30  # last 10 hours, up to 30 images — a full session's worth
```

```zsh
CC_PROJECTS=~/work ccshots 60   # scan a different root
```

It skips `.git`, `node_modules`, `.venv`, `dist`, and `.next` directories, and if
nothing matches it just says so.

There's also a one-off helper, `show <file>`, which inlines a single image in iTerm2
(or falls back to `open` in the default app for non-images). It's deliberately **not**
named `cat` — shadowing a core Unix command is cute until it breaks a pipe at 3am.

---

## `ccwatch` / `ccwatchall` / `cc-image-watch.sh` — live feed

A dedicated pane that renders every new image the moment it lands. Each render gets a
timestamped caption and, on its **own line, the full absolute path** — so you can
Cmd-click it in iTerm2 to open the real file. Start it in its own iTerm2 pane and leave
it running.

- **`ccwatch`** watches `~/projects`.
- **`ccwatchall`** watches `~/projects` **and** Claude Code's scratchpad
  (`/private/tmp/claude-501`), so you also catch images CC writes to temp dirs.

Or call the script directly to scope it or add your own roots:

```sh
ccwatch                                      # alias: watch ~/projects
ccwatchall                                   # ~/projects + CC scratchpads
./cc-image-watch.sh                          # same as ccwatch, run directly
./cc-image-watch.sh ~/projects/moldforge     # scope to one project
./cc-image-watch.sh ~/projects /private/tmp/claude-501   # add CC scratchpads
```

```sh
CC_IMG_WIDTH=800px ./cc-image-watch.sh       # bigger renders (default 500px)
```

It excludes `.git`, `node_modules`, `.venv`, `.next`, and `dist`, and de-dupes
repeated write events so a single file isn't rendered twice.

Caveat: it shows **every** image written — a 42-frame bake will scroll 42 images past
you. If a run floods the pane, scope the watcher to a single project or subfolder.

---

## Limitations (read these)

- **Inline images are ephemeral.** What `imgcat` paints lives only in your terminal's
  scrollback. Scroll far enough, clear the pane, or close the tab and it's gone —
  there's no gallery, no history, no re-render. `ccshots` is a *viewer*, not an archive.
- **For real inspection, open the actual file.** Inline renders are downscaled
  (default 500px wide) and pixel-approximate — fine for "did it work / which one do I
  want," useless for detail. The watcher prints each image's absolute path on its own
  line so you can **Cmd-click** it to open the real file (or run `open <path>` /
  `show <path>`). Treat the feed as an index that points you at files worth opening
  properly.
- **Cmd-click needs Semantic History configured.** For Cmd-click on a path to open the
  file, set iTerm2 → **Settings → Profiles → Advanced → Semantic History** to
  **"Open with default app"** (per profile). Otherwise iTerm2 may try to open the path
  as a URL or do nothing.
- **iTerm2 only.** No Terminal.app, no tmux, no VS Code terminal, no SSH-into-Linux.
  The inline-image protocol is iTerm2-specific, and `imgcat` comes from its shell
  integration.
- **It watches files, not CC itself.** It renders any image that appears under the
  watched roots, whoever wrote it — CC, a build step, a screenshot tool. That's the
  point (it's how it dodges the TUI), but it means noisy directories are noisy.

---

## License

MIT — see [LICENSE](LICENSE).
