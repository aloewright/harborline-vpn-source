//
//  TroubleshootView.swift
//  NetBird
//

import SwiftUI

#if os(iOS)

struct TroubleshootView: View {
    @EnvironmentObject var viewModel: ViewModel
    @State private var showShareSheet = false
    @State private var sharedFile: URL?

    private var remoteJobsLocked: Bool {
        viewModel.mdmRestrictions.mdm.remoteJobsAllowed
            || viewModel.mdmRestrictions.features.disableUpdateSettings
    }

    var body: some View {
        Form {
            Section(header: Text("Logging")) {
                Toggle("Trace logs", isOn: $viewModel.traceLogsEnabled)
                    .toggleStyle(SwitchToggleStyle(tint: .accentColor))
            }

            Section {
                Toggle("Anonymize sensitive data", isOn: $viewModel.anonymizeDebugBundle)
                    .toggleStyle(SwitchToggleStyle(tint: .accentColor))

                Toggle("Allow remote debug bundles", isOn: Binding(
                    get: { viewModel.remoteJobsAllowed },
                    set: { newValue in
                        viewModel.setRemoteJobsAllowed(allowed: newValue)
                    }
                ))
                    .toggleStyle(SwitchToggleStyle(tint: .accentColor))
                    .mdmLocked(remoteJobsLocked)

                bundleActionContent
            } header: {
                Text("Debug Bundle")
            } footer: {
                if remoteJobsLocked {
                    MDMManagedFooter()
                } else {
                    Text("Sensitive data includes IP addresses, domain names, and private keys. Allowing remote debug bundles lets your administrator request one from this device through the management server; this takes effect on the next connection.")
                }
            }
        }
        .navigationTitle("Troubleshoot")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.refreshMDMRestrictions()
            viewModel.loadRemoteJobsSettings()
        }
        .alert(isPresented: $viewModel.showLogLevelChangedAlert) {
            Alert(
                title: Text("Changing Log Level"),
                message: Text("Changing log level will take effect after next connect."),
                dismissButton: .default(Text("OK"))
            )
        }
        .sheet(isPresented: $showShareSheet) {
            if let sharedFile {
                ActivityView(items: [sharedFile])
            }
        }
        .onDisappear {
            // The share sheet covers this screen while it reads the file.
            if !showShareSheet {
                viewModel.discardDebugBundle()
            }
        }
    }

    @ViewBuilder
    private var bundleActionContent: some View {
        switch viewModel.debugBundleState {
        case .idle:
            Button("Create debug bundle") {
                viewModel.createDebugBundle()
            }

        case .generating:
            HStack(spacing: 10) {
                ProgressView()
                Text("Generating bundle…")
                    .foregroundColor(Color("TextSecondary"))
            }

        case .done(let file):
            VStack(alignment: .leading, spacing: 6) {
                Text("Debug bundle")
                    .font(.custom("Nunito-Regular", size: 13, relativeTo: .footnote))
                    .foregroundColor(Color("TextSecondary"))
                Text(file.lastPathComponent)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
            }
            .padding(.vertical, 4)

            Button {
                sharedFile = file
                showShareSheet = true
            } label: {
                Label("Share bundle", systemImage: "square.and.arrow.up")
            }

            Button("Create new bundle") {
                viewModel.discardDebugBundle()
            }
            .foregroundColor(.accentColor)

        case .error(let message):
            VStack(alignment: .leading, spacing: 4) {
                Text(message)
                    .foregroundColor(.red)
                    .font(.custom("Nunito-Regular", size: 13, relativeTo: .footnote))
            }
            Button("Try again") {
                viewModel.debugBundleState = .idle
            }
        }
    }
}

private struct ActivityView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#endif
