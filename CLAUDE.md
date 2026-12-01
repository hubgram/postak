# Postak

Turns a Telegram channel into a personal AI chat list. `/new` in the channel (or its discussion group) creates a post; the post's comment thread is the chat, Postak streams replies there and names the post after the first reply. Built on aiogram 3 and any OpenAI-compatible endpoint. Published to PyPI as `postak` (also usable as a library: `Postak(...).attach(dp)`). Under active development; APIs, commands and storage may change.

## Layout

- `postak/` — the package (hatchling build, `py.typed`, Python >= 3.10)
  - `__main__.py` entry point (`postak` console script): loads `.env`, builds `Settings`, `OpenAIGenerator`, the store, runs polling
  - `app.py` `Postak` class and dispatcher wiring; `handlers.py` Telegram handlers; `commands.py` the `/postak` admin commands
  - `conversation.py` thread history and memory; `generation.py` LLM streaming; `rendering.py` Markdown to Telegram; `titling.py` auto titles
  - `access.py` per-scope access rules; `channels.py` + `registry.py` served channels and their discussion groups
  - `config.py` `Settings.from_env()` and prompt constants
  - `store/` `base.py` (protocols, `window_messages`), `memory.py` (`InMemoryDialogStore`), `sqlite.py` (`SqliteDialogStore` via aiosqlite); `create_store(url)` picks one from `DATABASE_URL`
- `tests/` — stdlib `unittest` tests (`test_*.py`), one per module; stub generators, in-memory store
- `docs/images/` — README screenshots. `README.md` is the user-facing doc and the PyPI long description.
- `.env.example` — template for `.env` (gitignored). Do not read or print `.env`.

## Working on it

- uv owns the project: `uv sync` to install (creates `.venv`), `uv run <cmd>` to run inside it, `uv add` / `uv add --dev` for dependencies. Never `pip install`.
- `just` is the entry point: `just sync`, `just dev` (`uv run postak`, needs a filled `.env`), `just test`, `just lint`, `just fmt`.
- Tests: `just test` runs `python -m unittest discover -s tests` (pytest is not a dependency; the suite is plain unittest). Keep tests offline: stub the generator, use `InMemoryDialogStore` or a `:memory:` SQLite URL.
- Lint: ruff (`line-length = 100`, `target-version = py310`, rules E/W/F/I/UP/B/SIM/C4) plus mypy (`check_untyped_defs`). pyright is not configured; mypy is the type checker here. Keep the code valid on Python 3.10 (no 3.11+ only syntax or stdlib).
- Keep README's configuration table and admin-command list in sync when adding env vars or `/postak` subcommands.

## Environment variables

`Settings.from_env()` in `postak/config.py`; `.env.example` is the template:

- `BOT_TOKEN` (required), `LLM_MODEL` (required)
- `TARGET_CHANNEL_ID` comma-separated channel ids; may be empty if `POSTAK_ADMINS` is set and admins add channels at runtime
- `LLM_ENDPOINT` (OpenAI API if empty), `LLM_API_KEY` (`not-needed` default)
- `DATABASE_URL` default `sqlite+aiosqlite:///postak.db`, or `:memory:`
- `HISTORY_WINDOW` (20), `POSTAK_ADMINS` comma-separated user ids

## The database file

The default store is SQLite at `./postak.db` (plus `-journal` / `-shm` / `-wal` side files) in whatever directory the bot runs from. It holds real conversations and access rules. `.gitignore` excludes `*.db`, `*.db-journal`, `*.db-shm`, `*.db-wal`; never commit one, never `git add -f` it, and do not open it with anything that writes while the bot is running. Tests must use `:memory:` or a temp path.

## Git

- Two clones (laptop and Mac mini), nothing shared on disk. One branch per task; never edit the same branch on both machines at once. `git pull` rebases, first push needs no flags, merge through `gh pr`, force-push only with `--force-with-lease`.
- Release metadata lives in `pyproject.toml` (`version`, classifiers, `only-include` for the sdist); bump it only when cutting a release.

## Tooling

- `justfile` (targets above), `.mise.toml` (python 3.12), `pyproject.toml` for ruff/mypy config and dependencies.
- Machine roles and the two-clone git rules: `~/.claude/skills/machines/SKILL.md`. Python conventions (uv, ruff, pytest, type checking): `~/.claude/skills/py-backend/SKILL.md`; this repo differs in that it is a SQLite-backed library/bot with no compose stack and a unittest suite.
