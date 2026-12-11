# CLAUDE.md

This is the repository's main instruction file. `AGENTS.md` is a symlink to it for Codex.

My Claude Code / agent skills collection. Three sources, three install paths — keep all three
in sync with `README.md` whenever a skill is added, removed, or renamed.

## Skills

### Custom (`custom/*`, real files, linked into installed Claude Code and Codex CLIs and `~/.agents`)

| Skill          | What it does                                                            |
| -------------- | ---------------------------------------------------------------------- |
| `paper-writing`| Academic paper writing/revising — framing, abstract/intro, figures, rebuttals. |
| `latex-rules`  | LaTeX conventions — packages, typography, math macros, booktabs/siunitx, cleveref. |
| `python-rules` | Python conventions — uv/ruff/pyright, modern syntax, loguru, tests.    |
| `slidewriting` | Talk decks via the Slidewriting method — storyboard, action titles, framing, real slides; gated per step. |
| `papis-latex`  | papis-driven `.bib` generation for LaTeX projects — export + filter-cited, Makefile, `papis bibtex` traps. |
| `grilling`     | Grills the user on a plan in small themed rounds, 💡 suggestion per question. Adapted from mattpocock/skills (MIT, `LICENSE` in folder). |
| `wait-what`    | Re-pitches a message that didn't land ("what?", "huh?"). Adapted from mattpocock/skills (MIT, `LICENSE` in folder). |

### Third-party (`skills-lock.json`, installed globally via `npx skills`)

| Skill                 | What it does                                                   |
| --------------------- | ------------------------------------------------------------- |
| `marimo-notebook`     | Authoring marimo notebooks in reactive-cell format.           |
| `anywidget-generator` | Scaffolds anywidget interactive components for marimo.        |
| `jupyter-to-marimo`   | Converts a Jupyter `.ipynb` into a marimo `.py` notebook.     |
| `find-skills`         | Finds an existing skill for a task.                           |
| `analyze-results`     | ML experiment results — stats, comparison tables, insights.   |
| `openscad`            | Parametric 3D CAD with OpenSCAD — design, STL reconstruction, print export. |
| `frontend-design`     | Pushes past generic UI toward distinctive frontends.        |
| `humanizer`           | Strips AI-sounding tells from prose so writing reads as human. |
| `karpathy-guidelines` | Karpathy's guidelines to cut common LLM coding mistakes.    |
| `ponytail` (+ `ponytail-audit`/`-debt`/`-gain`/`-help`/`-review`) | Forces the laziest solution that works, plus its audit/debt/gain/review variants. |
| `tufte-chart` / `tufte-critique` | Tufte data-viz principles for making and critiquing plots. |

`openscad` carries local patches in `~/.agents/skills/openscad`: its Python scripts got PEP 723
headers (`#!/usr/bin/env -S uv run --script`), the `*-stl-*.sh` scripts call `$PY`
(`uv run --with trimesh …  python`) instead of `python3`, and `SKILL.md` invokes the scripts with
`uv run`. Upstream assumes system-wide `pip3 install trimesh …`, which this machine does not have
and should not get. **A full `./install.sh` run updates global skills and overwrites these
patches when `openscad` changes upstream** — re-apply them after an update.

### Plugins (`plugins.sh`, `claude plugin install`)

Only plugins that need Claude Code machinery live here now. The skill-bearing
"plugins" (ponytail, tufte-vdqi, humanizer, frontend-design,
andrej-karpathy-skills) moved to the third-party table above; `plugins.sh`
uninstalls their plugin-store copies so they don't register twice.

| Plugin        | What it does                        |
| ------------- | ----------------------------------- |
| `pyright-lsp` | Pyright language server for Python. |

## Layout

| Path               | What                                                                |
| ------------------ | ------------------------------------------------------------------ |
| `custom/`          | Skills I authored or adapted. Symlinked live into `~/.claude/skills` if `claude` is on `PATH`, and always into `~/.agents/skills`. |
| `CLAUDE.md` / `AGENTS.md` | Repository instructions. Edit `CLAUDE.md`; `AGENTS.md` links to it. |
| `global/agent-instructions.md` | Shared global instructions, linked to `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, and `~/.agents/AGENTS.md` on a full install. |
| `skills-lock.json` | Manifest of third-party skills (name → upstream repo). No files vendored. |
| `plugins.sh`       | Adds/updates the official marketplace; installs and updates the listed plugins; uninstalls the skill-plugins that moved to `skills-lock.json`. |
| `hooks/`           | Hook scripts. Symlinked into `~/.claude/hooks` and registered in `settings.json` by `install.sh`. |
| `tests/`           | Hook checks. `tests/no-ai-attribution.sh` feeds commands to the hook; run it after touching the hook. |
| `LICENSE`          | MIT for the repo. Adapted skills keep their own `LICENSE` with the original author's notice. |
| `install.sh`       | Installs skills for installed Claude Code and Codex CLIs; full installs also update all global skills and set up Claude Code hooks and plugins. |

A plugin lives only in `plugins.sh`, never also in `skills-lock.json` — listing it in both
double-registers it.

## Hooks (`hooks/*`, symlinked into `~/.claude/hooks`)

| Hook                    | Event          | What it does                                              |
| ----------------------- | -------------- | --------------------------------------------------------- |
| `no-ai-attribution.sh`  | PreToolUse/Bash | Denies a `git commit` or `gh pr create`/`edit` whose message contains "claude", "anthropic", "codex", "chatgpt", "openai", or "gpt-…". |

`install.sh` symlinks these and registers them in `~/.claude/settings.json`, matching on the
command string so a re-run never stacks a duplicate and an unrelated `PreToolUse` entry is
left alone.

`no-ai-attribution.sh` enforces the named-provider part of the Git rule in the shared global
instructions linked at `~/.claude/CLAUDE.md`. It exists **because the
prompt rule was not enough** — the model twice followed a harness instruction to append an
attribution trailer despite the ban, the second time in a form no list of known trailer
formats had named. So the check is deliberately literal: it bans the words, not a list of
formats, and refuses a commit message that merely names the `CLAUDE.md` file. Loosening that
with a scrub rule reopens the exact seam it exists to close — if it becomes annoying, weigh
that first.

It checks only the message — `git commit` `-m`/`-F`/`--trailer`/`--author`, `gh pr`
`--title`/`--body`/`--body-file`, heredocs included — so paths elsewhere in the command
(`git add CLAUDE.md`, `cd ~/.codex`) pass. An embedded stdlib-Python step does the parsing
(shlex). Where it cannot pin the message down (unparseable command, `-F -` fed by a pipe, a
message file not written yet) it fails closed to scanning the whole command.

It only sees the message when it is on the command line or in an existing `-F` file. A bare
`git commit` opens an editor and never reaches the hook; a repo `commit-msg` hook covers that.
