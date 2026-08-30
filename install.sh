#!/bin/bash
set -e
. /etc/os-release

shared=("kitty" "zsh" "nvim" "fastfetch")
missing_pkgs=()
backup_dir="$HOME/.dotfiles-backup"
mkdir -p "$backup_dir"

case $ID in
    cachyos|arch) echo "This is CachyOS!"
        cachy=("hyprpaper" "hyprlock" "waybar" "hyprland" "wofi" "hypridle")
        for app in "${cachy[@]}"; do
            if hash "$app" 2>/dev/null; then
                echo "$app is installed"
            else
                echo "$app is missing"
                missing_pkgs+=("$app")
            fi
        done
        for app in "${shared[@]}"; do
            if hash "$app" 2>/dev/null; then
                echo "$app is installed"
            else
                echo "$app is missing"
                missing_pkgs+=("$app")
            fi
        done

        if ((${#missing_pkgs[@]} != 0)); then
            sudo pacman -S "${missing_pkgs[@]}"
        fi

        configs=("$HOME/.config/hypr" "$HOME/.config/kitty" "$HOME/.config/fastfetch" "$HOME/.config/nvim" "$HOME/.zshrc" "$HOME/.config/wofi")

        for dir in "${configs[@]}"; do
            if [ -e "$dir" ]; then
                cp -r "$dir" "$backup_dir/$(basename "$dir")"
            fi
        done
        echo "Backup completed at $HOME/.dotfiles-backup"

        github_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        cp -r "$github_dir/.zshrc" "$HOME"
        cp -r "$github_dir/.my_zsh_functions" "$HOME"
        for entry in "$github_dir"/*; do
            name="$(basename "$entry")"
            if [ "$name" = "install.sh" ]; then
                continue
            fi
            cp -r "$entry" "$HOME/.config/"
        done

        chmod +x "$HOME/.config/waybar/custom_modules/media/"*
        chmod +x "$HOME/.my_zsh_functions/"*
        chsh -s "$(which zsh)"
        echo "reboot is recommended"

    ;;

    #FEDORA
    fedora) echo "This is Fedora!"
        for app in "${shared[@]}"; do
            if hash "$app" 2>/dev/null; then
                echo "$app is installed"
            else
                echo "$app is missing"
                missing_pkgs+=("$app")
            fi
        done

        if ((${#missing_pkgs[@]} != 0)); then
            sudo dnf install -y "${missing_pkgs[@]}"
        fi

        configs=("$HOME/.config/kitty" "$HOME/.config/fastfetch" "$HOME/.config/nvim" "$HOME/.zshrc")

        for dir in "${configs[@]}"; do
            if [ -e "$dir" ]; then
                cp -r "$dir" "$backup_dir/$(basename "$dir")"
            fi
        done
        echo "Backup completed at $HOME/.dotfiles-backup"

        github_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        cp -r "$github_dir/.zshrc" "$HOME"
        cp -r "$github_dir/.my_zsh_functions" "$HOME"
        for entry in "$github_dir"/*; do
            name="$(basename "$entry")"
            if [ "$name" = "hypr" ] || [ "$name" = "waybar" ] || [ "$name" = "wofi" ] || [ "$name" = "install.sh" ]; then
                continue
            else
                cp -r "$entry" "$HOME/.config/"
            fi
        done

        chsh -s "$(which zsh)"
        echo "reboot is recommended"
    ;;
    *) echo "Unsupported OS: $ID"
        exit 1
    ;;
esac
