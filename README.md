# Machine config

An Apple Silicon macOS setup managed by [mise](https://mise.jdx.dev/).
The repository lives at `~/.dotfiles`; mise links configuration into your home directory.

## Bootstrap

```sh
curl -fsSL https://raw.githubusercontent.com/joelmccoy/config/HEAD/bootstrap.sh -o /tmp/machine-bootstrap.sh
bash /tmp/machine-bootstrap.sh
```

Review [bootstrap.sh](bootstrap.sh) before running it. It installs Homebrew and
mise, then applies the [mise configuration](.config/mise/config.toml).
Bootstrap preserves conflicting configuration and stops for you to resolve it.

## Maintain

```sh
mise bootstrap --dry-run      # Preview configuration changes
mise bootstrap --update --yes # Pull and apply repository changes
mise run update              # Upgrade declared packages and tools
```

Mise tools check for updates every 24 hours during use. A
[mise-managed macOS job](https://mise.jdx.dev/bootstrap/launchd.html)
upgrades declared native packages, apps, and Pi packages daily. Logs live at
`~/Library/Logs/mise-package-updates{,.err}.log`.

[Cyberdream](https://github.com/scottmckendry/cyberdream.nvim) supplies the shared
dark theme. Mise manages its upstream checkout and application theme links.

Keep credentials and runtime data outside the repository.
Shared agent instructions live in [agents/AGENTS.md](agents/AGENTS.md).
