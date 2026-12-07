# omak4rd

A swatch-deck wallpaper picker for [Omarchy](https://omarchy.org), as a shell
plugin: browse your wallpapers as paint-chip cards, and choosing one recolours
the whole desktop from its palette.

Every wallpaper in your folder becomes a card dressed in the colour scheme it
would give your desktop — its surface colour as the card, its text colour as the
label, a strip of chips with the actual role hex values. The cards fan out along
the foot of the screen, the screen behind previews the card in front at full
size, and the picker's own accents take on that wallpaper's colours. Browsing is
trying each wallpaper on.

Choosing a card puts the wallpaper up with Omarchy's own `omarchy theme bg set`
and, from the same image, derives an Omarchy theme with matugen. Terminals, the
bar, window borders, btop, tmux and the browser accent all follow the picture.
The wallpaper itself is never touched by the theme step.

## Install

```sh
omarchy plugin add https://github.com/ikk1g/omak4rd.git --enable
```

Nothing else is needed: the plugin carries its own helper scripts and points at
them itself, so no build step and no files on `PATH`.

To update:

```sh
omarchy plugin update io.github.ikk1g.omak4rd
```

To remove:

```sh
omarchy plugin remove io.github.ikk1g.omak4rd
```

## Open it

```sh
omarchy-shell shell summon io.github.ikk1g.omak4rd '{}'
```

or `toggle`, to close it if it's open. Bind a key to it in
`~/.config/hypr/bindings.lua`:

```lua
o.rebind("SUPER + W", "Wallpaper picker", "omarchy-shell shell toggle io.github.ikk1g.omak4rd '{}'")
```

`SUPER + W` closes windows by default; `SUPER + Q` still does. To open straight
on the Wallhaven search, pass a mode in the payload:

```sh
omarchy-shell shell summon io.github.ikk1g.omak4rd '{"mode":"wallhaven"}'
```

## Using it

| Key | What it does |
| --- | --- |
| `←` `→`, wheel, drag | Browse the deck |
| `Home` `End`, `PgUp` `PgDn` | Jump |
| `Enter`, click the front card | Set that wallpaper |
| `F` | Favourite it |
| `S` | Sort: name, colour, newest |
| `R` | A random card |
| `Space` | Peek: hide the deck to see the wallpaper (hold, or tap to keep) |
| `V` | Live preview for videos and animated pictures |
| `Tab` | Next source: Local, Favourites, Wallhaven |
| `/` | Search Wallhaven |
| `Esc` | Close |

- **Local** lists the wallpaper folder, sorted by name, by colour (around the hue
  wheel, so the deck becomes a spectrum) or newest first.
- **Favourites** are the hearted ones, kept in `~/.cache/quickshell/`.
- **Wallhaven** searches [wallhaven.cc](https://wallhaven.cc) and downloads a
  wallpaper into your folder as you set it. An API key in the settings raises
  the rate limit.
- Images, animated GIF/WebP and videos (mp4, webm, mkv, mov) all work. A video's
  card shows a frame grabbed with ffmpeg, and the live preview plays it.

## Settings

The gear at the top right:

- **Wallpaper folder** — where your wallpapers are, and where Wallhaven
  downloads go. Defaults to `~/Pictures`.
- **Wallpaper command** — `omarchy-wallpaper-set {}` by default. `{}` stands for
  the wallpaper's path and is quoted for you. Emptying it makes the picker draw
  the wallpaper itself, with its own transitions; setting it to another tool
  (`swww img {}`, `swaybg -m fill -i {}`, …) hands the wallpaper to that instead.
- **Animate the chosen card** — on by default, the card grows into the wallpaper.

Settings live in `~/.local/state/omarchy/omak4rd/settings.json`. The theme step
logs to `~/.local/state/omarchy/wallpaper-set.log`.

## How the theme is derived

```
omarchy-wallpaper-set FILE
  ├─ omarchy theme bg set FILE      puts the wallpaper up, with Omarchy's transition
  └─ omarchy-wallpaper-theme FILE   derives an Omarchy theme from its palette
```

`omarchy-wallpaper-theme` takes a still of the wallpaper (a frame, for a video),
asks matugen for the palette, and writes it as the `colors.toml` of an Omarchy
theme named **omak4rd-derived**, then applies it with `omarchy theme set`. Omarchy
renders every config it owns from that one palette, so the desktop matches the
picture. Details:

- **Light or dark** is chosen per wallpaper from its average brightness, with the
  alpha removed so a transparent PNG is measured as it looks.
- **The wallpaper is not touched** by the theme step:
  `OMARCHY_THEME_SKIP_BACKGROUND` keeps Omarchy from repointing it.
- **`omak4rd-derived` is a normal Omarchy theme**, so it appears in Omarchy's own
  theme picker too and can be chosen by hand.
- **It only ever writes its own theme.** The palette goes to its own directory,
  marked as the plugin's; if something else is already there, the step refuses
  rather than overwrite a theme you installed or wrote.
- If your bar is transparent (`"background": "none"` in
  `~/.config/omarchy/shell.json`), it shows the wallpaper through it: the bar
  text and the dock icons are what change colour.

## Requirements

- Omarchy with its shell (`omarchy-shell`)
- `matugen`, for the cards' palettes and the derived theme
- `ffmpeg`, for video wallpapers' stills
- `jq` and `imagemagick`, for the theme step
- The Material Symbols Rounded font, for the picker's icons

## Credits

The picker is [omak4rd](https://github.com/ikk1g/omak4rd), a fork of
[kwepaperpicker](https://github.com/theblack-don/kwepaperpicker), itself taken
out of [dhrruvsharma/shell](https://github.com/dhrruvsharma/shell). The Omarchy
theme chain and the plugin packaging are this fork's.

Made by [ikk1g](https://github.com/ikk1g). GPL-3.0-or-later, see [LICENSE](LICENSE).
