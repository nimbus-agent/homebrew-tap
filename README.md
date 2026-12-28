# Nimbus Homebrew Tap

[Nimbus](https://github.com/nimbus-agent/Nimbus) from Homebrew, in two forms. Install one of them: the
desktop app already includes the gateway and the `nimbus` command.

| | Install | Update |
| --- | --- | --- |
| **Gateway and command** (macOS, Linux x86-64) | `brew install nimbus-agent/tap/nimbus` | `brew upgrade nimbus`, then restart the gateway |
| **Desktop app** (macOS 13 or later, experimental) | `brew install --cask nimbus-agent/tap/nimbus-desktop` | The app updates itself |

- The cask refuses to install while the formula is installed. Run `brew uninstall nimbus` first.
- On Linux the formula also needs your distribution's `bubblewrap` package.
- The app is not signed by Apple yet, so macOS blocks its first start. The cask prints what to do.

More: the [install guide](https://github.com/nimbus-agent/Nimbus/blob/main/docs/install.md).

Each stable Nimbus release writes `Formula/nimbus.rb` and `Casks/nimbus-desktop.rb`; do not edit them by
hand. Report a problem in the [Nimbus repository](https://github.com/nimbus-agent/Nimbus/issues).
