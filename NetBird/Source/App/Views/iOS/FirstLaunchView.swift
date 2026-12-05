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
                    Image(decorative: "HarborlineMark")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 70, height: 70)
                        .clipShape(RoundedRectangle(cornerRadius: 16))

                    VStack(spacing: 12) {
                        Text("Breakwater VPN").font(.custom("Nunito-Regular", size: 22, relativeTo: .title2).bold())
                        Text("By The Harborline Company").font(.custom("Nunito-Regular", size: 15, relativeTo: .subheadline))
                        Text("To connect, the app sends device registration and network configuration information to your selected management server and opens its sign-in provider when needed. Your selected exit node carries internet traffic when enabled. Diagnostics stay on this device unless you choose to share them.")
                            .font(.custom("Nunito-Regular", size: 13, relativeTo: .footnote))
                        Link("Privacy policy", destination: URL(string: "https://theharborline.co/privacy")!)
                        onboardingText
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                    AppButton(serverPickerAvailable ? "Set up server" : "Continue") {
                        hasCompletedOnboarding = true
                        if serverPickerAvailable { onChangeServer() }
                    }
                    .padding(.horizontal, 32)

                    if serverPickerAvailable {
                        Button("Skip setup") { hasCompletedOnboarding = true }
                    }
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
            VStack(alignment: .leading, spacing: 10) {
                Text("Add your private server").font(.custom("Nunito-SemiBold", size: 17, relativeTo: .headline))
                Text("1. Enter the HTTPS address from your administrator, or keep the Harborline test server to try it.")
                Text("2. If you received a setup key, expand the setup-key field and enter it. Otherwise, follow your server’s sign-in prompt.")
                Text("3. Tap Change, then connect. You can return to Change Server in Settings.")
            }
            .font(.custom("Nunito-Regular", size: 15, relativeTo: .subheadline))
            .multilineTextAlignment(.leading)
            .padding()
            .background(Color("BgMenu"), in: RoundedRectangle(cornerRadius: 14))
        } else {
            Text("Your organization has configured the server this device connects to.")
                .font(.custom("Nunito-Regular", size: 17))
                .foregroundColor(Color("TextPrimary"))
        }
    }

}

#endif
