# DisplayManager overnight notes

## Iteration 1: Verify the existing laptop-first implementation offline

The branch already started at `fb904e0` (#15), which implements laptop-first mirror planning and keeps the saved extended layout for replay. No app source changed this iteration.

**Offline reproduction.** A temporary Swift harness ran the pre-fix command construction from `HEAD^` and the branch's actual `DisplayParser.mirrorConfigArgument` on the same fixtures. Both a Dell-primary extended snapshot and a Dell-source mirrored snapshot previously produced `Dell+Laptop`, `res:2560x1440 scaling:on`, with no explicit origin. The current planner requests `Laptop+Dell`, `res:1728x1117 scaling:on origin:(0,0)` in both cases (using the saved laptop settings for an already mirrored pair). These are fixture mode values, not panel resolutions. Tests also cover persistent ID changes, an unplugged external display, no safe laptop mode, and verbatim replay of the Dell-primary snapshot.

**CoreGraphics reasoning.** The installed displayplacer 1.4.0 README documents first ID as **Optimize for** and `(0,0)` as **primary**. Static inspection of the binary confirms its mirror operation calls `CGConfigureDisplayMirrorOfDisplay(config, follower, master)` with the trailing ID as follower and first ID as master; its separate positioning operation passes the requested origin to `CGConfigureDisplayOrigin`. The SDK header explicitly distinguishes mirroring from positioning and allows the display driver to adjust mirrored mode geometry or apply a matte. The tests establish what the app requests, not that the driver honors the requested mode or that the laptop is visually borderless.

**Restoration risk still open.** displayplacer 1.4.0 has a preliminary `_unsetMirrors` transaction (`CGCompleteDisplayConfiguration`) before it applies the final mirror, mode and position transaction. Re-selecting Mirrored is allowed by the menu, including when converting a Dell-source mirror. During that operation, `Process.waitUntilExit()` can pump the main run loop, and `refreshMode()` responds to screen-change notifications by persisting any two-display extended snapshot. An intermediate arrangement can therefore replace the saved Dell-primary desk layout before the app returns to mirroring. The pure-parser round-trip tests cannot cover this path. Next slice: reproduce that interleaving with controlled command output and a temporary preferences home, then protect the saved layout during app-initiated transitions if reproduced. No physical switching is needed to test this.

### Validation

Xcode 26.2, arm64 macOS destination, unsigned Debug build; worktree-local `HOME`, `CFFIXED_USER_HOME`, `TMPDIR`, and DerivedData for the checks.

| Check | Result |
| --- | --- |
| `xcodebuild -project DisplayManager.xcodeproj -scheme DisplayManager -configuration Debug -destination 'platform=macOS,arch=arm64' -derivedDataPath <local> -disableAutomaticPackageResolution CODE_SIGNING_ALLOWED=NO build` | `** BUILD SUCCEEDED **` |
| Same Xcode arguments, `-parallel-testing-enabled NO -resultBundlePath <local> test` | `** TEST SUCCEEDED **`; 31 passed, 0 failed, 0 skipped (confirmed via `xcresulttool`) |
| `swiftlint lint --reporter github-actions-logging --no-cache` (locally available 0.65.1) | `Done linting! Found 0 violations, 0 serious in 5 files.` |
| `git diff --check` | Passed |

Build and test each reported `Metadata extraction skipped. No AppIntents.framework dependency found.` Local logs and the test result bundle are under ignored `build/gnhf-verification/`.

The test target is hostless; neither app build was launched or installed, and no valid display profile was run. An attempted `displayplacer help` probe produced no useful output; only `--help` is recognized by 1.4.0, and the bare token enters profile parsing without a value for the `h` field. The API review used installed documentation, SDK headers and disassembly instead of running another CLI probe. No on-device visual check or live display transition was performed. Confirm the border and Dell-main restore only after the owner approves a signed installation and live test.
