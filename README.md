# Desktop Move — Sage Green

Rebuild this workstation’s desktop on a fresh Linux installation. Run as the **destination desktop user**, with `sudo` access. The installer configures an installed OS; it does not partition disks or install Linux itself.

```sh
git clone https://github.com/buhfur/desktop-move.git
cd desktop-move
./install.sh --plan
./install.sh
```

Log out and select **Plasma** in the login screen. If you started from a text console, reboot after installation. A one-time KDE autostart applies the layout when a graphical session is available. When run inside KDE, the installer applies it immediately. On an existing desktop this **replaces the panels** with the host layout; the previous configuration is backed up.

### What you get

| Component | Snapshot |
| --- | --- |
| Plasma | Sage Green global theme, distinct Sage panel style, Breeze artwork/icons and window decorations, 27 px top panel with app menu → launcher → tray → clock. Desktop clocks and weather widget adapt to the available displays. Select a weather station locally. |
| Wallpaper | *Sage Mist*: the host’s sage grade and landscape/portrait crops of Kristina Plaas’s [Smokies photograph](https://www.nps.gov/grsm/index.htm). Rebuilt from the verified original rather than redistributing the photograph. |
| Terminals | Kitty: Sage, maximized, 99% opacity. Alacritty: the host’s **Gruvbox Dark**, maximized, 99% opacity. Both use the same four Iosevka Nerd Font Mono 3.4.0 faces at 13 pt. Includes the alternate palettes. |
| Shell | Zsh login shell, the host’s Starship prompt, syntax highlighting, history suggestions, Tab to accept/complete, Ctrl+F to fuzzy-find and insert a quoted path. |
| tmux | Sage status line, `Ctrl+A` prefix, 50,000 lines of history, mouse/copy bindings, TPM, sensible and yank. Clipboard helper selects Wayland or X11. |
| Editors | Neovim 0.12.4, host keymaps, shared Sage colorscheme, locked Neovim and Vim plugins. As on the host, `vim` resolves to Neovim on the user PATH; `/usr/bin/vim` uses the Vim profile. |
| Desktop apps | Dolphin handles folders. Vesktop is installed per-user from Flathub, handles `discord://`, and loads its local Sage theme. Sign in yourself. |

### Distribution support

Targets standard **Debian/Ubuntu (APT), Fedora (DNF), and Arch (pacman)** installations on **x86-64 and ARM64**, with systemd, Bash, Git, standard XDG paths, and access to the distribution repositories. Package availability depends on the distro release; Ubuntu needs its standard Universe repository enabled. Arch runs a full upgrade (`pacman -Syu`) to avoid a partial upgrade. An existing display manager is retained; if none is enabled, the installer enables SDDM and graphical boot. For an existing non-KDE login manager, choose the Plasma session yourself.

Plasma and terminal emulators use native packages. The installer translates Alacritty settings for older YAML releases and newer TOML releases and uses KDE 5/6 configuration tools. Different Plasma versions, GPU drivers, display scaling, and X11/Wayland can affect rendering. It does not clone monitor IDs, private shortcuts, accounts, personal files, or API credentials. Neovim integrations for external services expect those services to be provisioned separately.

### Downloads and repeat runs

- `./install.sh --plan --manager dnf` (or `apt`, `pacman`) shows the native package list without touching the machine. Normal installation lets the native manager resolve dependencies and verify packages against its configured repositories.
- `./install.sh --verify-downloads` downloads and checks **all nine** locked assets, including both CPU builds, without installing anything. Requires Python 3 and curl. Downloads must succeed over HTTPS and match the SHA-256 in `downloads.json`; a successful HTML error page is not accepted. A GitHub release API fallback is checked against the same digest. Verified files are cached under `~/.cache/desktop-move/`.
- `plugins.lock` contains public upstream URLs and the exact checked-out Git revisions. Plugin installation verifies the fetched commits and stops rather than overwriting an existing checkout at a different revision.
- `./install.sh --files-only` installs the reviewed local config without network or package-manager access. It is **not** a full offline installation: fonts, generated wallpaper, plugins and executables require the full run.
- `~/.local/bin/desktop-move-plasma --apply` reapplies the desktop after installation. Backups of replaced files and prior panel settings are under `~/.local/state/desktop-move/backups/`. Restore the desired files while logged out of Plasma to prevent session shutdown from overwriting them. Package installations and the login shell are separate system changes.

### Verification / publishing

```sh
python3 -m unittest discover -s tests
git add <reviewed-files>
./tools/check-staged.sh    # requires gitleaks v8
```

The publishing check exports and scans the **entire staged tree**. Never copy a home directory, Electron profile, plugin cache or shell exports into this repository. Plugin commits and download checksums are public integrity identifiers.

The initial restore was tested in a clean temporary home and a separate Plasma 5 session. The native package transactions were resolved using Ubuntu APT, Fedora DNF and Arch pacman; this is not a claim of graphical boot testing on every distribution. Kitty/Alacritty palette sources and their license are included alongside the theme files. Fonts, plugins, applications and Breeze assets remain subject to their upstream licenses.
