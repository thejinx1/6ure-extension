#!/bin/bash
set -e

EXTENSION_NAME="6ure Extension Base"
EXTENSION_ID="com.sixure.aftereffects.base"
CEP_PATH="$HOME/Library/Application Support/Adobe/CEP/extensions"
SRC="$(cd "$(dirname "$0")" && pwd)"
DEST="$CEP_PATH/$EXTENSION_ID"

echo "Installing $EXTENSION_NAME CEP extension..."
echo "Source: $SRC"
echo "Dest:   $DEST"
echo ""

mkdir -p "$CEP_PATH"

if [ ! -d "$CEP_PATH" ]; then
    echo "Error: Could not create CEP extensions folder at $CEP_PATH"
    exit 1
fi

echo "Copying files..."
rm -rf "$DEST"
mkdir -p "$DEST"

rsync -a \
    --exclude ".git" \
    --exclude "node_modules" \
    --exclude "dist" \
    --exclude "scripts" \
    --exclude "install-win.bat" \
    --exclude "install-mac.sh" \
    --exclude ".debug" \
    --exclude ".gitignore" \
    --exclude "package.json" \
    "$SRC/" "$DEST/"

defaults write com.adobe.CSXS.9 PlayerDebugMode 1
defaults write com.adobe.CSXS.10 PlayerDebugMode 1
defaults write com.adobe.CSXS.11 PlayerDebugMode 1
defaults write com.adobe.CSXS.12 PlayerDebugMode 1

echo ""
echo "Installation complete!"
echo "Debug mode enabled for CSXS.9, CSXS.10, CSXS.11 and CSXS.12."
echo ""
echo "Restart After Effects and open:"
echo "Window > Extensions > $EXTENSION_NAME"
