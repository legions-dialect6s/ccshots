# ccshots

**A cross-project inline image feed for Claude Code in iTerm2.**

When you run several [Claude Code](https://claude.com/claude-code) sessions at once —
one per project, each in its own iTerm2 pane — CC happily writes image files to disk
(renders, screenshots, plots, contact sheets). But you never *see* them: CC's
full-screen TUI captures the pane and swallows the iTerm2 inline-image escape codes,
so `imgcat`-style output never actually paints inside the CC pane.

`ccshots` sidesteps that entirely. Instead of trying to render inside the TUI, it
watches the **filesystem** and streams every new image into one dedicated, labeled
feed pane. Because it keys off files landing on disk — not terminal output — it
catches images no matter which pane or which CC session produced them.

Two tools ship here:

- **`ccshots [minutes]`** — an on-demand gallery: dump every image modified in the
  last N minutes across all your projects, labeled by project-relative path.
- **`cc-image-watch.sh`** — a live watcher: a dedicated pane that renders each new
  image the instant it's written.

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

Clone anywhere and source the aliases from your `~/.zshrc`:

```sh
git clone https://github.com/legions-dialect6s/ccshots.git ~/projects/ccshots
```

Add one line to `~/.zshrc` (never commit your whole `~/.zshrc` — it collects secrets):

```zsh
source ~/projects/ccshots/ccshots.zsh
```

Open a new pane (or `source ~/.zshrc`) and the `ccshots` and `show` functions are live.

---

## `ccshots [minutes]` — on-demand gallery

Renders every image modified in the last N minutes (default `30`) across all projects
under `~/projects` (override with `CC_PROJECTS`), sorted and labeled by
project-relative path. Controllable, no flood — run it whenever you want to catch up.

```zsh
ccshots         # last 30 minutes
ccshots 120     # last 2 hours
ccshots 600     # last 10 hours — a full session's worth
```

```zsh
CC_PROJECTS=~/work ccshots 60   # scan a different root
```

It skips `.git`, `node_modules`, `.venv`, and `dist` directories.

There's also a one-off helper, `show <file>`, which inlines a single image in iTerm2
(or falls back to `open` in the default app for non-images). It's deliberately **not**
named `cat` — shadowing a core Unix command is cute until it breaks a pipe at 3am.

---

## `cc-image-watch.sh` — live feed

A dedicated pane that renders every new image across all projects the moment it lands,
labeled with a timestamp and project-relative path. Start it in its own iTerm2 pane
and leave it running.

```sh
./cc-image-watch.sh                          # watch ~/projects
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
  want," useless for detail. In iTerm2, **Cmd-click** the labeled path to open the file
  in Preview (or run `open <path>` / `show <path>`). Treat the feed as an index that
  points you at files worth opening properly.
- **iTerm2 only.** No Terminal.app, no tmux, no VS Code terminal, no SSH-into-Linux.
  The inline-image protocol is iTerm2-specific, and `imgcat` comes from its shell
  integration.
- **It watches files, not CC itself.** It renders any image that appears under the
  watched roots, whoever wrote it — CC, a build step, a screenshot tool. That's the
  point (it's how it dodges the TUI), but it means noisy directories are noisy.

---

## License

MIT — see [LICENSE](LICENSE).
