# XBOX Homebrew tap

The [XBOX CLI](https://github.com/xbox/cli)'s Homebrew tap, for macOS and Linux.

## Install

```sh
brew install xbox/tap/cli
```

This adds the tap, downloads the XBOX CLI release for your platform from
[`xbox/cli` releases](https://github.com/xbox/cli/releases), checks its SHA-256 hash, and
puts `xbox` on your `PATH`. Then run:

```sh
xbox --help
```

## Upgrade

```sh
brew upgrade xbox/tap/cli
```

## Uninstall

```sh
brew uninstall xbox/tap/cli
brew untrust --cask xbox/tap/cli
brew untap xbox/tap
```

Uninstalling leaves your sign-in and settings in place, because other install methods share
them. To remove them too, run `xbox auth logout` before you uninstall, then delete
`~/Library/Application Support/XboxDevCLI` on macOS or `~/.local/share/XboxDevCLI` on Linux.

## What this tap ships

| Cask | Command | Source |
|---|---|---|
| `cli` | `xbox` | [`xbox/cli` releases](https://github.com/xbox/cli/releases) |

Supported platforms are macOS on Apple silicon and Intel, and Linux x64. On Linux, the CLI
needs the ICU library (the `libicu` package on most distributions).

Each XBOX CLI release opens a pull request that updates the cask. Only the latest release is
available.

## Report an issue

Report problems with the CLI or how it installs in
[`xbox/cli` issues](https://github.com/xbox/cli/issues), not in this repository.

## Security

**Don't report security vulnerabilities through public GitHub issues.** See
[SECURITY.md](SECURITY.md).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and [SUPPORT.md](SUPPORT.md).

## Code of conduct

This project has adopted the
[Microsoft Open Source Code of Conduct](https://opensource.microsoft.com/codeofconduct/). See
[CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

## Trademarks

This project may contain trademarks or logos for projects, products, or services. Authorized
use of Microsoft trademarks or logos is subject to and must follow
[Microsoft's Trademark & Brand Guidelines](https://www.microsoft.com/en-us/legal/intellectualproperty/trademarks/usage/general).
Use of Microsoft trademarks or logos in modified versions of this project must not cause
confusion or imply Microsoft sponsorship. Any use of third-party trademarks or logos is
subject to those third parties' policies.
