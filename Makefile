# -*- mode: makefile-gmake -*-

.PHONY: all
all: link

.PHONY: link
link:
	./link.sh

.PHONY: unlink
unlink:
	./link.sh --delete

.PHONY: setup
setup:
	brew install m4
	brew install stow
	brew install unison

#
# 下記のファイルは symlink を使うと設定ファイルを読み込まれないようです:
#
.PHONY: copy
copy:
	cp -p tcode/config.json ~/Library/Containers/jp.mad-p.inputmethod.MacTcode/Data/Library/Application\ Support/MacTcode
	cp -p mouseless/config.yaml ~/Library/Containers/net.sonuscape.mouseless/Data/.mouseless/configs

.PHONY: sync
sync:
	cp -p ~/Library/Containers/jp.mad-p.inputmethod.MacTcode/Data/Library/Application\ Support/MacTcode/config.json tcode/config.json
	cp -p ~/Library/Containers/net.sonuscape.mouseless/Data/.mouseless/configs/config.yaml mouseless/config.yaml

#
# Trust
# ============================================================

.PHONY: trust
trust:
	brew trust --cask nikitabobko/tap/aerospace
	brew trust --cask y3owk1n/tap/neru
	brew trust --formula FelixKratz/formulae/borders
	brew trust --formula laishulu/homebrew/macism
# 	brew trust --formula jandedobbeleer/oh-my-posh/oh-my-posh もう oh-my-posh はいいや
	brew trust --formula lusingander/tap/serie
	brew trust --formula FelixKratz/formulae/sketchybar
	brew trust --formula asmvik/formulae/skhd
	brew trust --formula FelixHerrmann/tap/swift-package-list
	brew trust --formula olets/tap/zsh-abbr
	brew trust --tap abue-ammar/tinycast
	brew tap abue-ammar/tinycast

#
# Install
# ============================================================

.PHONY: install
install: install-pre install-emacs-requires install-application install-cui install-font install-programming

.PHONY: install-pre
install-pre:
	brew install wget

# https://github.com/d12frosted/homebrew-emacs-plus/blob/master/Formula/emacs-plus%4031.rb
.PHONY: install-emacs-requires
install-emacs-requires:
	brew install autoconf
	brew install automake
	brew install gcc
	brew install gmp
	brew install gnutls
	brew install libgccjit
	brew install librsvg
	brew install mailutils
	brew install pkgconf
	brew install sqlite
	brew install texinfo
	brew install tree-sitter
	brew install webp
	brew install jpeg-turbo
	brew install dbus
	brew install little-cms2

# 主に /Applications 下にインストールされるアプリたち
.PHONY: install-application
install-application:
	brew install --cask nikitabobko/tap/aerospace
	brew install --cask fontforge
	brew install --cask ghostty
	brew install --cask hammerspoon
	brew install --cask keycastr
#	brew install --cask mouseless@preview
	brew install --cask y3owk1n/tap/neru
#	brew install --cask raycast
	brew install --cask abue-ammar/tinycast/tinycast@beta
	brew install --cask wezterm
	brew install --cask xcodes
	brew install --formula FelixKratz/formulae/borders
#	brew install --formula jandedobbeleer/oh-my-posh/oh-my-posh # oh-my-posh はもう外す
	brew install --formula lusingander/tap/serie
	brew install --formula FelixKratz/formulae/sketchybar
	brew install --formula asmvik/formulae/skhd
	brew install --formula olets/tap/zsh-abbr
	brew install deskpad

.PHONY: install-cui
install-cui: install-bat
	brew tap FelixHerrmann/tap
	brew install swift-package-list
	brew install atuin
	brew install cmake
	brew install coreutils
	brew install eza
	brew install fd
	brew install fzf
	brew install fastfetch
	brew install gh
	brew install git
	brew install git-delta
	brew install git-filter-repo
	brew install gnuplot
	brew install haskell-stack
	brew install herdr
	brew install imagemagick
	brew install jq
	brew install just
	brew install kanata
	brew tap laishulu/homebrew
	brew install macism
	brew install make
	brew install mas
	brew install meetingbar
	brew install nushell
	brew install pandoc
	brew install pass
	brew install ripgrep
	brew install screen
	brew install starship
	brew install svgo
	brew install tldr
	brew install tmux
	brew install tree
	brew install weasyprint
	brew install zoxide
	brew install zsh
	brew install zsh-autosuggestions
	brew install zsh-completions
	brew install zsh-git-prompt
	brew install zsh-syntax-highlighting

