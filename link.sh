#!/usr/bin/env zsh

# ~/ に置く設定ファイル
stow $argv --target ~ screen tmux zsh
stow $argv --dotfiles --target ~ hammerspoon

# ~/.config に置く設定ファイル
stow $argv --dotfiles --target ~ aerospace atuin bat git jankyborders karabiner nushell sketchybar starship wezterm zsh-abbr
stow $argv --dotfiles --target ~ herdr
stow $argv --dotfiles --target ~ kanata
stow $argv --dotfiles --target ~ skhd
stow $argv --dotfiles --target ~ neru

# ~/.claude と ~/.local に置く設定ファイル
stow $argv --dotfiles --no-folding --target ~ claude

# ~/Library/Developer/Xcode に置く設定ファイル
# stow $argv --target ~/Library/Developer/Xcode Xcode
