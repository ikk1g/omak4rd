# omak4rd

> **This is the standalone app, archived.** The maintained version is the
> Omarchy shell plugin at [ikk1g/omak4rd](https://github.com/ikk1g/omak4rd),
> which runs inside `omarchy-shell` and is what you want on Omarchy:
>
> ```sh
> omarchy plugin add https://github.com/ikk1g/omak4rd.git --enable
> ```
>
> Keep this one for desktops that are not Omarchy: it draws the wallpaper with
> its own Quickshell process.

A swatch-deck wallpaper picker for [Quickshell](https://quickshell.org) with
[Omarchy](https://omarchy.org) built in: pick a wallpaper and the whole desktop
recolours itself from it.

Every wallpaper is a paint-chip card in the colour scheme it would give your desktop
(read with matugen as a dry run). The cards are fanned out like a hand along the bottom
of the screen, and the screen behind them previews the card in front at full size.
The picker's own colours change to match it as you browse.

- **Local:** the wallpapers in your wallpaper folder, sorted by name, colour (round the
  hue wheel, so the deck becomes a spectrum) or newest first.
- **Favourites:** the ones you've hearted.
- **Wallhaven:** search [wallhaven.cc](https://wallhaven.cc) and download a wallpaper
  into your folder as you set it.
- Images, animated GIF/WebP and videos (mp4, webm, mkv, mov).
- The card you set comes slowly to the middle of the screen, lights up, and grows into
  the wallpaper (a switch in the settings turns this off: the wallpaper then changes
  straight away and the picker stays open).

## The Omarchy part

On Omarchy the desktop already has its own wallpaper service, so the picker does not
draw a second background over it: the two would fight, and whichever mapped last would
win. Instead the default **wallpaper command** hands the chosen file to Omarchy:

```
omak4rd
  └─ omarchy-wallpaper-set FILE
       ├─ omarchy theme bg set FILE      puts the wallpaper up (its transition too)
       └─ omarchy-wallpaper-theme FILE   derives a theme from its palette
```

`omarchy-wallpaper-theme` asks matugen for the palette of the wallpaper, writes it as
the `colors.toml` of an Omarchy theme called **matugen**, and applies it with
`omarchy theme set`. Omarchy then renders every themed config it owns — kitty, foot,
ghostty, alacritty, the bar, Hyprland's window borders, btop, tmux, the browser's
accent — from that one palette, so terminal, bar and borders all follow the picture.

Some details worth knowing:

- **Light or dark** is chosen per wallpaper, from its average brightness (alpha
  removed, so a transparent PNG is measured as it looks).
- **Videos** work: a frame is grabbed with ffmpeg and that is what matugen reads.
- **The wallpaper is not touched** when the theme applies:
  `OMARCHY_THEME_SKIP_BACKGROUND` keeps Omarchy from repointing it, so the picture you
  picked stays.
- **The theme is `matugen`**, and it appears in Omarchy's own theme picker too.
- If your Omarchy bar is transparent (`"background": "none"` in
  `~/.config/omarchy/shell.json`), it shows the wallpaper through it: the text and the
  dock icons are what change colour.

Off Omarchy nothing changes: clear the wallpaper command in the settings (the gear)
and Quickshell draws the wallpaper itself, with its own transitions and video support.
Set it to another tool's command (`swww img {}`, `hyprctl hyprpaper wallpaper ",{}"`,
`swaybg -m fill -i {}`, …) to have that one draw it instead.

## Requirements

- A Wayland compositor with layer-shell (Hyprland, Sway, niri, river, KWin, …)
- `quickshell` (0.2 or newer) with Qt 6 Multimedia (for videos), `python3`, `curl`
- [`matugen`](https://github.com/InioX/matugen), for the cards' colours and to derive
  the desktop theme
- `ffmpeg`, for video wallpapers' stills
- `jq` and `imagemagick`, for the Omarchy chain
- The Material Symbols Rounded font
- On Omarchy: `omarchy` itself, which the default command runs

## Install

```sh
git clone https://github.com/ikk1g/omak4rd ~/.config/omak4rd
~/.config/omak4rd/install.sh
```

It lives in its own folder, `~/.config/omak4rd`, outside `~/.config/quickshell`, so it
runs next to your own Quickshell config (or none) without touching it.

`install.sh` does everything:

- installs what the picker needs with your package manager: Quickshell, matugen, ffmpeg,
  curl, Python, jq, ImageMagick and Qt 6 Multimedia (pacman on Arch; apt on
  Debian/Ubuntu and dnf on Fedora install what they package and tell you where to get
  Quickshell and matugen)
- downloads the Material Symbols Rounded font into `~/.local/share/fonts` if it's missing
- links the folder to `~/.config/omak4rd` if you cloned it elsewhere
- puts the `omak4rd` command on your `PATH` (in `~/.local/bin` if that's on it, otherwise
  after asking in `/usr/local/bin`)
- on Omarchy, installs `omarchy-wallpaper-set` and `omarchy-wallpaper-theme` in
  `~/.local/bin`, and makes `~/Pictures`

Options:

- `--copy`: copy the folder instead of linking it. Running it again refreshes the copy,
  keeping `settings.json`.
- `--no-deps`: skip the system packages and font.
- `-y`, `--yes`: don't ask before installing.

Then bind a key to it. On Omarchy, in `~/.config/hypr/bindings.lua`:

```lua
o.rebind("SUPER + W", "Wallpaper picker", { launch = "omak4rd toggle" })
```

and put it in your autostart, `~/.config/hypr/autostart.lua`:

```lua
o.launch_on_start("omak4rd")
```

## Using it

```
omak4rd            start it (put this in your autostart)
omak4rd toggle     open/close the picker
omak4rd wallhaven  open the picker on Wallhaven
omak4rd set FILE   set a wallpaper (a name in the wallpaper folder, or a path)
omak4rd current    the wallpaper's path
omak4rd stop       quit it
omak4rd log        its log
```

Keys in the picker: `←→` browse, `Home`/`End`, `PgUp`/`PgDn`, `R` a random card,
`Enter` set, `F` favourite, `S` sort, `Space` peek (hold, or tap to keep), `V` live
preview, `Tab` next source, `/` search (Wallhaven), `Esc` close. The wheel or a drag
anywhere browses; clicking a card brings it to the front, clicking the front card sets
it.

## Settings

The gear at the top right:

- **Wallpaper folder:** where your wallpapers are, and where Wallhaven downloads go.
  `~/Pictures` on Omarchy, `~/Pictures/wallpapers` elsewhere.
- **Wallpaper command:** `omarchy-wallpaper-set {}` on Omarchy. `{}` stands for the
  wallpaper's path and is quoted for you. Empty it and Quickshell draws the wallpaper
  itself. Pressing Enter tries the command on the wallpaper on screen.
- **Animate the chosen card:** on by default, the card you set grows into the wallpaper
  and the picker closes.

State lives in `~/.cache/quickshell/` (the cards' palettes and favourites) and next to
the config in `settings.json`; the Omarchy chain logs to
`~/.local/state/omarchy/wallpaper-set.log`.

## Credits and licence

omak4rd is a fork of [kwepaperpicker](https://github.com/theblack-don/kwepaperpicker),
which is itself taken out of [dhrruvsharma/shell](https://github.com/dhrruvsharma/shell).
The picker is theirs; the Omarchy wallpaper chain is added on top.

Made by [ikk1g](https://github.com/ikk1g). GPL-3.0, see [LICENSE](LICENSE).
