//
//  GlobalConstantsTests.swift
//  NetBirdTests
//

import XCTest
@testable import NetBird

final class GlobalConstantsTests: XCTestCase {
    func testDemoServerSuggestionPreservesCustomAddresses() {
        XCTAssertEqual(GlobalConstants.suggestedServerURL(saved: nil), GlobalConstants.demoServerURL)
        XCTAssertEqual(GlobalConstants.suggestedServerURL(saved: "https://api.netbird.io:443"), GlobalConstants.demoServerURL)
        XCTAssertEqual(GlobalConstants.suggestedServerURL(saved: "https://vpn.example.org"), "https://vpn.example.org")
    }


    func testForceRelayConnectionKey() {
        XCTAssertEqual(GlobalConstants.keyForceRelayConnection, "isConnectionForceRelayed")
    }

    func testLoginRequiredKey() {
        XCTAssertEqual(GlobalConstants.keyLoginRequired, "netbird.loginRequired")
    }

    func testUserPreferencesSuiteName() {
        XCTAssertEqual(GlobalConstants.userPreferencesSuiteName, "group.dev.harborline.vpn")
    }
}
