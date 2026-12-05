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
                Label("Breakwater VPN", systemImage: "lock.shield.fill")
            }
            .tint(Color.accentColor)
        }
        .displayName("Breakwater VPN")
        .description("Connect or disconnect Breakwater VPN from Control Center.")
    }
}
