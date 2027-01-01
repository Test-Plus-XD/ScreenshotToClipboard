# ScreenshotToClipboard

A small macOS helper that copies every screenshot saved to the Desktop to the clipboard too, so one shortcut gives you both the file and a pasteable image.

## Install

Requires the Xcode Command Line Tools (`xcode-select --install`).

```bash
bash install.sh
```

The installer:

- builds the helper into `~/Library/Application Support/ScreenshotToClipboard/`
- adds a LaunchAgent, `local.screenshot-to-clipboard`, so it starts at login
- backs up your screenshot settings next to the script, then sets "Save to" to file

macOS may ask to let the helper access your Desktop. Screenshots must be saved to the Desktop.

With the floating thumbnail on, the file (and so the clipboard copy) arrives a few seconds after the capture. Turn it off under `Shift` + `Command` + `5` → Options.

## Uninstall

```bash
bash uninstall.sh
```

This removes the helper and sets "Save to" to **Clipboard**. If you used another setting before, choose it again under `Shift` + `Command` + `5` → Options.

## Log

`~/Library/Logs/ScreenshotToClipboard.log`

## License

[MIT](LICENSE)
