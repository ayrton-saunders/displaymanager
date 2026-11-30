import AppKit
import XCTest

final class DisplayManagerTests: XCTestCase {
    @MainActor
    func testReapplyingMirror_doesNotReplaceDellPrimaryRestoreWithIntermediateLayout() throws {
        let files = FileManager.default
        let directory = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? files.removeItem(at: directory) }

        let suite = "DisplayManagerTests.\(directory.lastPathComponent)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let desk = try fixture("extended-dell-primary")
        let expectedRestore = try XCTUnwrap(DisplayParser.extendedConfigArguments(desk))
        let dellMirror = try fixture("mirrored-dell-source")
        // For lists where the manager only needs layout/IDs, omit the large mode tables.
        let temporaryLayout = try profileLine(in: fixture("extended-builtin-plus-dell"))
        let laptopMirror = try profileLine(in: fixture("mirrored-two-displays"))
        try temporaryLayout.write(to: directory.appendingPathComponent("temporary"), atomically: true, encoding: .utf8)
        try laptopMirror.write(to: directory.appendingPathComponent("laptop-mirror"), atomically: true, encoding: .utf8)
        let current = directory.appendingPathComponent("current")
        try desk.write(to: current, atomically: true, encoding: .utf8)
        let fake = try makeFakeDisplayplacer(in: directory)

        let center = NotificationCenter()
        let screenChange = NSApplication.didChangeScreenParametersNotification
        let manager = DisplayManager(displayplacerPath: fake.path, defaults: defaults, notificationCenter: center)
        center.post(name: screenChange, object: nil)
        XCTAssertEqual(defaults.stringArray(forKey: "savedExtendedConfig"), expectedRestore)
        try dellMirror.write(to: current, atomically: true, encoding: .utf8)
        center.post(name: screenChange, object: nil)
        XCTAssertEqual(manager.currentMode, .mirrored)

        // Wait for the fake's temporary unmirror, then deliver the notification on
        // the main run loop while the real Process.waitUntilExit() is still waiting.
        let pending = directory.appendingPathComponent("unmirrored").path
        let delivered = directory.appendingPathComponent("notification-delivered").path
        let timer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { timer in
            guard FileManager.default.fileExists(atPath: pending) else { return }
            timer.invalidate()
            center.post(name: screenChange, object: nil)
            _ = FileManager.default.createFile(atPath: delivered, contents: nil)
        }
        defer { timer.invalidate() }

        manager.setMirroredMode()
        XCTAssertTrue(files.fileExists(atPath: delivered), "The screen change must run during the mirror process")
        let mirrorCommand = try String(contentsOf: directory.appendingPathComponent("mirror-args"), encoding: .utf8)
        XCTAssertEqual(mirrorCommand, """
        id:37D8832A-2D66-02CA-B9F7-8F30A301B230+5D33ABED-7F2F-45F6-BECD-EDD7869FBD0B \
        res:1728x1117 hz:120 color_depth:8 scaling:on enabled:true origin:(0,0) degree:0\n
        """)
        XCTAssertEqual(manager.currentMode, .mirrored)
        manager.setExtendedMode()
        let restored = try String(contentsOf: directory.appendingPathComponent("restore-args"), encoding: .utf8)
        XCTAssertEqual(restored.split(separator: "\n").map(String.init), expectedRestore)
        XCTAssertEqual(manager.currentMode, .extended)

        // A real user arrangement change outside the switch is still captured.
        try temporaryLayout.write(to: current, atomically: true, encoding: .utf8)
        center.post(name: screenChange, object: nil)
        XCTAssertEqual(
            defaults.stringArray(forKey: "savedExtendedConfig"),
            DisplayParser.extendedConfigArguments(temporaryLayout)
        )
    }

    private func fixture(_ name: String) throws -> String {
        let bundle = Bundle(for: DisplayManagerTests.self)
        let url = try XCTUnwrap(
            bundle.url(forResource: name, withExtension: "txt", subdirectory: "Fixtures")
                ?? bundle.url(forResource: name, withExtension: "txt")
        )
        return try String(contentsOf: url, encoding: .utf8)
    }

    private func profileLine(in fixture: String) throws -> String {
        try XCTUnwrap(fixture.components(separatedBy: .newlines).first { $0.hasPrefix("displayplacer \"") })
    }

    private func makeFakeDisplayplacer(in directory: URL) throws -> URL {
        let fake = directory.appendingPathComponent("fake-displayplacer")
        try """
        #!/bin/sh
        set -eu
        cd "${0%/*}"
        if [ "$1" = list ]; then
            exec /bin/cat current
        elif [ "$#" = 1 ]; then
            printf '%s\\n' "$@" > mirror-args
            /bin/cp temporary current
            : > unmirrored
            for _ in $(/usr/bin/jot 500); do
                if [ -f notification-delivered ]; then
                    exec /bin/cp laptop-mirror current
                fi
                /bin/sleep 0.01
            done
            echo 'Test screen-change notification was not delivered' >&2
            exit 1
        else
            printf '%s\\n' "$@" > restore-args
            printf 'displayplacer "%s" "%s"\\n' "$1" "$2" > current
        fi
        """.write(to: fake, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: fake.path)
        return fake
    }
}
