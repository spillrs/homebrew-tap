# Homebrew tap for spill

Install [spill](https://spill.rs), a BitTorrent client and daemon, on Apple Silicon or Intel Macs:

```sh
brew install spillrs/tap/spill
```

The formula installs the binary from the [official spill release](https://github.com/spillrs/spill/releases). It does not start the daemon automatically. To run it in the foreground:

```sh
spill serve
```

Upgrade or uninstall:

```sh
brew update
brew upgrade spillrs/tap/spill
brew uninstall spillrs/tap/spill
```
