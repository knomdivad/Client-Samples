#!/usr/bin/env bash

# Terraform Helper Installer (Ubuntu)
# Supports custom filenames with -f or --file option

set -e  # Exit on error

# Default filename
DEFAULT_HELPER_NAME="terraform-helper.sh"
HELPER_NAME="terraform-run"

# Parse command-line arguments
while [[ "$#" -gt 0 ]]; do
    case $1 in
        -f|--file) DEFAULT_HELPER_NAME="$2"; shift ;; # Allow custom filename
        *) echo "❌ Unknown parameter passed: $1"; exit 1 ;;
    esac
    shift
done

INSTALL_PATH="/usr/local/bin/$HELPER_NAME"
COMPLETION_PATH="/etc/bash_completion.d/$HELPER_NAME"

echo "🚀 Installing $HELPER_NAME system-wide..."

# Ensure the specified script exists
if [[ ! -f "$DEFAULT_HELPER_NAME" ]]; then
    echo "❌ Error: '$DEFAULT_HELPER_NAME' not found in the current directory!" >&2
    exit 1
fi

# Move script to system-wide location
sudo mv "$DEFAULT_HELPER_NAME" "$INSTALL_PATH"

# Set executable permissions
sudo chmod +x "$INSTALL_PATH"

# Setup tab-completion
echo "🔄 Setting up tab-completion..."
sudo tee "$COMPLETION_PATH" > /dev/null <<EOF
#!/bin/bash
_complete_$HELPER_NAME() {
    local cur prev commands
    COMPREPLY=()
    cur="\${COMP_WORDS[COMP_CWORD]}"
    commands="init apply apply-plan destroy validate plan help"
    COMPREPLY=( \$(compgen -W "\$commands" -- "\$cur") )
    return 0
}
complete -F _complete_$HELPER_NAME $HELPER_NAME
EOF

# Set executable permissions for the completion script
sudo chmod +x "$COMPLETION_PATH"

# Reload bash completion
echo "🔄 Reloading bash completion..."
source /etc/bash_completion || true

# Verify installation
if command -v "$HELPER_NAME" &>/dev/null; then
    echo "✅ Installation complete! You can now use:"
    echo "  $HELPER_NAME --help"
    echo "✅ Tab-completion enabled. Try:"
    echo "  $HELPER_NAME [TAB]"
else
    echo "❌ Installation failed!" >&2
    exit 1
fi