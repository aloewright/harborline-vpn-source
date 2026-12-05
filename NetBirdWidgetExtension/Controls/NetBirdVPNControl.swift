import SwiftUI
import WidgetKit

@available(iOS 18.0, *)
struct NetBirdVPNControl: ControlWidget {

    static let kind = "io.netbird.vpn.control"

    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(
            kind: Self.kind,
            provider: VPNControlProvider()
        ) { state in
            ControlWidgetToggle(
                isOn: state.isActive,
                action: SetVPNStateIntent()
            ) { 
                Label("Harborline VPN", systemImage: "lock.shield.fill")
            }
            .tint(Color(red: 0xF6/255, green: 0x83/255, blue: 0x30/255))
        }
        .displayName("Harborline VPN")
        .description("Connect or disconnect Harborline VPN from Control Center.")
    }
}
