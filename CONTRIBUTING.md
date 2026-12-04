# Contributing to the XBOX Homebrew tap

This repository only holds the Homebrew cask for the [XBOX CLI](https://github.com/xbox/cli).
Each XBOX CLI release opens a pull request that updates the cask, so there's nothing to change
here by hand.

This project has adopted the
[Microsoft Open Source Code of Conduct](https://opensource.microsoft.com/codeofconduct/). See
[CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

## Issues

Report problems with the CLI or the cask in
[`xbox/cli` issues](https://github.com/xbox/cli/issues), not in this repository.

## Pull requests

The project doesn't accept community pull requests yet. If you open one, a maintainer closes
it and asks you to open an issue in `xbox/cli` instead.

## For maintainers

Every change to `main` goes through a pull request that another maintainer approves. The
**Validate tap** workflow checks each pull request on Apple silicon and Intel Macs and on
Linux, and runs again every week and on demand. For each cask, it:

1. Runs `brew style`, `brew readall`, and `brew audit --strict --online` for every platform.
   On pull requests that don't change a cask, the audit doesn't fail just because a newer
   `xbox/cli` release is out, so other changes aren't blocked until the cask is updated.
   Intel Macs skip `brew style`, because Homebrew no longer has prebuilt packages for the
   tools it needs there. The Apple silicon and Linux runners still check style.
2. Downloads every platform's archive, checks its SHA-256 hash, and checks that every
   download comes from `xbox/cli` releases.
3. Installs the cask, checks that `xbox --version` matches the cask version, and then
   uninstalls it. On macOS, it also checks that the binary is notarized and signed by
   Microsoft.

To run the same checks on a Mac or on Linux, run:

```sh
bash scripts/validate-tap.sh
```

The script uses your Homebrew installation, but it doesn't touch an `xbox/tap` you've
already tapped. It copies this checkout into a temporary `xbox-validation/tap` tap, and
removes that tap and anything it installed when it finishes. It stops without changes if a
cask with the same name is already installed.
