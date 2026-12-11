# Homebrew tap for spill

Install [spill](https://spill.rs), a BitTorrent client and daemon, on Apple Silicon or Intel Macs:

```sh
brew install spillrs/tap/spill
```

Start spill as a background service at login (no `sudo`):

```sh
brew services start spillrs/tap/spill
spill health
```

Open the web UI at <http://127.0.0.1:8080>. Homebrew creates and manages the LaunchAgent plist; you don't need to install one separately. If you already set up a LaunchAgent with `spill service install`, run `spill service uninstall` before switching to `brew services`.

The formula installs the binary from the [official spill release](https://github.com/spillrs/spill/releases). The Homebrew service runs `spill serve` with its built-in defaults and restarts it after a crash. `spill shutdown` stops the daemon without triggering a restart; `brew services stop spillrs/tap/spill` also unregisters it from login. If the daemon fails to start, check `$(brew --prefix)/var/log/spill.log`.

For a foreground session instead, run `spill serve`; don't run both at once.

Upgrade and restart:

```sh
brew update
brew upgrade spillrs/tap/spill
brew services restart spillrs/tap/spill
```

Stop and uninstall:

```sh
brew services stop spillrs/tap/spill
brew uninstall spillrs/tap/spill
```
