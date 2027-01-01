#!/bin/bash
# Builds the helper, starts it at login, and makes "save to file" screenshots go to the Desktop.
set -euo pipefail

source_directory="$(cd "$(dirname "$0")" && pwd)"
install_directory="$HOME/Library/Application Support/ScreenshotToClipboard"
program="$install_directory/ScreenshotToClipboard"
label="local.screenshot-to-clipboard"
agent="$HOME/Library/LaunchAgents/$label.plist"
backup="$source_directory/screencapture-settings-backup.plist"

mkdir -p "$install_directory" "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
swiftc -O -swift-version 5 "$source_directory/main.swift" -o "$program"

[ -e "$backup" ] || defaults export com.apple.screencapture "$backup"
defaults write com.apple.screencapture target file
defaults write com.apple.screencapture target-screenshot file

cat > "$agent" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key><string>$label</string>
    <key>ProgramArguments</key><array><string>$program</string></array>
    <key>RunAtLoad</key><true/>
    <key>KeepAlive</key><true/>
    <key>LimitLoadToSessionType</key><string>Aqua</string>
    <key>StandardErrorPath</key><string>$HOME/Library/Logs/ScreenshotToClipboard.log</string>
</dict>
</plist>
PLIST

launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$agent"
echo INSTALL_DONE
