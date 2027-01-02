# Zorki Homebrew tap

```sh
brew install zorki-labs/tap/zorki
zorki demo
```

Zorki inspects Agent Skills, scripts, and MCP configurations locally.
After installation, Zorki runs offline.

On macOS, Homebrew builds Zorki from source and installs Rust as a build
dependency as needed. On Linux, Homebrew installs a prebuilt ARM64 or x86-64
executable. The Linux executable requires system glibc 2.34 or later.

## Update

```sh
brew update
brew upgrade zorki-labs/tap/zorki
```

## Uninstall

```sh
brew uninstall zorki-labs/tap/zorki
```

Saved baselines stay on disk when you uninstall.

- [Zorki project and user guides](https://github.com/zorki-labs/zorki)
- [Zorki v0.1.1 release and downloads](https://github.com/zorki-labs/zorki/releases/tag/v0.1.1)
