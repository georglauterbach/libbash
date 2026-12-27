# libbash - Agent Guide

`libbash` is a collection of useful functions, checked by [_ShellCheck_](https://github.com/koalaman/shellcheck) and by [_BATS_](https://github.com/bats-core/bats-core), for your **Bash** scripts. `libbash` is **not** POSIX compatible and supports Bash v5.0.0 or newer.

## Repository Layout

|Path|Purpose|
|:-|:-|
|`.github/`|GitHub-related content like CI/CD, issues, etc.|
|`cspell.config.yaml`|Spell-check configuration|
|`cspell.user.config.yaml`|Project-specific words for the spell check|
|`Justfile`|Commands for development, e.g., `just test`|
|`libbash`|The library itself|
|`README.md`|Project description|
|`tests/`|BATS tests and, as Git submodules, BATS itself|
