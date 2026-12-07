# Nix

The flake has two packages:

- `omak4rd`: the picker's command. It runs the config in
  `~/.config/omak4rd`, with the wrapped Quickshell below plus ffmpeg,
  Python and curl on `PATH`. The config stays outside the nix store, so
  `settings.json` and `colors/Colors.json` remain writable.
- `quickshell`: nixpkgs' Quickshell wrapped with Qt Multimedia, to run the
  checkout directly with `qs -p`.

Nixpkgs' `quickshell` is built without Qt Multimedia (`qtmultimedia`), so a
config that does `import QtMultimedia` fails with:

    Type WallpaperLayer unavailable
    module "QtMultimedia" is not installed

The wrapper puts QtMultimedia's QML module and media plugins on its search
paths. Quickshell and QtMultimedia come from one nixpkgs evaluation, so
their Qt versions always match. `omak4rd` embeds this wrapped
Quickshell; no separate Quickshell install is needed.

## Install

From the checkout:

```sh
./install-nix.sh
```

It links the checkout to `~/.config/omak4rd` (an existing folder is
left alone), adds `#omak4rd` to your nix profile, installs the
Material Symbols Rounded font if it's missing, and makes
`~/Pictures/wallpapers` (and `~/Pictures/Wallpapers` on KineticWE). Run it
as your normal user, not root.

Options:

- `--copy`: copy the folder instead of linking it. Running
  `./install-nix.sh --copy` again refreshes the copy, keeping `settings.json`
  and `colors/Colors.json`.
- `--no-profile`: don't touch the nix profile (for dcli-managed setups).
- `--no-font`: skip the font download.

The first run adds the profile element; later runs upgrade it with
`nix profile upgrade omak4rd`. An existing `quickshell` profile
element is left alone. An old `~/.local/bin/omak4rd` link is pointed
at the nix command, so existing autostart entries keep working. A plain
rerun leaves an existing config alone; use `--copy` to refresh a copied
one.

### Manually

```sh
nix profile add "path:$HOME/Projects/omak4rd/nix#omak4rd"
```

The wrapped Quickshell on its own (the flake's default) is still
`path:$HOME/Projects/omak4rd/nix#quickshell`.

### dcli

Declare the package in `nix_packages`:

```nix
nix_packages = [
  "path:/home/ikk1g/Projects/omak4rd/nix#omak4rd"
];
```

Then install the config without touching the profile, and sync:

```sh
./install-nix.sh --no-profile
dcli sync
```

## Updating

The flake locks nixpkgs. To move the embedded Quickshell and QtMultimedia to
a newer nixpkgs:

```sh
cd ~/Projects/omak4rd/nix
nix flake update
```

Then upgrade the package:

```sh
nix profile upgrade omak4rd
```

or run `./install-nix.sh` again (it upgrades the profile element and leaves
an existing config alone; for a copied config, run `./install-nix.sh --copy`
explicitly). With dcli, `dcli update`. Your config in
`~/.config/omak4rd` is not touched.

## Uninstall

```sh
nix profile remove omak4rd
rm ~/.local/bin/omak4rd   # if it points at the nix command
```

If the config is a symlink, remove the link (the checkout stays):

```sh
rm ~/.config/omak4rd
```

If it's a `--copy` install, back up `settings.json` and
`colors/Colors.json` first, then remove the copy:

```sh
rm -rf ~/.config/omak4rd
```

`ffmpeg`, Python and curl are bundled in the package. `matugen` is not: put
it on `PATH` (e.g. `nix profile add nixpkgs#matugen`). The picker works
without it, but the cards won't show colour schemes and setting a wallpaper
won't recolour your desktop.
