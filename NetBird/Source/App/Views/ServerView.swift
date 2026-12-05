//
//  ServerView.swift
//  NetBirdiOS
//
//  Created by Pascal Fischer on 12.10.23.
//

import SwiftUI

struct ServerView: View {
    @EnvironmentObject var viewModel: ViewModel
    @StateObject private var serverViewModel = ServerViewModel(configurationFilePath: Preferences.configFile() ?? "", deviceName: Device.getName())

    @State private var showSetupKeyField = false
    @State private var managementServerUrl = GlobalConstants.suggestedServerURL(saved: ProfileManager.shared.managementURL(forID: ProfileManager.shared.getActiveProfileID()))
    @State private var setupKey = ""
    @State private var isButtonDisabled = false
    @State private var isAddDeviceToggleDisabled = false

    @Environment(\.presentationMode) var presentationMode: Binding<PresentationMode>

    var body: some View {
        Group {
            if viewModel.mdmRestrictions.mdm.managesManagementURL {
                // Reachable only through a stale navigation path - the entry
                // point is hidden under this policy. Fail closed rather than
                // offer a change the daemon would reject.
                managedServerNotice
            } else {
                VStack(spacing: 0) {
                    serverForm
                        .mdmLocked(viewModel.mdmRestrictions.features.disableUpdateSettings)
                    if viewModel.mdmRestrictions.features.disableUpdateSettings {
                        MDMManagedFooter()
                            .font(.custom("Nunito-Regular", size: 13, relativeTo: .footnote))
                            .padding(.bottom, 12)
                    }
                }
            }
        }
        .navigationTitle("Change Server")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.refreshMDMRestrictions()
        }
    }

    private var managedServerNotice: some View {
        VStack(spacing: 16) {
            Image(systemName: "lock.fill")
                .font(.custom("Nunito-Regular", size: 34, relativeTo: .largeTitle))
                .foregroundColor(Color("TextSecondary"))
            Text("The server for this device is set by your organization.")
                .multilineTextAlignment(.center)
                .foregroundColor(Color("TextPrimary"))
            Text(viewModel.mdmRestrictions.mdm.managementURL)
                .font(.custom("Nunito-Regular", size: 13, relativeTo: .footnote))
                .foregroundColor(Color("TextSecondary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color("BgMenu"))
    }

    private var serverForm: some View {
        Form {
            Section(header: Text("Server URL")) {
                TextField("https://vpn.example.com", text: $managementServerUrl)
                    .accessibilityLabel("Server URL")
                    .foregroundColor(Color("TextPrimary"))
                    .disableAutocorrection(true)
                    .autocapitalization(.none)
                    .keyboardType(.URL)
                    .onChange(of: managementServerUrl) { _ in
                        serverViewModel.clearErrorsFor(field: .url)
                    }

                if let error = serverViewModel.viewErrors.urlError, !error.isEmpty {
                    Text(error).foregroundColor(.red).font(.custom("Nunito-Regular", size: 13, relativeTo: .footnote))
                }
                if let error = serverViewModel.viewErrors.generalError, !error.isEmpty {
                    Text(error).foregroundColor(.red).font(.custom("Nunito-Regular", size: 13, relativeTo: .footnote))
                }
            }

            Section {
                DisclosureGroup("Add this device with a setup key", isExpanded: $showSetupKeyField) {
                    TextField("0EF79C2F-DEE1-419B-BFC8-1BF529332998", text: $setupKey)
                        .disableAutocorrection(true)
                        .autocapitalization(.allCharacters)
                        .disabled(isAddDeviceToggleDisabled)
                        .onChange(of: setupKey) { _ in
                            serverViewModel.clearErrorsFor(field: .setupKey)
                        }

                    if let error = serverViewModel.viewErrors.setupKeyError, !error.isEmpty {
                        Text(error).foregroundColor(.red).font(.custom("Nunito-Regular", size: 13, relativeTo: .footnote))
                    }

                    if let error = serverViewModel.viewErrors.ssoNotSupportedError, !error.isEmpty {
                        Text(error).foregroundColor(.red).font(.custom("Nunito-Regular", size: 13, relativeTo: .footnote))
                    }

                    Text("Using setup keys for user devices is not recommended. SSO with MFA provides stronger security, proper user-device association, and periodic re-authentication.")
                        .font(.custom("Nunito-Regular", size: 13, relativeTo: .footnote))
                        .foregroundColor(.accentColor)
                        .padding(.vertical, 4)
                }
            }
            .onChange(of: showSetupKeyField) { expanded in
                if !expanded {
                    setupKey = ""
                    serverViewModel.clearErrorsFor(field: .setupKey)
                }
            }

            Section {
                if isButtonDisabled {
                    HStack {
                        Spacer()
                        ProgressView()
                            .padding(.trailing, 8)
                        Text("Validating...")
                        Spacer()
                    }
                } else {
                    Button {
                        dismissKeyboard()
                        performChange()
                    } label: {
                        HStack {
                            Spacer()
                            Text("Change")
                            Spacer()
                        }
                    }
                }
            }

        }
        .onChange(of: serverViewModel.viewErrors.ssoNotSupportedError) { error in
            if error != nil {
                showSetupKeyField = true
            }
        }
        .onChange(of: serverViewModel.isOperationSuccessful) { success in
            if success {
                presentationMode.wrappedValue.dismiss()
                viewModel.showServerChangedInfo = true
            }
        }
        .onChange(of: serverViewModel.isUiEnabled) { isEnabled in
            if isEnabled {
                isButtonDisabled = false
                isAddDeviceToggleDisabled = false
            } else {
                isButtonDisabled = true
                isAddDeviceToggleDisabled = true
            }
        }
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func performChange() {
        let rawUrl = managementServerUrl.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !rawUrl.isEmpty else {
            serverViewModel.viewErrors.urlError = "Enter your server URL."
            return
        }
        var urlComponents = URLComponents(string: rawUrl)
        if let scheme = urlComponents?.scheme { urlComponents?.scheme = scheme.lowercased() }
        if let host = urlComponents?.host { urlComponents?.host = host.lowercased() }
        let serverUrl = urlComponents?.string ?? rawUrl
        managementServerUrl = serverUrl

        let key = setupKey.trimmingCharacters(in: .whitespacesAndNewlines)

        serverViewModel.clearErrorsFor(field: .all)

        Task {
            await Task.yield()
            if !serverUrl.isEmpty && !key.isEmpty {
                await serverViewModel.loginWithSetupKey(managementServerUrl: serverUrl, setupKey: key)
            } else if !serverUrl.isEmpty {
                await serverViewModel.changeManagementServerAddress(managementServerUrl: serverUrl)
            }
        }
    }

}

#Preview {
    ServerView()
        .environmentObject(ViewModel())
}
