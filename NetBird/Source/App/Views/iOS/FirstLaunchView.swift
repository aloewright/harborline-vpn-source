//
//  FirstLaunchView.swift
//  NetBird
//
//  First-launch onboarding screen shown once to new users.
//

import SwiftUI

#if os(iOS)

struct FirstLaunchView: View {
    @Binding var hasCompletedOnboarding: Bool
    /// False when an MDM policy enforces the management URL - the server
    /// step is then dropped from the onboarding copy entirely.
    var serverPickerAvailable: Bool = true
    var onChangeServer: () -> Void

    var body: some View {
        ZStack {
            Color("BgPrimary")
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 22) {
                    Image("onboarding")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 200)

                    VStack(spacing: 12) {
                        Text("Harborline VPN").font(.title2.bold())
                        Text("By The Harborline Company").font(.subheadline)
                        Text("To connect, the app sends device registration and network configuration information to your selected management server and opens its sign-in provider when needed. Your selected exit node carries internet traffic when enabled. Diagnostics stay on this device unless you choose to share them.")
                            .font(.footnote)
                        Link("Privacy policy", destination: URL(string: "https://theharborline.co/privacy")!)
                        onboardingText
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                    AppButton("Continue") {
                        hasCompletedOnboarding = true
                    }
                    .padding(.horizontal, 32)
                }
                .padding(.vertical, 32)
                .frame(maxWidth: 480)
                .frame(maxWidth: .infinity)
            }
        }
    }

    @ViewBuilder
    private var onboardingText: some View {
        if serverPickerAvailable {
            serverPickerText
        } else {
            Text("Your organization has configured the server this device connects to.")
                .font(.system(size: 17))
                .foregroundColor(Color("TextPrimary"))
        }
    }

    private var serverPickerText: some View {
        let attributed: AttributedString = {
            let fullText = "The default server is operated by NetBird. Choose Change server to connect to a server you or your organization operate."
            var result = AttributedString(fullText)
            result.font = .system(size: 17)
            result.foregroundColor = Color("TextPrimary")

            if let range = result.range(of: "Change server") {
                result[range].foregroundColor = .orange
                result[range].font = .system(size: 17, weight: .semibold)
                result[range].link = URL(string: "harborline-vpn://changeserver")
            }
            return result
        }()

        return Text(attributed)
            .environment(\.openURL, OpenURLAction { url in
                if url.scheme == "harborline-vpn" {
                    hasCompletedOnboarding = true
                    onChangeServer()
                    return .handled
                }
                return .systemAction
            })
    }
}

#endif
