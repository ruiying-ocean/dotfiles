#!/bin/sh
# Symlink dotfiles into $HOME. A real file already in the way is moved to
# <name>.bak.<timestamp> first, so nothing is overwritten.
set -e
cd "$(dirname "$0")"

# link <repo path> <destination>
link() {
    mkdir -p "$(dirname "$2")"
    if [ -e "$2" ] && [ ! -L "$2" ]; then
        mv "$2" "$2.bak.$(date +%Y%m%d%H%M%S)"
        echo "backed up $2"
    fi
    ln -sfn "$PWD/$1" "$2"
    echo "linked $2 -> $PWD/$1"
}

for f in zsh/.zshenv zsh/.zprofile zsh/.zshrc vim/.vimrc git/.gitconfig; do
    link "$f" "$HOME/$(basename "$f")"
done
link git/ignore "$HOME/.config/git/ignore"
link nvim "$HOME/.config/nvim"
link karabiner "$HOME/.config/karabiner"
link iterm2/profile.json "$HOME/Library/Application Support/iTerm2/DynamicProfiles/dotfiles.json"

# OpenMono, the font iterm2/profile.json uses, has no Homebrew cask. To update,
# change the version and checksum, then delete the installed OpenMono-*.ttf.
font_version=1.002
font_sha256=2b07d38113893d8cac6398ab05d27f360ab505d0a413eb1834df0da3ded1613b
fonts="$HOME/Library/Fonts"
if [ "$(uname)" = Darwin ] && [ ! -e "$fonts/OpenMono-Regular.ttf" ]; then
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    curl -fL --progress-bar -o "$tmp/font.zip" \
        "https://github.com/anomalyco/openmono/releases/download/v$font_version/OpenMono-$font_version.zip"
    echo "$font_sha256  $tmp/font.zip" | shasum -a 256 -c - >/dev/null
    mkdir -p "$fonts"
    unzip -qjo "$tmp/font.zip" '*OpenMono-*.ttf' -d "$fonts"
    echo "installed OpenMono $font_version in $fonts"
fi
