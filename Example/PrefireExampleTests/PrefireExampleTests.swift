import Foundation
import Prefire

// MARK: - Generated Tests

private let tests = _TestFile.self

private struct _TestFile { }

import AccessibilitySnapshotParser
import PrefireVoiceOver
import SwiftUI
import XCTest
@testable import PrefireExample

@MainActor
final class UIKitVoiceOverTests: XCTestCase {
    func testUIKitExampleHasRealAppNodes() throws {
        let session = PrefireSnapshotSession()
        let capture = try session.capture(PrefireSnapshot(
            { ViewRepresentable(view: SettingsScreen()).frame(width: 320, height: 200) },
            name: "UIKit settings",
            isScreen: true,
            device: session.device
        ))
        let transcript = try capture.voiceOverTranscript { view in
            let elements: [[VoiceOverTranscript.Element]] = AccessibilityHierarchyParser().parseAccessibilityHierarchy(
                in: view,
                makeElement: { element, traversalIndex, source in
                    [.init(traversalIndex: traversalIndex, source: source, spokenDescription: element.description)]
                },
                makeContainer: { _, children, _ in Array(children.joined()) }
            )
            return Array(elements.joined())
        }
        XCTAssertEqual(transcript, """
        SettingsScreen
          [group: Settings]
            - Notifications: On
            - Language: English
        """)
    }
}

@MainActor
final class GlassCaptureTests: XCTestCase {
    /// Captured 30 times in the key window, a Liquid Glass card gives the same image every time.
    func testGlassCardIsCapturedTheSameEveryTime() throws {
        // The SwiftUI app connects its scene after the test bundle loads: wait for its window to become key.
        let hasKeyWindow = expectation(for: NSPredicate { _, _ in
            UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap(\.windows)
                .contains(where: \.isKeyWindow)
        }, evaluatedWith: nil)
        wait(for: [hasKeyWindow], timeout: 10)

        let session = PrefireSnapshotSession(drawHierarchyInKeyWindow: true, waitDefaults: .init(waitForIdle: true))
        session.prepareEnvironment()

        let images = try (1 ... 30).map { attempt in
            // A screen preview resizes the window, as the app content did before the first capture.
            _ = try session.capture(PrefireSnapshot(
                { Text("Screen \(attempt)") },
                name: "Screen \(attempt)",
                isScreen: true,
                device: session.device
            ))
            // A condition, unlike the wait for idle, does not capture at every check: the image is the first one
            // drawn after the canvas moves the preview offscreen.
            let start = Date()
            let capture = try session.capture(PrefireSnapshot(
                { GlassCardView().snapshot(waitUntil: { Date().timeIntervalSince(start) > 0.5 }) },
                name: "Glass card \(attempt)",
                isScreen: false,
                device: session.device
            ))
            guard case let .image(image) = capture.comparison else {
                XCTFail("The wait for idle did not settle the preview")
                return Data()
            }
            return try XCTUnwrap(image.pngData())
        }

        let differentAttempts = images.indices.filter { images[$0] != images[0] }.map { $0 + 1 }
        XCTAssertEqual(differentAttempts, [], "These captures differ from the first one")
    }
}
