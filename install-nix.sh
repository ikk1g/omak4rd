#!/usr/bin/env bash
# Installer for the Quickshell wallpaper picker on Nix.
#
#   ./install-nix.sh              link this folder to ~/.config/omak4rd
#                                 (an existing folder is kept) and add the
#                                 omak4rd package to the nix profile
#   ./install-nix.sh --copy       copy the folder instead of symlinking it,
#                                 keeping its settings and colours
#   ./install-nix.sh --no-profile skip the profile change (dcli manages it)
#   ./install-nix.sh --no-font    skip the Material Symbols Rounded font
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/install-common.sh
source "$SRC_DIR/scripts/install-common.sh"

MODE=link
PROFILE=1
FONT=1

while (($#)); do
    case $1 in
        --copy)       MODE=copy ;;
        --no-profile) PROFILE=0 ;;
        --no-font)    FONT=0 ;;
        -h|--help)    sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) die "unknown option: $1" ;;
    esac
    shift
done

[[ $EUID -eq 0 ]] && die "run as your normal user, not root"
command -v nix >/dev/null || die "nix isn't installed"

if ((FONT)); then
    install_font "Material Symbols Rounded" \
        "https://github.com/google/material-design-icons/raw/master/variablefont/MaterialSymbolsRounded%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf" \
        "MaterialSymbolsRounded.ttf"
fi

# The config must stay writable (settings.json and colors/Colors.json are
# written at runtime), so it lives in ~/.config, never in the nix store.
cfg="${XDG_CONFIG_HOME:-$HOME/.config}/omak4rd"
# --copy on a linked checkout: replace our link with a real copy.
if [[ $MODE == copy && -L $cfg && $cfg -ef $SRC_DIR ]]; then
    rm "$cfg"
fi
if [[ $MODE == copy || ! -e $cfg ]]; then
    install_config omak4rd
else
    info "Using the existing $cfg"
fi
[[ -f $cfg/shell.qml && -f $cfg/bin/omak4rd ]] \
    || die "$cfg isn't omak4rd; move it away, then run this again"

# Whether the user's nix profile has an element with this name.
profile_has() {  # name
    local list
    list=$(nix profile list --json 2>/dev/null) \
        || list=$(nix profile list 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g')
    grep -qF "\"$1\":" <<<"$list" \
        || grep -qxE "Name:[[:space:]]*$1" <<<"$list"
}

if ((PROFILE)); then
    if profile_has omak4rd; then
        info "Upgrading the omak4rd profile element"
        nix profile upgrade omak4rd \
            || die "couldn't upgrade omak4rd; run 'nix profile remove omak4rd', then this again"
    else
        info "Adding omak4rd to the nix profile"
        nix profile add "path:$SRC_DIR/nix#omak4rd" \
            || die "nix profile add failed (are flakes enabled?)"
    fi

    # An earlier install.sh put a wrapper in ~/.local/bin, which is earlier
    # on PATH than the nix profile. Point it at the nix command so existing
    # autostarts and keybinds keep working, but use the package now.
    old="$HOME/.local/bin/omak4rd"
    nix_bin="$HOME/.nix-profile/bin/omak4rd"
    if [[ -L $old && $old -ef $nix_bin ]]; then
        info "$old already points at the nix command"
    elif [[ -L $old && $old -ef $cfg/bin/omak4rd ]] \
        || { [[ -f $old ]] && grep -q "Installed by omak4rd's install.sh" "$old" 2>/dev/null; }; then
        if [[ -x $nix_bin ]]; then
            ln -sfn "$nix_bin" "$old"
            info "Pointed $old at the nix command"
        else
            warn "$old still points at the config; $nix_bin isn't there, so the nix command may be shadowed"
        fi
    elif [[ -e $old || -L $old ]]; then
        warn "leaving $old alone; it isn't this installer's"
    fi
else
    warn "not changing the nix profile: dcli must provide the omak4rd command"
    warn "an old ~/.local/bin/omak4rd, if present, is left in place and may be the only command"
fi

if [[ -e /usr/local/bin/omak4rd || -L /usr/local/bin/omak4rd ]]; then
    warn "/usr/local/bin/omak4rd is from an earlier install.sh; remove it if the old command gets run"
fi

mkdir -p "$HOME/Pictures"

if ((PROFILE)); then
    hint=""
else
    hint="
It wasn't added to the nix profile ($SRC_DIR/nix#omak4rd); add that
with dcli or 'nix profile add' so the command is on PATH."
fi

cat <<'MSG'

Done. Start it with

    omak4rd

(put that in your autostart) and bind a key to

    omak4rd toggle

The config in $cfg stays writable, so your settings and colours survive
upgrades. Matugen isn't included: put it on PATH for the cards' colour
schemes. See README.md and nix/README.md for more.$hint
MSG
