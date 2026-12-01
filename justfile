# Postak — `just` is the single entry point. Run `just` to list targets.

default:
    @just --list --unsorted

# Install dependencies (uv)
sync:
    uv sync

# Run the bot locally; reads .env from the current directory
dev:
    uv run postak

# Tests (unittest suite under tests/; extra args go to unittest)
test *args:
    uv run python -m unittest discover -s tests {{args}}

# ruff check + ruff format --check + mypy (the type checker configured in pyproject.toml)
lint:
    uv run ruff check .
    uv run ruff format --check .
    uv run mypy postak

# Format and apply safe ruff fixes
fmt:
    uv run ruff format .
    uv run ruff check --fix .
