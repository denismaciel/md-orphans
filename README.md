<p align="center"><img src="assets/logo.png" width="260" alt="Three linked documents"></p>

# md-orphans

Find Markdown files nobody links to. Keep documentation discoverable.

```text
$ md-orphans
docs/deployment.md: unlinked; add a reference from docs/README.md
```

Written in Go. Parses Markdown into an AST with [Goldmark](https://github.com/yuin/goldmark) and its [wiki-link extension](https://github.com/abhinav/goldmark-wikilink) — no regex parsing.

## Install

Requires Git and Go 1.22+:

```sh
go install github.com/denismaciel/md-orphans@v0.1.0
```

Or run directly with Nix:

```sh
nix run github:denismaciel/md-orphans
```

With [pre-commit](https://pre-commit.com/#golang), add to `.pre-commit-config.yaml`:

```yaml
repos:
  - repo: https://github.com/denismaciel/md-orphans
    rev: v0.1.0
    hooks:
      - id: md-orphans
        # args: [--reachable]
```

Then run `pre-commit install` and `pre-commit run md-orphans --all-files`. The hook scans the entire repository on every commit, including after file deletions.

## Quick start

```sh
md-orphans                              # scan the current Git repository
md-orphans --reachable                  # also catch disconnected link cycles
md-orphans --root README.md --root INDEX.md
md-orphans --exclude 'vendor/**' --json /path/to/repo
```

By default, every Markdown file must have an incoming link from another Markdown file, with `README.md` as the sole implicit entry point. Self-links do not count. With `--reachable`, every document must be reachable by following links from an entry point; missing or excluded entry points fail with an error.

## Configuration

Save repository defaults in `.md-orphans.toml`:

```toml
roots = ["README.md"]
exclude = ["**/AGENTS.md", "vendor/**", "generated/**"]
```

- `--root` and `--exclude` append to the configuration file; providing any root replaces the implicit `README.md` default.
- Exclusions use slash-separated globs with `**` matching across directories. Excluded files neither require nor provide links.
- Pass `--config FILE` for an alternate path, or `--no-config` to ignore config files. Unknown fields in config files are errors.

### CLI options and exit codes

Options may appear before or after the optional `[path inside repository]` argument:

| Flag | Description |
| --- | --- |
| `--root PATH` | Entry-point document allowed to have no incoming link (repeatable) |
| `--exclude GLOB` | Exclude a repository-relative glob supporting `**` (repeatable) |
| `--config FILE` | Config path relative to repository (default `.md-orphans.toml`) |
| `--no-config` | Ignore the configuration file |
| `--reachable` | Require every document to be reachable from an entry point |
| `--json` | Emit a sorted JSON array of `{path, suggested_parent}` objects |
| `--version` | Print version |

Exit codes: `0` clean, `1` orphans found, `2` configuration or runtime error. In `--json` mode, `suggested_parent` is the nearest ancestor `README.md` or `index.md`, or `null` if none exists.

## Link resolution rules

Counted as links:

- Inline links, used full/collapsed/shortcut reference links, and `[[wiki|links]]`.
- Links inside tables, lists, blockquotes, and footnotes.
- Relative and repository-root-relative paths, URL-encoded filenames, fragments, extensionless `.md`/`.markdown` targets, and directory `README.md` / `index.md`.
- Tracked and untracked `.md`/`.markdown` files (Git-ignored untracked files, deleted files, symlinks, and submodule contents are skipped).

Not counted:

- Code blocks, code spans, comments, images, wiki embeds, external URLs, raw HTML anchors, and unused reference definitions.
- Paths are case-sensitive. Broken links and missing heading anchors are out of scope.

The scan reads working-tree contents; stage related documentation changes together. Submodules can be scanned separately.

## Development

See [docs/development.md](docs/development.md) for local setup, checks, and tests.

## License

[MIT](LICENSE). Logo generated with OpenAI image generation; its [prompt](assets/logo-prompt.txt) is included under the same license.
