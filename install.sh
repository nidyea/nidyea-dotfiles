#!/bin/bash

. /etc/os-release

shared=("kitty" "zsh" "nvim" "fastfetch")
missing_pkgs=()
case $ID in
    cachyos) echo "This is CachyOS!"
        cachy=("hyprpaper" "hyprlock" "waybar" "hyprland" "wofi" "hypridle"
               "dunst" "firefox" "gimp" "keepass" "mpv" "obsidian" "steam" "yay" "zip" "7z")
        for app in "${cachy[@]}"; do
            if hash "$app" 2>/dev/null; then
                echo "$app is installed"
            else
                echo "$app is missing"
                pkg="$app"
                [[ $app == 7z ]] && pkg="7zip"
                [[ $app == nvim ]] && pkg="neovim"
                missing_pkgs+=("$pkg")
            fi
        done
        for app in "${shared[@]}"; do
            if hash "$app" 2>/dev/null; then
                echo "$app is installed"
            else
                echo "$app is missing"
                pkg="$app"
                [[ $app == 7z ]] && pkg="7zip"
                [[ $app == nvim ]] && pkg="neovim"
                missing_pkgs+=("$pkg")
            fi
        done

        if ((${#missing_pkgs[@]} != 0)); then
            sudo pacman -S "${missing_pkgs[@]}"
        fi

        configs=("$HOME/.config/hypr" "$HOME/.config/kitty" "$HOME/.config/fastfetch" "$HOME/.config/nvim" "$HOME/.zshrc" "$HOME/.config/wofi" "$HOME/.config/waybar" "$HOME/.config/dunst" "$HOME/.config/mpv" "$HOME/.my_zsh_functions")
        backup_dir="$HOME/.dotfiles-backup/$(date +%F-%H%M%S)"
        mkdir -p "$backup_dir"

        for dir in "${configs[@]}"; do
            if [ -e "$dir" ]; then
                cp -r "$dir" "$backup_dir/$(basename "$dir")"
            fi
        done
        echo "Backup completed at $backup_dir"

        github_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        for entry in "$github_dir"/*; do
            name="$(basename "$entry")"
            cp -r "$entry" "$HOME/.config/"
        done
        cp -r "$github_dir/.zshrc" "$HOME"
        cp -r "$github_dir/.my_zsh_functions" "$HOME"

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
            sudo pacman -S "${missing_pkgs[@]}"
        fi

        configs=("$HOME/.config/kitty" "$HOME/.config/fastfetch" "$HOME/.config/nvim" "$HOME/.zshrc" "$HOME/.config/wofi")
        backup_dir="$HOME/.dotfiles-backup/$(date +%F-%H%M%S)"
        mkdir -p "$backup_dir"

        for dir in "${configs[@]}"; do
            if [ -e "$dir" ]; then
                cp -r "$dir" "$backup_dir/$(basename "$dir")"
            fi
        done
        echo "Backup completed at $backup_dir"

        github_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        for entry in "$github_dir"/*; do
            name="$(basename "$entry")"
            if [ "$name" = "hypr" ] || [ "$name" = "waybar" ] || "$name" = "wofi"; then
                continue
            else
                cp -r "$entry" "$HOME/.config/"
            fi
        done
        cp -r "$github_dir/.zshrc" "$HOME"
        cp -r "$github_dir/.my_zsh_functions" "$HOME"

        chsh -s "$(which zsh)"
        echo "reboot is recommended"
    ;;
esac
