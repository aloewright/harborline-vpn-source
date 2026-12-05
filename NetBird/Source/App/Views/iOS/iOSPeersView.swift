//
//  iOSPeersView.swift
//  NetBird
//
//  Peers tab: full-screen wrapper around PeerTabView.
//

import SwiftUI

#if os(iOS)

struct iOSPeersView: View {
    @EnvironmentObject var viewModel: ViewModel

    var body: some View {
        ZStack {
            Color("BgMenu")
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Text(connectedCount + " of " + totalCount)
                        .font(.custom("Nunito-Bold", size: 18))
                        .foregroundColor(Color("TextPrimary"))
                    Text("Peers connected")
                        .font(.custom("Nunito-Regular", size: 18))
                        .foregroundColor(Color("TextPrimary"))
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 16)
                .padding(.bottom, 8)

                PeerTabView()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(true)
    }

    private var connectedCount: String {
        guard viewModel.vpnDisplayState == .connected else { return "0" }
        return viewModel.peerViewModel.peerInfo.filter { $0.connStatus == "Connected" }.count.description
    }

    private var totalCount: String {
        guard viewModel.vpnDisplayState == .connected else { return "0" }
        return viewModel.peerViewModel.peerInfo.count.description
    }
}

#endif
