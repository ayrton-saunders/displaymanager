# Overnight notes

## Iteration 1: Menu bar reveal documentation

- `README.md` now tells users to move the pointer to the very top edge of the screen when the menu bar is hidden, wait for macOS to reveal it, and click the two-rectangle icon. It warns that the icon may still be unreachable above another app's full-screen window and points users back to a desktop Space or out of full screen.
- The task note specifies the top-edge path and full-screen limitation. `AppDelegate.swift` still attaches a native `NSMenu` to an `NSStatusItem`, and `Info.plist` still sets `LSUIElement`. No app source, shortcut, Dock behavior, or project configuration changed. No interactive full-screen test was run; the unit suite covers display parsing, not menu bar behavior.

### Local verification

- `git diff --check`: passed, no output.
- `xcodebuild -project DisplayManager.xcodeproj -scheme DisplayManager -configuration Debug -destination 'platform=macOS' -derivedDataPath "$check_dir/DerivedData" -resultBundlePath "$check_dir/Checks.xcresult" -parallel-testing-enabled NO CODE_SIGNING_ALLOWED=NO build test`: exit 0 with Xcode 26.2. The temporary home, build products, and results were isolated in the worktree and removed after verification. Output excerpts:

  ```text
  ** BUILD SUCCEEDED **
  Executed 31 tests, with 0 failures (0 unexpected) in 0.028 (0.035) seconds
  ** TEST SUCCEEDED **
  ```

- `swiftlint lint --reporter github-actions-logging`: exit 127 (`swiftlint: command not found`). SwiftLint was not on PATH or found in the local tool locations checked. No installation or network access was attempted. The lint configuration targets `DisplayManager/`, and no files there changed, but validation remains incomplete until the declared lint command passes locally.
