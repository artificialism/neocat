# neocat

Print source files with syntax highlighting, line numbers, and optional Git annotations. Output stays in terminal scrollback.

## Install

Requires Python 3.10+ on macOS or Linux. Git is needed only for Git annotations.

Run from the project directory:

```sh
sh install.sh
```

The installer sets up dependencies and the `neocat` command. If needed, it prints instructions for adding the command to PATH.

## Usage

```sh
neocat file.py                  # highlighted source with line numbers
neocat file.py 10               # first 10 source lines
neocat first.py second.py       # multiple files
neocat --g file.py              # Git author on each line
neocat --gb file.py             # author blocks with guides
neocat --gcc file.py            # author blocks, commit colors and comments
neocat --gcc file.py 20
```

A file path is required; stdin is not supported. Syntax is detected from the filename; unknown extensions use plain text. Formatted input must be UTF-8.

A block contains consecutive lines attributed to one author by Git blame. In `--gcc`, guide colors identify each line's latest commit, even within the same author's block. Each commit comment appears once per file. Local changes are labeled `Uncommitted`. Untracked files have no Git annotations.

## Default Git display

```sh
neocat --git set-default gcc    # use --gcc when no Git flag is supplied
neocat --git set-default gb     # author blocks
neocat --git set-default git    # author on each line
neocat --git set-default none   # disable the saved Git display
```

Explicit flags override the saved choice. Settings are stored in `~/.config/neocat/config.json`, or `$XDG_CONFIG_HOME/neocat/config.json` when set.

## Options

| Option | Description |
| --- | --- |
| `--git`, `--g` | Git author on every source line |
| `--git-blocks`, `--gb` | Author once per continuous block |
| `--git-comments-colored`, `--gcc` | Commit-colored guides and comments |
| `--theme NAME` | Pygments theme; default: `dracula` |
| `--width N` | Terminal width; minimum: 8 columns |
| `--color auto\|always\|never` | Color mode; default: `auto` |
| `--plain`, `-p` | Original bytes without formatting |
| `--version` | Show version |
| `--help`, `-h` | Show help |

```sh
neocat --theme monokai --width 100 file.py
neocat --color never file.py
neocat file.py > copy.py
neocat --color always --gcc file.py | less -R
```

Piping or redirecting output preserves original bytes unless `--color always` is used. `--plain` always preserves bytes, including binary files. `NO_COLOR` or `TERM=dumb` disables automatic colors.
