//
//  GlobalConstantsTests.swift
//  NetBirdTests
//

import XCTest
import UIKit
@testable import NetBird

final class GlobalConstantsTests: XCTestCase {
    @MainActor
    func testLogoButtonRoutesOnlyAvailableVPNActions() {
        var actions: [String] = []
        for state: VPNDisplayState in [.disconnected, .connected, .connecting, .disconnecting] {
            for locked in [false, true] {
                VPNToggleView(vpnState: state, isLocked: locked,
                              onConnect: { actions.append("connect") },
                              onDisconnect: { actions.append("disconnect") }).toggle()
            }
        }
        XCTAssertEqual(actions, ["connect", "disconnect", "disconnect"])
    }

    func testHarborlineFontIsRegistered() {
        XCTAssertNotNil(UIFont(name: "Nunito-Regular", size: 17))
        XCTAssertNotNil(UIFont(name: "Nunito-Bold", size: 17))
    }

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
