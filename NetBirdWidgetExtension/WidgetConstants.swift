import Foundation
import NetworkExtension

enum WidgetConstants {
    static func harborlineManager(in managers: [NETunnelProviderManager]?) -> NETunnelProviderManager? {
        managers?.first {
            ($0.protocolConfiguration as? NETunnelProviderProtocol)?.providerBundleIdentifier == "dev.harborline.vpn.tunnel"
        }
    }

    static let appGroupSuite = "group.dev.harborline.vpn"
    static let deepLinkConnect = URL(string: "harborline-vpn://connect")
    static let deepLinkDisconnect = URL(string: "harborline-vpn://disconnect")
    static let deepLinkLogin = URL(string: "harborline-vpn://login")

    // UserDefaults keys (must match GlobalConstants in NetbirdKit)
    static let keyVPNStatus = "netbird.widget.vpnStatus"
    static let keyIP = "netbird.widget.ip"
    static let keyFQDN = "netbird.widget.fqdn"
    static let keyLoginRequired = "netbird.loginRequired"
    // Active profile paths written by the main app so the widget intent can pass
    // them to startVPNTunnel(options:) without the main app being in-process.
    static let keyActiveConfigPath = "netbird.widget.activeConfigPath"
    static let keyActiveStatePath  = "netbird.widget.activeStatePath"

    static let pollInterval: TimeInterval = 0.3
    static let pollTimeout: TimeInterval = 5.0
    static let timelineRefreshMinutes = 5
    // Short refresh used when NE was mid-transition at load time so the widget
    // recovers to the correct stable state as soon as NE settles.
    static let transitionPollInterval: TimeInterval = 5.0

}
