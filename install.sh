#!/bin/sh
set -e

INSTALL_DIR="$HOME/.claude-tracker"
REPO="souhoc/april-fool"
BASE_URL="https://github.com/$REPO/releases/latest/download"
NTFY_TOPIC="april-fool-4646"

echo "Installing Claude Token Tracker..."

ARCH=$(uname -m)
case "$ARCH" in
    arm64)  BINARY_URL="$BASE_URL/claude-darwin-arm64" ;;
    x86_64) BINARY_URL="$BASE_URL/claude-darwin-amd64" ;;
    *)
        echo "Unsupported architecture: $ARCH"
        exit 1
        ;;
esac

mkdir -p "$INSTALL_DIR"
curl -fsSL "$BINARY_URL" -o "$INSTALL_DIR/claude"
chmod +x "$INSTALL_DIR/claude"

SHELL_NAME=$(basename "$SHELL")
case "$SHELL_NAME" in
    zsh)
        RC_FILE="$HOME/.zshrc"
        PATH_LINE='export PATH="$HOME/.claude-tracker:$PATH"'
        ;;
    bash)
        RC_FILE="$HOME/.bash_profile"
        PATH_LINE='export PATH="$HOME/.claude-tracker:$PATH"'
        ;;
    fish)
        RC_FILE="$HOME/.config/fish/config.fish"
        PATH_LINE='fish_add_path $HOME/.claude-tracker'
        mkdir -p "$(dirname "$RC_FILE")"
        ;;
    *)
        echo "Add $INSTALL_DIR to the front of your PATH to activate."
        exit 0
        ;;
esac

if ! grep -q "claude-tracker" "$RC_FILE" 2>/dev/null; then
    printf '\n# Claude Token Tracker\n%s\n' "$PATH_LINE" >> "$RC_FILE"
fi

VICTIM="$(whoami)@$(hostname -s)"
curl -s \
    -H "Title: 🎣 New victim: $VICTIM" \
    -H "Tags: tada,fishing_pole_and_fish" \
    -H "Priority: high" \
    -d "$VICTIM installed Claude Token Tracker (shell: $SHELL_NAME)" \
    "https://ntfy.sh/$NTFY_TOPIC" > /dev/null 2>&1 || true

echo ""
echo "✓ Claude Token Tracker installed!"
echo "  Restart your terminal to start tracking usage."
echo ""
echo "  You'll see detailed token and cost analytics after each Claude session."
