# Aeron’s Homebrew Tap

A personal [Homebrew](https://brew.sh) tap for things I build or other folks have no
formulae for.

## Formulae

- [`memlite-mcp`](https://github.com/Aeron/memlite-mcp): a local-only MCP server and CLI for persistent, searchable agent memory
- [`sklz`](https://github.com/Aeron/sklz): a command-line tool for managing agent skills
- [`spwd`](https://github.com/Aeron/spwd) — a command-line utility to generate unique identifiers (UUID, ULID, ObjectId)

## Usage

Install a formula directly:

```sh
brew install aeron/tap/<formula>
```

Or tap first, then install by name:

```sh
brew tap aeron/tap
brew install <formula>
```

Or via a `Brewfile`:

```ruby
tap "aeron/tap"
brew "<formula>"
```
