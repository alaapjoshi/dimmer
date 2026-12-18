# Status

## Built

Dimmer is a local macOS menu-bar app. It creates mouse-transparent dimming overlays for every display, keeps a rectangular hole around the active application window, supports enable/disable from the menu and a persisted 15-85 percent strength slider.

The app is LSUIElement-only, ad-hoc codesigned, built with `swiftc`, and has no third-party or network dependencies.

## Passed

- `make test`
- `make lint`
- `make release`
- Geometry and opacity self-tests
- Swift release build
- Release archive SHA-256: `6aed83cf3e6e8c9f6eadc773fa8f8e117c0e75b7cd8d1de4ebd11529da55f424`

## Unverified

- Interactive menu-bar click behavior
- Live overlay rendering across macOS versions and multiple display layouts
- Active-window tracking for all application types
- Menu icon appearance on every macOS appearance setting
