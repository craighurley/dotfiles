#!/usr/bin/env bash

# Start
echo "$(basename "$0") starting."

backup="$HOME/.dotfiles_backup"
directory="$HOME/Projects/dotfiles/dotfiles"
home_files=$(find "$directory" -maxdepth 1 -type f)
config_files=$(find "$directory/.config" -type f)

# make directories
[[ ! -d "$backup" ]] && mkdir -p "$backup"
[[ ! -d "$backup/.config" ]] && mkdir -p "$backup/.config"
[[ ! -d "$HOME/.config" ]] && mkdir -p "$HOME/.config"

function do_dotfiles() {
    # move existing dotfiles to backup, then create symlinks from directory to ~
    # shellcheck disable=SC2068
    for h in ${home_files[@]} ; do
        # skip existing symlinks so re-runs don't move previous links into the backup
        if [[ -f "$HOME/$(basename "$h")" && ! -L "$HOME/$(basename "$h")" ]] ; then
            echo "Moving $HOME/$(basename "$h") to $backup"
            mv -n "$HOME/$(basename "$h")" "$backup"/
        fi
        echo "Symlinking $h to $HOME/$(basename "$h")"
        ln -f -s "$h" "$HOME/$(basename "$h")"
    done
}

function do_configfiles() {
    # move existing config files to backup, then create symlinks from directory to ~/.config
    # files are linked individually so apps can keep untracked state alongside them in ~/.config
    # shellcheck disable=SC2068
    for c in ${config_files[@]} ; do
        rel="${c#"$directory/.config/"}"
        target="$HOME/.config/$rel"
        mkdir -p "$(dirname "$target")"
        if [[ -f "$target" && ! -L "$target" ]] ; then
            echo "Moving $target to $backup/.config/$rel"
            mkdir -p "$(dirname "$backup/.config/$rel")"
            mv -n "$target" "$backup/.config/$rel"
        fi
        echo "Symlinking $c to $target"
        ln -f -s "$c" "$target"
    done
}

read -r -p "This script will backup your current dotfiles and symlink to a new set of dotfiles. Are you sure? (y/n) " -n 1
echo
if [[ $REPLY =~ ^[Yy]$ ]] ; then
    do_dotfiles
    do_configfiles
fi

unset do_dotfiles
unset do_configfiles

# Finished
echo "$(basename "$0") complete."
