//
//  ProfileBadge.swift
//  NetBird
//

import SwiftUI

#if os(iOS)

struct ProfileBadge: View {
    let profileName: String
    var onTap: (() -> Void)?

    var body: some View {
        Button {
            onTap?()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "person.fill")
                    .font(.custom("Nunito-Regular", size: 11, relativeTo: .caption2))
                Text(profileName)
                    .font(.custom("Nunito-Regular", size: 12, relativeTo: .caption).bold())
            }
            .foregroundColor(.accentColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.accentColor.opacity(0.15))
            .clipShape(Capsule())
        }
    }
}

#Preview {
    ProfileBadge(profileName: "work")
}

#endif
