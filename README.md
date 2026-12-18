# Dimmer

> A small macOS menu-bar app that dims the screen around the active window.

**Status:** Experimental. Built and self-tested; GUI behavior checked by launch smoke test only. Bug reports welcome.

## About

Dimmer places click-through overlays on each display and cuts a hole around the frontmost application window. It has no dock icon and keeps its controls in the macOS menu bar.

This is a small, local alternative to a paid screen-dimming utility. It does not collect or send usage data.

Paid alternative: HazeOver ($).

## Features

- Dim all connected display areas outside the active window
- Enable or disable dimming from the menu bar
- Adjust dim strength from 15 percent to 85 percent
- Remember the toggle and strength between launches
- Refresh the active-window hole while switching apps or spaces
- Run without an Xcode project or third-party dependencies

## Install

After the first release:

```sh
brew install --cask alaapjoshi/tap/dimmer
```

For a local build:

```sh
make install
```

## Usage

Run `make run` or launch Dimmer from Applications. Click the circle menu-bar icon to turn dimming on or off and move the strength slider.

The application uses `CGWindowListCopyWindowInfo` to locate the frontmost window and creates a borderless, non-activating, mouse-transparent panel for each display. The panel paints a dim color and clears a rectangular hole for the active window.

## How It Works

Dimmer polls the active window every 100 milliseconds, converts its display coordinates, and redraws full-screen overlays. Settings are stored in `UserDefaults`. Pure geometry functions clamp opacity and convert top-left Quartz coordinates to local overlay coordinates.

The `--selftest` option runs geometry checks and exits with status 0 or 1. Use `make test` for the self-test and `make lint` for a warnings-as-errors Swift build.

## Limitations

- The active area is a window rectangle, not a contour around every title bar or control.
- Window Server data can lag briefly when windows move or resize.
- Transparent, minimized, or off-screen windows may not leave a usable hole.
- Apps that intentionally ignore normal window reporting may not be detected.
- Overlay behavior on macOS Tahoe and newer display configurations has not been fully verified.
- Dimming is not active in system areas whose ownership or collection behavior macOS restricts.

## Contributing

Run `make test` and `make lint` before submitting changes. Keep the implementation small and avoid adding dependencies or network access.

## Author

Alaap Joshi - Computer Science + Data Science, Rutgers University-New Brunswick

## License

MIT. Copyright 2026 Alaap Joshi.