.PHONY: install-bat
bat_config_dir := ./bat/dot-config/bat/themes
install-bat:
	brew install bat
	if [ ! -f "$(bat_config_dir)/Catppuccin Latte.tmTheme" ]; then\
	  mkdir -p $(bat_config_dir); \
	  wget -P $(bat_config_dir) https://github.com/catppuccin/bat/raw/main/themes/Catppuccin%20Latte.tmTheme     ;\
	  wget -P $(bat_config_dir) https://github.com/catppuccin/bat/raw/main/themes/Catppuccin%20Frappe.tmTheme    ;\
	  wget -P $(bat_config_dir) https://github.com/catppuccin/bat/raw/main/themes/Catppuccin%20Macchiato.tmTheme ;\
	  wget -P $(bat_config_dir) https://github.com/catppuccin/bat/raw/main/themes/Catppuccin%20Mocha.tmTheme     ;\
	fi

.PHONY: install-font
install-font:
	brew install --cask font-biz-udpgothic
	brew install --cask font-hack-nerd-font
	brew install --cask font-jetbrains-mono-nerd-font
	brew install --cask font-noto-serif-hentaigana
	brew install --cask font-victor-mono-nerd-font
	brew install --cask sf-symbols
	brew install font-sf-pro

.PHONY: install-programming
install-programming: install-programming-bash install-programming-lua install-programming-markdown
	brew install node
	brew install plantuml

.PHONY: install-programming-bash
install-programming-bash:
	brew install bash-language-server

.PHONY: install-programming-lua
install-programming-lua:
	brew install lua
	brew install lua-language-server

.PHONY: install-programming-ruby
install-programming-ruby:
	brew install rbenv
	brew install ruby-build

.PHONY: install-programming-ruby-version
install-programming-ruby-version:
	rbenv install 4.0.6
	rbenv install 3.4.1

.PHONY: install-programming-ruby-gems
install-programming-ruby-gems:
	gem install asciidoctor

.PHONY: install-programming-python
install-programming-python:
	brew install uv

.PHONY: install-keymap-drawer
install-keymap-drawer: install-programming-python
	uv tool install --managed-python keymap-drawer

# PyYAML はコマンドを持たず uv tool では入らないため、専用の仮想環境に入れる
.PHONY: install-pyyaml
install-pyyaml: install-programming-python
	uv venv --managed-python --allow-existing ~/.local/share/venvs/pyyaml
	uv pip install --python ~/.local/share/venvs/pyyaml/bin/python pyyaml

.PHONY: install-programming-markdown
install-programming-markdown:
	brew install markdown

.PHONY: install-kmonad
install-kmonad:
	brew install haskell-stack

#
# AI 関連
# ------------------------------------------------------------------------------

.PHONY: install-codex
install-codex:
	brew install codex

.PHONY: install-codex-acp
install-codex-acp:
	npm install -g @zed-industries/codex-acp

.PHONY: install-claude
install-claude:
	curl -fsSL https://claude.ai/install.sh | bash

.PHONY: install-claued-acp
install-claude-acp:
	npm install -g @zed-industries/claude-agent-acp

#
# App Store からインストールするアプリ; mas を使ってインストール
# ------------------------------------------------------------------------------
.PHONY: install-via-appstore
install-via-appstore:
	mas install 1569813296  # 1Password for Safari
	mas install 1503446680  # PastePal
	mas install 1530751461  # Snippety


#
# 同僚etc.が使っているアプリ; 同僚らのサポート用に...
# ------------------------------------------------------------------------------

.PHONY: install-for-support
install-for-support:
	brew install --cask visual-studio-code
	brew install --cask zed

#
# 過去に使っていたアプリ
# ------------------------------------------------------------------------------

.PHONY: install-archived
install-archived:
	brew install --cask karabiner-elements
