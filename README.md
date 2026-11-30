# Display Manager

[![CI](https://github.com/ayrton-saunders/displaymanager/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/ayrton-saunders/displaymanager/actions/workflows/ci.yml)

A macOS menu bar app for quickly switching between mirrored and extended display modes.

## Features

- Menu bar icon for quick access
- Switch between mirrored and extended display modes
- Built with SwiftUI
- Uses `displayplacer` for display configuration

## Requirements

- macOS 26.1 (Tahoe) or later
- `displayplacer` CLI tool

## Installation

1. Install `displayplacer`:
   ```bash
   brew install displayplacer
   ```

2. Build and run the app using Xcode

## Usage

1. If the menu bar is hidden, move the pointer to the very top edge of the screen
   and wait for macOS to reveal it.
2. Click the Display Manager icon (the two rectangles) in the menu bar.
3. Select **Mirrored Mode** or **Extended Mode**. The display configuration is
   applied automatically.

The Display Manager icon may be unreachable above another app's full-screen
window, even when the menu bar appears. If you can't reach the icon there,
exit that app's full-screen mode or switch to a desktop Space, then click the
icon in the menu bar.

With the laptop open and one external display connected:

- **Mirrored Mode** makes the built-in display the primary screen and mirror source,
  using its extended-mode resolution and scaling rather than the external screen's.
- **Extended Mode** restores the last observed extended arrangement exactly,
  including the primary display, positions, resolution, scaling and refresh rate.

For desk/Xbox use, first set up extended mode in System Settings > Displays with
the Dell as Main Display and your preferred laptop scaling while Display Manager
is running. The app remembers that layout before mirroring. Keep USB-C connected
when switching the Dell's input to Xbox. Returning to Extended Mode restores the
Dell-primary desk layout. If the app starts already mirrored without a saved
layout, or a different monitor is connected, establish extended mode once rather
than having the app guess a resolution or arrangement.

## Hardware

Tested on:
- 2024 MacBook Pro 16 inch
- Dell S2725QC display

## Notes

- The app runs as a menu bar utility (no dock icon)
- Requires `displayplacer` to be installed via Homebrew
- First time setup may require granting display permissions

## Contributing

PRs are welcome. Branch from `main` using one of these prefixes:

- `feat/...` — new features
- `fix/...` — bug fixes
- `chore/...` — tooling, deps, repo housekeeping
- `docs/...` — documentation only
- `refactor/...` — internal restructuring with no behavior change

All PRs must pass the CI checks (lint, build, test) before merging. Direct pushes to `main` are blocked.
