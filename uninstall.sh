#!/bin/bash
# Stops and removes the helper, and sets the screenshot destination back to the clipboard.
set -euo pipefail

label="local.screenshot-to-clipboard"

launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$label.plist"
rm -f "$HOME/Library/Application Support/ScreenshotToClipboard/ScreenshotToClipboard"
defaults write com.apple.screencapture target clipboard
defaults write com.apple.screencapture target-screenshot clipboard
echo UNINSTALL_DONE
