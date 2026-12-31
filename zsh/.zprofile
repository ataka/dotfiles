#
# Zsh configuration file for login mode
#

# Set PATH, MANPATH, etc., for Homebrew.
#
eval "$(/opt/homebrew/bin/brew shellenv)"

# Homebrew の GNU Make は gmake という名前で入る。
# macOS 付属の古い make (3.81) より優先して、make の名前で使えるようにする。
path=(/opt/homebrew/opt/make/libexec/gnubin $path)

#
# Local settings
# ==============================================================================
if [ -f ".zprofile.local" ]; then
  source ".zprofile.local"
fi
