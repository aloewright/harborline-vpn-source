import SwiftUI

#if os(iOS)

struct VPNToggleView: View {
    let vpnState: VPNDisplayState
    let isLocked: Bool
    let onConnect: () -> Void
    let onDisconnect: () -> Void

    private var actionTitle: String {
        switch vpnState {
        case .disconnected: return "Connect VPN"
        case .connected: return "Disconnect VPN"
        case .connecting: return "Cancel connection"
        case .disconnecting: return "Disconnecting"
        }
    }

    func toggle() {
        guard !isLocked else { return }
        switch vpnState {
        case .disconnected: onConnect()
        case .connected, .connecting: onDisconnect()
        case .disconnecting: break
        }
    }

    var body: some View {
        Button(action: toggle) {
            VStack(spacing: 10) {
                Image(decorative: "HarborlineMark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 88, height: 88)
                    .overlay(alignment: .bottomTrailing) {
                        Group {
                            switch vpnState {
                            case .connecting, .disconnecting:
                                ProgressView().controlSize(.small)
                            case .connected:
                                Image(systemName: "checkmark")
                            case .disconnected:
                                Image(systemName: "power")
                            }
                        }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color("TextPrimary"))
                        .frame(width: 30, height: 30)
                        .background(Color("BgMenu"), in: Circle())
                        .overlay(Circle().strokeBorder(Color.accentColor, lineWidth: 2))
                    }
                Text(actionTitle)
                    .font(.custom("Nunito-Bold", size: 15, relativeTo: .subheadline))
                    .foregroundStyle(Color.accentColor)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(actionTitle))
        .accessibilityAddTraits(vpnState == .connected ? .isSelected : [])
        .disabled(isLocked || vpnState == .disconnecting)
    }
}

#endif
